using System;
using System.Configuration;
using System.Diagnostics;
using System.Net.Http;
using System.Net.Mail;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace EcomixIA.Services
{
    /// <summary>
    /// Adaptador de correo transaccional para la API v3 de Brevo (POST /v3/smtp/email).
    /// Convive con el adaptador de Resend y se selecciona con EcoMix:EmailProvider=Brevo.
    /// </summary>
    public class BrevoTransactionalEmailSender : ITransactionalEmailSender
    {
        public const string ProviderName = "Brevo";
        internal const string BrevoEndpoint = "https://api.brevo.com/v3/smtp/email";
        internal const string ApiKeySetting = "EcoMix:Brevo:ApiKey";

        private static readonly Regex MessageIdPattern = new Regex(
            @"^<[^<>\s@]+@[^<>\s@]+>$", RegexOptions.CultureInvariant);

        private static readonly HttpClient SharedClient = new HttpClient(new HttpClientHandler
        {
            AllowAutoRedirect = false
        })
        {
            Timeout = TimeSpan.FromSeconds(12)
        };

        private readonly HttpClient _httpClient;
        private readonly string _apiKey;
        private readonly string _fromAddress;
        private readonly string _fromName;
        private readonly bool _pilot;
        private readonly string _pilotRecipient;

        public BrevoTransactionalEmailSender(
            HttpClient httpClient = null,
            string apiKey = null,
            string fromAddress = null,
            string fromName = null,
            bool? pilotMode = null,
            string pilotRecipient = null)
        {
            _httpClient = httpClient ?? SharedClient;
            _apiKey = apiKey ?? ConfigurationManager.AppSettings[ApiKeySetting];
            _fromAddress = fromAddress ?? ConfigurationManager.AppSettings["EcoMix:Email:FromAddress"];
            _fromName = fromName ?? ConfigurationManager.AppSettings["EcoMix:Email:FromName"] ?? "EcoMix IA Notificaciones";
            _pilot = pilotMode ?? HttpApiTransactionalEmailSender.IsPilotEnabled;
            _pilotRecipient = pilotRecipient ?? ConfigurationManager.AppSettings["EcoMix:HttpEmail:PilotRecipient"];
        }

        /// <summary>
        /// Indica si la configuración permite un envío real. No contacta a Brevo.
        /// </summary>
        internal bool CanSendWithBrevo => HasValidConfiguration;

        private bool HasValidConfiguration =>
            !string.IsNullOrWhiteSpace(_apiKey) && IsMailbox(_fromAddress) && !IsProviderSandboxSender(_fromAddress)
            && (!_pilot || (IsMailbox(_pilotRecipient) && new EmailDomainValidator().IsDomainAllowed(_pilotRecipient)));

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
                return EmailDeliveryResult.Failed("El correo de destino no es válido.", ProviderName);
            }

            if (!HasValidConfiguration)
            {
                return EmailDeliveryResult.Failed("Configuración de correo incompleta o inválida.", ProviderName);
            }

            if (_pilot && !HttpApiTransactionalEmailSender.MatchesPilotRecipient(toEmail, _pilotRecipient))
            {
                return EmailDeliveryResult.Failed("El destinatario queda fuera del piloto.", ProviderName);
            }

            try
            {
                var payload = new
                {
                    sender = new { name = _fromName, email = _fromAddress },
                    to = new[] { new { email = toEmail.Trim() } },
                    subject,
                    htmlContent = bodyHtml
                };

                using (var request = new HttpRequestMessage(HttpMethod.Post, BrevoEndpoint))
                {
                    request.Content = new StringContent(JsonConvert.SerializeObject(payload), Encoding.UTF8, "application/json");
                    request.Headers.Add("api-key", _apiKey);
                    request.Headers.Accept.ParseAdd("application/json");

                    using (var response = await _httpClient.SendAsync(request))
                    {
                        var status = (int)response.StatusCode;
                        if (!response.IsSuccessStatusCode)
                        {
                            Trace.WriteLine($"[BrevoSender] Envío no aceptado. HTTP {status}.");
                            return EmailDeliveryResult.Failed($"HTTP {status}", ProviderName,
                                transient: status == 429 || status >= 500);
                        }

                        string messageId = null;
                        try
                        {
                            messageId = (string)JObject.Parse(await response.Content.ReadAsStringAsync())["messageId"];
                        }
                        catch (JsonException)
                        {
                            messageId = null;
                        }

                        if (messageId == null || messageId.Length > 256 || !MessageIdPattern.IsMatch(messageId))
                        {
                            Trace.WriteLine($"[BrevoSender] Respuesta sin identificador válido. HTTP {status}.");
                            return EmailDeliveryResult.Failed("Brevo no devolvió un identificador válido.", ProviderName);
                        }

                        Trace.WriteLine($"[BrevoSender] Correo aceptado por Brevo. HTTP {status}. Id {messageId}.");
                        return EmailDeliveryResult.Success(messageId, ProviderName);
                    }
                }
            }
            catch (Exception ex)
            {
                var transient = ex is HttpRequestException || ex is OperationCanceledException;
                Trace.WriteLine($"[BrevoSender] Envío no confirmado. {ex.GetType().Name}.");
                return EmailDeliveryResult.Failed("No se pudo confirmar el envío de correo.", ProviderName, transient);
            }
        }

        private static bool IsProviderSandboxSender(string address)
        {
            return address.EndsWith("@resend.dev", StringComparison.OrdinalIgnoreCase)
                || address.EndsWith("@brevosend.com", StringComparison.OrdinalIgnoreCase);
        }

        private static bool IsMailbox(string address)
        {
            if (string.IsNullOrWhiteSpace(address))
            {
                return false;
            }

            try
            {
                return string.Equals(new MailAddress(address).Address, address.Trim(), StringComparison.OrdinalIgnoreCase);
            }
            catch (FormatException)
            {
                return false;
            }
        }
    }
}
