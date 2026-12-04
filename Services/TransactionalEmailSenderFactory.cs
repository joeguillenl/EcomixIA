using System;
using System.Configuration;

namespace EcomixIA.Services
{
    public static class TransactionalEmailSenderFactory
    {
        private static ITransactionalEmailSender _customSender;

        public static void SetCustomSender(ITransactionalEmailSender sender)
        {
            _customSender = sender;
        }

        public static void ResetCustomSender()
        {
            _customSender = null;
        }

        public static bool IsRealDeliveryConfigured()
        {
            string provider = ConfigurationManager.AppSettings["EcoMix:EmailProvider"];
            if (string.Equals(provider, BrevoTransactionalEmailSender.ProviderName, StringComparison.OrdinalIgnoreCase))
            {
                return new BrevoTransactionalEmailSender().CanSendWithBrevo
                    && (_customSender == null || (_customSender is BrevoTransactionalEmailSender brevoSender
                        && brevoSender.CanSendWithBrevo));
            }

            return string.Equals(provider, "HttpApi", StringComparison.OrdinalIgnoreCase)
                && new HttpApiTransactionalEmailSender().CanSendWithResend
                && (_customSender == null || (_customSender is HttpApiTransactionalEmailSender httpSender
                    && httpSender.CanSendWithResend));
        }

        internal static bool IsLocalSimulationConfigured()
        {
            string provider = ConfigurationManager.AppSettings["EcoMix:EmailProvider"];
            return _customSender is SimulatedEmailService
                || (_customSender == null && (string.IsNullOrWhiteSpace(provider)
                    || string.Equals(provider, "Simulated", StringComparison.OrdinalIgnoreCase)));
        }

        internal static bool IsPilotRecipientAllowed(string email)
        {
            return !HttpApiTransactionalEmailSender.IsPilotEnabled
                || HttpApiTransactionalEmailSender.MatchesPilotRecipient(
                    email, ConfigurationManager.AppSettings["EcoMix:HttpEmail:PilotRecipient"]);
        }

        public static ITransactionalEmailSender CreateFromConfiguration()
        {
            if (_customSender != null)
            {
                return _customSender;
            }

            string provider = ConfigurationManager.AppSettings["EcoMix:EmailProvider"];

            if (string.Equals(provider, "Smtp", StringComparison.OrdinalIgnoreCase))
            {
                return new SmtpTransactionalEmailSender();
            }

            if (string.Equals(provider, "HttpApi", StringComparison.OrdinalIgnoreCase))
            {
                return new HttpApiTransactionalEmailSender();
            }

            if (string.Equals(provider, BrevoTransactionalEmailSender.ProviderName, StringComparison.OrdinalIgnoreCase))
            {
                return new BrevoTransactionalEmailSender();
            }

            // Proveedor predeterminado para desarrollo, CI y pruebas locales (D-03)
            return new SimulatedEmailService();
        }
    }
}
