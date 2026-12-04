using System;
using System.Configuration;
using System.Diagnostics;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Net.Mail;
using System.Text;
using System.Threading.Tasks;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace EcomixIA.Services
{
    public class HttpApiTransactionalEmailSender : ITransactionalEmailSender
    {
        private const string ResendEndpoint = "https://api.resend.com/emails";
        private const string PilotSender = "onboarding@resend.dev";
        private static readonly HttpClient SharedClient = new HttpClient(new HttpClientHandler
        {
            AllowAutoRedirect = false
        })
        {
            Timeout = TimeSpan.FromSeconds(12)
        };

        private readonly HttpClient _httpClient;
        private readonly string _apiUrl;
        private readonly string _apiKey;
        private readonly string _fromAddress;
        private readonly string _fromName;
        private readonly bool _pilot;
        private readonly string _pilotRecipient;

        public HttpApiTransactionalEmailSender(string apiUrl, string apiKey)
            : this(null, apiUrl, apiKey, null, null)
        {
        }

        public HttpApiTransactionalEmailSender(
            HttpClient httpClient = null,
            string apiUrl = null,
            string apiKey = null,
            string fromAddress = null,
            string fromName = null,
            bool? pilotMode = null,
            string pilotRecipient = null)
        {
            _httpClient = httpClient ?? SharedClient;
            _apiUrl = apiUrl ?? ConfigurationManager.AppSettings["EcoMix:HttpEmail:ApiUrl"];
            _apiKey = apiKey ?? ConfigurationManager.AppSettings["EcoMix:HttpEmail:ApiKey"];
            _fromAddress = fromAddress ?? ConfigurationManager.AppSettings["EcoMix:Email:FromAddress"]
                ?? (UsesResend ? null : "notificaciones@ecomixia.com");
            _fromName = fromName ?? ConfigurationManager.AppSettings["EcoMix:Email:FromName"] ?? "EcoMix IA Notificaciones";
            _pilot = pilotMode ?? IsPilotEnabled;
            _pilotRecipient = pilotRecipient ?? ConfigurationManager.AppSettings["EcoMix:HttpEmail:PilotRecipient"];

            if (!string.IsNullOrWhiteSpace(apiUrl) && !IsHttpsEndpoint(apiUrl))
            {
                throw new ArgumentException("La URL de correo transaccional debe usar HTTPS.", nameof(apiUrl));
            }
        }

        internal static bool IsPilotEnabled => string.Equals(
            ConfigurationManager.AppSettings["EcoMix:HttpEmail:PilotMode"], "true", StringComparison.OrdinalIgnoreCase);

        internal bool CanSendWithResend => UsesResend && HasValidConfiguration;

        internal static bool MatchesPilotRecipient(string toEmail, string allowedEmail)
        {
            return IsMailbox(allowedEmail) && string.Equals(
                toEmail?.Trim(), allowedEmail, StringComparison.OrdinalIgnoreCase);
        }

        private bool UsesResend => string.Equals(_apiUrl, ResendEndpoint, StringComparison.Ordinal);

        private bool HasValidConfiguration =>
            IsHttpsEndpoint(_apiUrl) && !string.IsNullOrWhiteSpace(_apiKey) && IsMailbox(_fromAddress)
            && (_pilot
                ? UsesResend && string.Equals(_fromAddress, PilotSender, StringComparison.OrdinalIgnoreCase)
                    && IsMailbox(_pilotRecipient) && new EmailDomainValidator().IsDomainAllowed(_pilotRecipient)
                : !_fromAddress.EndsWith("@resend.dev", StringComparison.OrdinalIgnoreCase));

        private static bool IsHttpsEndpoint(string value)
        {
            return Uri.TryCreate(value, UriKind.Absolute, out Uri uri)
                && uri.Scheme == Uri.UriSchemeHttps && string.IsNullOrEmpty(uri.UserInfo);
        }

        private static bool IsMailbox(string address)
        {
            if (string.IsNullOrWhiteSpace(address))
            {
                return false;
            }

            try
            {
                return string.Equals(new MailAddress(address).Address, address, StringComparison.OrdinalIgnoreCase);
            }
            catch (FormatException)
            {
                return false;
            }
        }

        public async Task SendEmailAsync(string toEmail, string subject, string bodyHtml)
        {
            var result = await SendWithResultAsync(toEmail, subject, bodyHtml);
            if (!result.Succeeded)
            {
                throw new InvalidOperationException(result.ErrorMessage);
            }
        }

        public async Task<EmailDeliveryResult> SendWithResultAsync(string toEmail, string subject, string bodyHtml)
        {
            if (!IsMailbox(toEmail))
            {
                return EmailDeliveryResult.Failed("El correo de destino no es válido.", "HttpApi");
            }

            if (!HasValidConfiguration)
            {
                return EmailDeliveryResult.Failed("Configuración de correo incompleta o inválida.", "HttpApi");
            }

            if (_pilot && !MatchesPilotRecipient(toEmail, _pilotRecipient))
            {
                return EmailDeliveryResult.Failed("El destinatario queda fuera del piloto.", "HttpApi");
            }

            try
            {
                var payload = new { from = $"{_fromName} <{_fromAddress}>", to = new[] { toEmail }, subject, html = bodyHtml };

                using (var request = new HttpRequestMessage(HttpMethod.Post, _apiUrl))
                {
                    request.Content = new StringContent(JsonConvert.SerializeObject(payload), Encoding.UTF8, "application/json");
                    request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _apiKey);
                    using (var response = await _httpClient.SendAsync(request))
                    {
                        var status = (int)response.StatusCode;
                        if (!response.IsSuccessStatusCode)
                        {
                            Trace.WriteLine($"[HttpApiSender] Envío no aceptado. HTTP {status}.");
                            return EmailDeliveryResult.Failed($"HTTP {status}", "HttpApi", transient: status == 429 || status >= 500);
                        }

                        if (!UsesResend)
                        {
                            return EmailDeliveryResult.Success(Guid.NewGuid().ToString("N"), "HttpApi");
                        }

                        var id = (string)JObject.Parse(await response.Content.ReadAsStringAsync())["id"];
                        if (!Guid.TryParseExact(id, "D", out Guid messageId))
                        {
                            return EmailDeliveryResult.Failed("Resend no devolvió un identificador válido.", "HttpApi");
                        }

                        Trace.WriteLine($"[HttpApiSender] Correo aceptado por Resend. Id {messageId:D}.");
                        return EmailDeliveryResult.Success(messageId.ToString("D"), "HttpApi");
                    }
                }
            }
            catch (Exception ex)
            {
                var transient = ex is HttpRequestException || ex is OperationCanceledException;
                Trace.WriteLine($"[HttpApiSender] Envío no confirmado. {ex.GetType().Name}.");
                return EmailDeliveryResult.Failed("No se pudo confirmar el envío de correo.", "HttpApi", transient);
            }
        }
    }
}