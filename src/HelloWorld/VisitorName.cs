using System.Globalization;

namespace HelloWorld;

/// <summary>
/// The rules for the name a visitor types on the home page (ticket #1):
/// spaces at the start and end are removed, and it must be 1 to 50 characters.
/// </summary>
public static class VisitorName
{
    public const int MaxLength = 50;

    public const string EmptyError = "Type your name, then select Save name.";
    // Keep the "50" in this wording the same as MaxLength.
    public const string TooLongError = "Your name can be up to 50 characters. Shorten it, then select Save name.";

    /// <summary>The name as it is saved and shown: spaces at the start and end removed.</summary>
    public static string Tidy(string? typedName) => typedName?.Trim() ?? "";

    /// <summary>
    /// True when the tidied name is over the limit. Characters are counted as a person
    /// sees them, so an emoji or an accented letter counts as one.
    /// </summary>
    public static bool IsTooLong(string? typedName) =>
        new StringInfo(Tidy(typedName)).LengthInTextElements > MaxLength;

    /// <summary>The error to show under the name field, or null when the name can be saved.</summary>
    public static string? ErrorFor(string? typedName)
    {
        if (Tidy(typedName).Length == 0)
        {
            return EmptyError;
        }

        return IsTooLong(typedName) ? TooLongError : null;
    }
}
