using System;
using System.IO;

namespace CellMemo.Services
{
    /// <summary>
    /// 777Labs 標準の読み取り専用領域（アプリ本体）と書き込み可能領域（ユーザーデータ）のパス管理クラス。
    /// </summary>
    public sealed class AppPaths
    {
        public const string BrandName = "777Labs";
        public const string AppName = "CellMemo";

        public string AppBaseDirectory { get; } = AppContext.BaseDirectory;
        public string UserDataDirectory { get; private set; }
        public string LegacyUserDataDirectory { get; }

        public string SettingsFilePath => Path.Combine(UserDataDirectory, "settings.json");
        public string SessionDirectory => Path.Combine(UserDataDirectory, "session");
        public string SessionManifestPath => Path.Combine(SessionDirectory, "session_manifest.json");
        public string LogsDirectory => Path.Combine(UserDataDirectory, "logs");
        public string ErrorLogPath => Path.Combine(LogsDirectory, "error.log");

        public AppPaths(string? customUserDataDir = null, string? customLegacyDataDir = null)
        {
            string localAppData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
            if (string.IsNullOrWhiteSpace(localAppData))
            {
                localAppData = Path.GetTempPath();
            }

            UserDataDirectory = string.IsNullOrWhiteSpace(customUserDataDir)
                ? Path.Combine(localAppData, BrandName, AppName)
                : customUserDataDir;

            LegacyUserDataDirectory = string.IsNullOrWhiteSpace(customLegacyDataDir)
                ? Path.Combine(localAppData, AppName)
                : customLegacyDataDir;
        }

        /// <summary>
        /// ユーザー書き込み領域の必須ディレクトリを作成する（AppBaseDirectory へはフォールバックしない）。
        /// </summary>
        public void EnsureUserDirectories()
        {
            try
            {
                Directory.CreateDirectory(UserDataDirectory);
                Directory.CreateDirectory(SessionDirectory);
                Directory.CreateDirectory(LogsDirectory);
            }
            catch
            {
                // %LocalAppData% へ書き込めない特殊環境でもインストール先には書き込まず一時領域へ逃がす
                UserDataDirectory = Path.Combine(Path.GetTempPath(), BrandName, AppName);
                Directory.CreateDirectory(UserDataDirectory);
                Directory.CreateDirectory(SessionDirectory);
                Directory.CreateDirectory(LogsDirectory);
            }
        }

        /// <summary>
        /// 旧パス（%LocalAppData%\CellMemo）にデータがあり、新パスに未作成の場合のみ初回コピー移行する。
        /// </summary>
        public void MigrateFromLegacyIfNeeded()
        {
            try
            {
                if (string.Equals(
                    Path.GetFullPath(LegacyUserDataDirectory).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar),
                    Path.GetFullPath(UserDataDirectory).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar),
                    StringComparison.OrdinalIgnoreCase))
                {
                    return;
                }

                if (!Directory.Exists(LegacyUserDataDirectory))
                {
                    return;
                }

                // 新パスに既存の設定やセッションが既にある場合は上書きしない
                if (File.Exists(SettingsFilePath) || File.Exists(SessionManifestPath))
                {
                    return;
                }

                string legacySettings = Path.Combine(LegacyUserDataDirectory, "settings.json");
                string legacySessionDir = Path.Combine(LegacyUserDataDirectory, "session");
                bool hasLegacySettings = File.Exists(legacySettings);
                bool hasLegacySession = Directory.Exists(legacySessionDir);

                if (!hasLegacySettings && !hasLegacySession)
                {
                    return;
                }

                Directory.CreateDirectory(UserDataDirectory);

                if (hasLegacySettings && !File.Exists(SettingsFilePath))
                {
                    File.Copy(legacySettings, SettingsFilePath, overwrite: false);
                }

                if (hasLegacySession)
                {
                    string[] legacySessionFiles = Directory.GetFiles(legacySessionDir, "*.json", SearchOption.TopDirectoryOnly);
                    if (legacySessionFiles.Length > 0)
                    {
                        Directory.CreateDirectory(SessionDirectory);
                        foreach (string srcFile in legacySessionFiles)
                        {
                            string destFile = Path.Combine(SessionDirectory, Path.GetFileName(srcFile));
                            if (!File.Exists(destFile))
                            {
                                File.Copy(srcFile, destFile, overwrite: false);
                            }
                        }
                    }
                }
            }
            catch
            {
                // 自動移行の失敗で起動を阻害しない
            }
        }
    }
}
