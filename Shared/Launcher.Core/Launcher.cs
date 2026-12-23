using System.Diagnostics;
using System.Reflection;
using System.Windows.Forms;

namespace Launcher.Core;

public static class Launcher
{
    // Bump this when the pinned upstream Deceive build changes.
    private const string PayloadVersion = "1.18.0-18629fdd";

    public static void Run(string gameArgument, string gameName)
    {
        try
        {
            var installDirectory = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "Deceive-Launchers",
                PayloadVersion);

            Directory.CreateDirectory(installDirectory);

            var deceivePath = Path.Combine(installDirectory, "Deceive.exe");
            var licensePath = Path.Combine(installDirectory, "Deceive-GPL-3.0.txt");

            ExtractResourceIfMissing("Launcher.Core.Deceive.exe", deceivePath);
            ExtractResourceIfMissing("Launcher.Core.Deceive-GPL-3.0.txt", licensePath);

            var startInfo = new ProcessStartInfo
            {
                FileName = deceivePath,
                WorkingDirectory = installDirectory,
                UseShellExecute = false
            };
            startInfo.ArgumentList.Add(gameArgument);
            Process.Start(startInfo);
        }
        catch (Exception exception)
        {
            MessageBox.Show(
                $"Deceive could not be started for {gameName}.\n\n{exception.Message}",
                $"Deceive — {gameName}", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private static void ExtractResourceIfMissing(string resourceName, string destinationPath)
    {
        if (File.Exists(destinationPath))
            return;

        using var resource = typeof(Launcher).Assembly.GetManifestResourceStream(resourceName)
            ?? throw new InvalidOperationException($"The embedded resource '{resourceName}' is missing.");

        try
        {
            using var destination = new FileStream(destinationPath, FileMode.CreateNew, FileAccess.Write, FileShare.None);
            resource.CopyTo(destination);
        }
        catch (IOException) when (File.Exists(destinationPath))
        {
            // Another launcher instance extracted the same payload at the same time.
        }
    }
}
