using HelloWorld;

namespace HelloWorld.Tests;

public class GreetingTests
{
    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void SaysHelloWorldWhenNoNameIsSaved(string? savedName)
    {
        Assert.Equal("Hello, world!", Greeting.Hello(savedName));
    }

    [Fact]
    public void GreetsTheVisitorByName()
    {
        Assert.Equal("Hello, Sam!", Greeting.Hello("Sam"));
    }

    [Fact]
    public void LeavesOutSpacesAroundTheName()
    {
        Assert.Equal("Hello, Sam!", Greeting.Hello("  Sam  "));
    }

    [Theory]
    [InlineData(2026, 12, 19, "Today is December 19, 2026.")]
    [InlineData(2027, 3, 1, "Today is March 1, 2027.")]
    [InlineData(2027, 3, 2, "Today is March 2, 2027.")]
    [InlineData(2027, 3, 11, "Today is March 11, 2027.")]
    [InlineData(2027, 3, 31, "Today is March 31, 2027.")]
    public void WritesTodaysDateInTheStandardStyle(int year, int month, int day, string expected)
    {
        Assert.Equal(expected, Greeting.TodayIs(new DateOnly(year, month, day)));
    }
}
