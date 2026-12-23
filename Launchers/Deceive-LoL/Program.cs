using Launcher.Core;
namespace Deceive.LoL;
internal static class Program
{
    [STAThread]
    private static void Main() => Launcher.Run("lol", "League of Legends");
}
