using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using EcomixIA.Models;

namespace EcomixIA.Services
{
    public interface IRegistrationSafetyGate
    {
        bool IsRegistrationAllowed(ApplicationDbContext dbContext, out string denialReason);
        bool IsPublicRecoveryAllowed(ApplicationDbContext dbContext, out string denialReason);
    }

    public class RegistrationSafetyGate : IRegistrationSafetyGate
    {
        public const string SettingKey = "EcoMix:EnableRegistrationTesting";
        public const string AllowLocalMainDbKey = "EcoMix:AllowLocalMainDbRegistration";
        public const string MainDatabaseName = "EcomixIA";
        public const string AuthorizedTestDatabaseName = "EcomixIA_F2_Migration_Test";
        public const string PublicRegistrationKey = "EcoMix:EnablePublicRegistration";
        public const string PublicRecoveryKey = "EcoMix:EnablePublicRecovery";
        public const string PublicAccountBaseUrlKey = "EcoMix:PublicAccountBaseUrl";

        public bool IsRegistrationAllowed(ApplicationDbContext dbContext, out string denialReason)
        {
            bool allowed = IsAllowed(dbContext, PublicRegistrationKey);
            denialReason = allowed ? null : "El registro de cuentas está deshabilitado en este entorno.";
            return allowed;
        }

        public bool IsPublicRecoveryAllowed(ApplicationDbContext dbContext, out string denialReason)
        {
            bool allowed = IsAllowed(dbContext, PublicRecoveryKey);
            denialReason = allowed ? null : "La recuperación de contraseñas y el reenvío están deshabilitados en este entorno.";
            return allowed;
        }

        internal static Uri CanonicalAccountOrigin()
        {
            string value = ConfigurationManager.AppSettings[PublicAccountBaseUrlKey];
            if (Uri.TryCreate(value, UriKind.Absolute, out Uri uri) && uri.Scheme == Uri.UriSchemeHttps
                && string.IsNullOrEmpty(uri.UserInfo) && uri.AbsolutePath == "/"
                && string.IsNullOrEmpty(uri.Query) && string.IsNullOrEmpty(uri.Fragment))
            {
                return uri;
            }

            return null;
        }

        private static bool IsAllowed(ApplicationDbContext dbContext, string publicFlag)
        {
            string connection = dbContext?.Database.Connection?.ConnectionString;
            if (string.IsNullOrWhiteSpace(connection))
            {
                return false;
            }

            SqlConnectionStringBuilder target;
            try
            {
                target = new SqlConnectionStringBuilder(connection);
            }
            catch (ArgumentException)
            {
                return false;
            }

            string server = NormalizeServer(target.DataSource);
            string database = target.InitialCatalog;
            bool local = IsLocalServer(server) && IsEnabled(SettingKey);
            bool isolated = IsIsolatedDatabase(database);

            if (HttpApiTransactionalEmailSender.IsPilotEnabled)
            {
                return local && isolated && target.IntegratedSecurity && HttpContext.Current?.Request?.IsLocal == true
                    && CanonicalAccountOrigin()?.IsLoopback == true
                    && TransactionalEmailSenderFactory.IsRealDeliveryConfigured();
            }

            if (local && TransactionalEmailSenderFactory.IsLocalSimulationConfigured())
            {
                return isolated || (string.Equals(database, MainDatabaseName, StringComparison.OrdinalIgnoreCase)
                    && IsEnabled(AllowLocalMainDbKey));
            }

            string expectedServer = NormalizeServer(ConfigurationManager.AppSettings["EcoMix:PublicAccounts:SqlServer"]);
            string expectedDatabase = ConfigurationManager.AppSettings["EcoMix:PublicAccounts:Database"];
            return IsEnabled(publicFlag) && CanonicalAccountOrigin() != null
                && !string.IsNullOrWhiteSpace(expectedServer) && !string.IsNullOrWhiteSpace(expectedDatabase)
                && string.Equals(server, expectedServer, StringComparison.OrdinalIgnoreCase)
                && string.Equals(database, expectedDatabase, StringComparison.OrdinalIgnoreCase)
                && target.Encrypt && !target.TrustServerCertificate
                && TransactionalEmailSenderFactory.IsRealDeliveryConfigured();
        }

        private static bool IsEnabled(string key)
        {
            return string.Equals(ConfigurationManager.AppSettings[key], "true", StringComparison.OrdinalIgnoreCase);
        }

        private static string NormalizeServer(string server)
        {
            server = server?.Trim() ?? string.Empty;
            if (server.StartsWith("tcp:", StringComparison.OrdinalIgnoreCase))
            {
                server = server.Substring(4);
            }
            if (server.EndsWith(",1433", StringComparison.Ordinal))
            {
                server = server.Substring(0, server.Length - 5);
            }
            return server;
        }

        private static bool IsLocalServer(string server)
        {
            return server.StartsWith("(localdb)\\", StringComparison.OrdinalIgnoreCase)
                || server.StartsWith(".\\", StringComparison.Ordinal)
                || string.Equals(server, "localhost", StringComparison.OrdinalIgnoreCase)
                || string.Equals(server, "127.0.0.1", StringComparison.Ordinal)
                || string.Equals(server, "(local)", StringComparison.OrdinalIgnoreCase);
        }

        private static bool IsIsolatedDatabase(string database)
        {
            return string.Equals(database, AuthorizedTestDatabaseName, StringComparison.OrdinalIgnoreCase)
                || database.EndsWith("_Test", StringComparison.OrdinalIgnoreCase)
                || database.EndsWith("_Trial", StringComparison.OrdinalIgnoreCase);
        }
    }
}