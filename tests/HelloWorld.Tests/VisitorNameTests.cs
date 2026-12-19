using HelloWorld;

namespace HelloWorld.Tests;

public class VisitorNameTests
{
    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("    ")]
    public void AnEmptyNameIsRefused(string? typedName)
    {
        Assert.Equal("Type your name, then select Save name.", VisitorName.ErrorFor(typedName));
    }

    [Fact]
    public void AnOrdinaryNameIsAccepted()
    {
        Assert.Null(VisitorName.ErrorFor("Sam"));
    }

    [Fact]
    public void ANameOfExactly50CharactersIsAccepted()
    {
        Assert.Null(VisitorName.ErrorFor(new string('a', 50)));
    }

    [Fact]
    public void ANameOf51CharactersIsRefused()
    {
        Assert.Equal(
            "Your name can be up to 50 characters. Shorten it, then select Save name.",
            VisitorName.ErrorFor(new string('a', 51)));
    }

    [Fact]
    public void SpacesAroundTheNameDontCountTowardsTheLimit()
    {
        Assert.Null(VisitorName.ErrorFor("   " + new string('a', 50) + "   "));
    }

    [Fact]
    public void EachEmojiCountsAsOneCharacter()
    {
        var fiftyEmoji = string.Concat(Enumerable.Repeat("😀", 50));
        Assert.Null(VisitorName.ErrorFor(fiftyEmoji));
        Assert.Equal(VisitorName.TooLongError, VisitorName.ErrorFor(fiftyEmoji + "😀"));
    }

    [Fact]
    public void TidyingRemovesSpacesAtTheStartAndEndOnly()
    {
        Assert.Equal("Sam Lee", VisitorName.Tidy("  Sam Lee  "));
    }
}
