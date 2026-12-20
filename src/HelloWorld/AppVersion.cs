using System.Reflection;

namespace HelloWorld;

/// <summary>The app's version, shown in the footer of every page (ticket #10).</summary>
public static class AppVersion
{
    /// <summary>
    /// The version set in HelloWorld.csproj (the <c>Version</c> setting, raised at each release),
    /// or null if the built app doesn't carry one.
    /// </summary>
    public static string? Current { get; } = ReadFromBuiltApp();

    /// <summary>"Version 1.0.0", or "Version unknown" when no version is given.</summary>
    public static string FooterText(string? version) =>
        string.IsNullOrWhiteSpace(version) ? "Version unknown" : $"Version {version.Trim()}";

    private static string? ReadFromBuiltApp()
    {
        var informationalVersion = typeof(AppVersion).Assembly
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion;

        // The build adds the commit after a "+" (for example "1.0.0+d0f6dea..."). People only need the number.
        return informationalVersion?.Split('+')[0];
    }
}
