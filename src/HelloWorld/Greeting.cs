using System.Globalization;

namespace HelloWorld;

/// <summary>The wording at the top of the home page: the greeting and today's date.</summary>
public static class Greeting
{
    /// <summary>"Hello, Sam!" when a name is saved, otherwise "Hello, world!".</summary>
    public static string Hello(string? savedName = null) =>
        string.IsNullOrWhiteSpace(savedName) ? "Hello, world!" : $"Hello, {VisitorName.Tidy(savedName)}!";

    /// <summary>"Today is December 19, 2026.", in the date style of docs/DESIGN-STANDARDS.md.</summary>
    public static string TodayIs(DateOnly today) =>
        $"Today is {today.ToString("MMMM d, yyyy", CultureInfo.InvariantCulture)}.";
}
