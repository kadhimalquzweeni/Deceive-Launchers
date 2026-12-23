namespace Deceive.LoL;

internal static class Program
{
    [STAThread]
    private static void Main() => Launcher.Core.Launcher.Run("lol", "League of Legends");
}
