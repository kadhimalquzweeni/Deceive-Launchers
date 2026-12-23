using System.Diagnostics;
using System.Windows.Forms;

namespace Launcher.Core;

public static class Launcher
{
    public static void Run(string gameArgument, string gameName)
    {
        var launcherDirectory = AppContext.BaseDirectory;
        var deceivePath = Path.Combine(launcherDirectory, "Deceive.exe");

        if (!File.Exists(deceivePath))
        {
            MessageBox.Show(
                $"Could not find Deceive.exe.\n\nPlace this launcher in the same folder as Deceive.exe, then try again.\n\nExpected location:\n{deceivePath}",
                $"Deceive — {gameName}", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }

        try
        {
            var startInfo = new ProcessStartInfo
            {
                FileName = deceivePath,
                WorkingDirectory = launcherDirectory,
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
}
