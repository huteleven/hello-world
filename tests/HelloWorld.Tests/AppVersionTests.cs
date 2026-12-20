using Bunit;
using HelloWorld.Components.Layout;
using Microsoft.AspNetCore.Components;

namespace HelloWorld.Tests;

/// <summary>The version footer on every page (ticket #10).</summary>
public class AppVersionTests : BunitContext
{
    [Fact]
    public void TheFooterShowsTheVersionItIsGiven()
    {
        Assert.Equal("Version 1.0.0", AppVersion.FooterText("1.0.0"));
        Assert.Equal("Version 2.3.4", AppVersion.FooterText("2.3.4"));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void TheFooterSaysVersionUnknownWhenNoVersionIsGiven(string? version)
    {
        Assert.Equal("Version unknown", AppVersion.FooterText(version));
    }

    [Fact]
    public void TheVersionComesFromTheProjectFileWithoutTheCommitAdded()
    {
        // The project file's Version setting is built into the app; reading it back must give the same number.
        var builtVersion = typeof(AppVersion).Assembly.GetName().Version!.ToString(3);

        Assert.Equal(builtVersion, AppVersion.Current);
    }

    [Fact]
    public void EveryPageShowsTheVersionInAFooterUnderItsContent()
    {
        var layout = Render<MainLayout>(parameters => parameters
            .Add(l => l.Body, (RenderFragment)(builder => builder.AddMarkupContent(0, "<h1>Any page</h1>"))));

        var footer = layout.Find("main > footer");
        Assert.Equal(AppVersion.FooterText(AppVersion.Current), footer.TextContent);
        Assert.Equal("border-top px-4 py-2 small text-secondary", footer.ClassName);
        Assert.Equal("ARTICLE", footer.PreviousElementSibling!.TagName); // Directly after the page content.
    }
}
