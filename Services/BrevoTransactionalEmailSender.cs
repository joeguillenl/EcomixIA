using System;
using System.Configuration;
using System.Diagnostics;
using System.Net.Http;
using System.Net.Mail;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web;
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
                    // Solo texto: Brevo reescribe los <a href> del HTML con su redirector de clics,
                    // lo que expondría los tokens de cuenta (BREVO-H03-A).
                    textContent = ToPlainText(bodyHtml)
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

        private static readonly Regex AnchorPattern = new Regex(
            @"<a\b[^>]*?\bhref\s*=\s*""([^""]*)""[^>]*>(.*?)</a>",
            RegexOptions.IgnoreCase | RegexOptions.Singleline | RegexOptions.CultureInvariant);
        private static readonly Regex BreakPattern = new Regex(
            @"<br\s*/?>|</(p|div|li|h[1-6])\s*>", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant);
        private static readonly Regex TagPattern = new Regex(@"<[^>]+>", RegexOptions.CultureInvariant);

        /// <summary>
        /// Convierte el cuerpo HTML de Identity en texto plano y deja cada enlace como URL literal.
        /// </summary>
        internal static string ToPlainText(string html)
        {
            if (string.IsNullOrEmpty(html))
            {
                return string.Empty;
            }

            string text = AnchorPattern.Replace(html, m =>
            {
                string url = HttpUtility.HtmlDecode(m.Groups[1].Value).Trim();
                string label = HttpUtility.HtmlDecode(TagPattern.Replace(m.Groups[2].Value, string.Empty)).Trim();
                return string.IsNullOrEmpty(label) ? "\n" + url + "\n" : label + ":\n" + url + "\n";
            });
            text = BreakPattern.Replace(text, "\n");
            text = HttpUtility.HtmlDecode(TagPattern.Replace(text, string.Empty));

            var builder = new StringBuilder();
            foreach (var raw in text.Replace("\r", string.Empty).Split('\n'))
            {
                string line = raw.Trim();
                if (line.Length > 0)
                {
                    builder.Append(line).Append("\n\n");
                }
            }
            return builder.ToString().Trim();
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
