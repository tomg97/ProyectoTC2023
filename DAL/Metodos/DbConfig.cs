using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Text.RegularExpressions;
using Microsoft.Win32;

namespace DAL.Metodos {
    public sealed class DbConfig {
        private const string RegistrySubKey = @"SOFTWARE\GrañaCorp\ComercializAR";

        private static readonly Lazy<DbConfig> _instance = new Lazy<DbConfig>(() => new DbConfig());
        public static DbConfig Instance => _instance.Value;
        public string ConnectionString { get; }

        private DbConfig() {
            ConnectionString = GetConnectionString();
        }

        private static string GetConnectionString() {
            string configured = Environment.GetEnvironmentVariable("COMERCIALIZAR_CONNECTION_STRING");
            if (!string.IsNullOrWhiteSpace(configured)) {
                return configured;
            }

            string fromInstall = TryGetInstalledConnectionString();
            if (!string.IsNullOrWhiteSpace(fromInstall)) {
                return fromInstall;
            }

            ConnectionStringSettingsCollection settings = ConfigurationManager.ConnectionStrings;
            if (settings != null) {
                ConnectionStringSettings connection = settings["ComercializAR"]
                    ?? settings["DAL.Properties.Settings.ComercializARConnectionString"]
                    ?? settings["ProyectoTC2023.Properties.Settings.ComercializARConnectionString"];

                if (connection != null && !string.IsNullOrWhiteSpace(connection.ConnectionString)) {
                    return connection.ConnectionString;
                }
            }

            try {
                return DAL.Properties.Settings.Default.ComercializARConnectionString;
            } catch {
                return string.Empty;
            }
        }

        private static string TryGetInstalledConnectionString() {
            string fromRegistry = TryGetConnectionStringFromRegistry(RegistryHive.LocalMachine)
                ?? TryGetConnectionStringFromRegistry(RegistryHive.CurrentUser);
            if (!string.IsNullOrWhiteSpace(fromRegistry)) {
                return fromRegistry;
            }

            string[] jsonPaths = {
                Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData),
                    "GrañaCorp", "ComercializAR", "connection.json"),
                Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    "GrañaCorp", "ComercializAR", "connection.json"),
                Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "ComercializAR.connection.json")
            };

            foreach (string path in jsonPaths) {
                string fromFile = TryGetConnectionStringFromJsonFile(path);
                if (!string.IsNullOrWhiteSpace(fromFile)) {
                    return fromFile;
                }
            }

            return null;
        }

        private static string TryGetConnectionStringFromRegistry(RegistryHive hive) {
            try {
                RegistryView view = hive == RegistryHive.LocalMachine
                    ? RegistryView.Registry32
                    : RegistryView.Default;

                using (RegistryKey baseKey = RegistryKey.OpenBaseKey(hive, view)) {
                    using (RegistryKey key = baseKey.OpenSubKey(RegistrySubKey, false)) {
                        return ReadConnectionFromRegistryKey(key);
                    }
                }
            } catch {
                return null;
            }
        }

        private static string ReadConnectionFromRegistryKey(RegistryKey key) {
            if (key == null) {
                return null;
            }

            string stored = key.GetValue("ConnectionString") as string;
            if (!string.IsNullOrWhiteSpace(stored)) {
                return stored;
            }

            string sqlServer = key.GetValue("SqlServer") as string;
            if (string.IsNullOrWhiteSpace(sqlServer) || sqlServer.Equals("AUTO", StringComparison.OrdinalIgnoreCase)) {
                return null;
            }

            string database = key.GetValue("Database") as string;
            if (string.IsNullOrWhiteSpace(database)) {
                database = "ComercializAR";
            }

            var builder = new SqlConnectionStringBuilder {
                DataSource = sqlServer,
                InitialCatalog = database,
                IntegratedSecurity = true
            };
            return builder.ConnectionString;
        }

        private static string TryGetConnectionStringFromJsonFile(string path) {
            try {
                if (!File.Exists(path)) {
                    return null;
                }

                return ParseConnectionJson(File.ReadAllText(path));
            } catch {
                return null;
            }
        }

        private static string ParseConnectionJson(string json) {
            if (string.IsNullOrWhiteSpace(json)) {
                return null;
            }

            string stored = ExtractJsonString(json, "ConnectionString");
            if (!string.IsNullOrWhiteSpace(stored)) {
                return stored;
            }

            string sqlServer = ExtractJsonString(json, "SqlServer");
            if (string.IsNullOrWhiteSpace(sqlServer) || sqlServer.Equals("AUTO", StringComparison.OrdinalIgnoreCase)) {
                return null;
            }

            string database = ExtractJsonString(json, "Database") ?? "ComercializAR";
            var builder = new SqlConnectionStringBuilder {
                DataSource = sqlServer,
                InitialCatalog = database,
                IntegratedSecurity = true
            };
            return builder.ConnectionString;
        }

        private static string ExtractJsonString(string json, string propertyName) {
            Match match = Regex.Match(
                json,
                "\"" + Regex.Escape(propertyName) + "\"\\s*:\\s*\"([^\"]*)\"",
                RegexOptions.IgnoreCase);
            return match.Success ? match.Groups[1].Value : null;
        }
    }
}