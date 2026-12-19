using Bunit;
using HelloWorld.Components.Pages;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Time.Testing;
using Microsoft.JSInterop;

namespace HelloWorld.Tests;

/// <summary>
/// The home page (ticket #1), with a pretend browser: its date, its saved name,
/// and whether it lets the site save data are set up by each test.
/// </summary>
public class HomePageTests : BunitContext
{
    private const string SaveError = "We couldn't remember your name on this browser. We'll greet you by name until you leave this page. To be remembered next time, allow this site to save data in your browser settings, then select Save name again.";
    private const string ForgetError = "We couldn't forget your name on this browser. Select Forget my name to try again, or clear this site's data in your browser settings.";
    private const string ForgottenMessage = "We've forgotten your name on this browser. To be greeted by name again, type your name and select Save name.";

    private readonly FakeTimeProvider _clock = new();
    private readonly BunitJSModuleInterop _browser;

    public HomePageTests()
    {
        Services.AddSingleton<TimeProvider>(_clock);
        _browser = JSInterop.SetupModule("./Components/Pages/Home.razor.js");
        _browser.Setup<string>("readToday").SetResult("2026-12-19");
        JSInterop.SetupVoid("Blazor._internal.domWrapper.focus", _ => true);
    }

    private IRenderedComponent<Home> OpenPage(string? savedName = null)
    {
        _browser.Setup<string?>("readSavedName").SetResult(savedName);
        return Render<Home>();
    }

    private static string Heading(IRenderedComponent<Home> page) => page.Find("h1").TextContent;

    private static string[] ButtonTexts(IRenderedComponent<Home> page) =>
        page.FindAll("button").Select(button => button.TextContent.Trim()).ToArray();

    [Fact]
    public void ShowsLoadingUntilTheBrowserHasAnswered()
    {
        _browser.Setup<string?>("readSavedName"); // The browser hasn't answered yet.

        var page = Render<Home>();

        Assert.Contains("Loading…", page.Markup);
        Assert.Empty(page.FindAll("h1"));
        Assert.Empty(page.FindAll("form"));
    }

    [Fact]
    public void FirstVisitSaysHelloWorldWithTodaysDate()
    {
        var page = OpenPage();

        Assert.Equal("Hello, world!", Heading(page));
        Assert.Equal("Today is December 19, 2026.", page.Find("p.text-secondary").TextContent);
        Assert.Equal("Your name (required)", page.Find("label").TextContent);
        Assert.Equal("", page.Find("input").GetAttribute("value") ?? "");
        Assert.Equal(["Save name"], ButtonTexts(page));
        Assert.Empty(page.FindAll(".alert"));
        Assert.DoesNotContain("Welcome to your new app.", page.Markup);
    }

    [Fact]
    public void ReturningVisitorIsGreetedByTheirSavedName()
    {
        var page = OpenPage(savedName: "Sam");

        Assert.Equal("Hello, Sam!", Heading(page));
        Assert.Equal("Sam", page.Find("input").GetAttribute("value"));
        Assert.Equal(["Save name", "Forget my name"], ButtonTexts(page));
    }

    [Fact]
    public void ASavedNameThatBreaksTheRulesIsIgnored()
    {
        var page = OpenPage(savedName: new string('a', 51));

        Assert.Equal("Hello, world!", Heading(page));
    }

    [Fact]
    public void WhenTheBrowserWontShareTheSavedNameThePageStillWorks()
    {
        _browser.Setup<string?>("readSavedName").SetException(new JSException("Access denied"));

        var page = Render<Home>();

        Assert.Equal("Hello, world!", Heading(page));
        Assert.Empty(page.FindAll(".alert"));
    }

    [Fact]
    public void SavingANameGreetsTheVisitorAndThanksThem()
    {
        var save = _browser.SetupVoid("saveName", "Sam").SetVoidResult();
        var page = OpenPage();

        page.Find("input").Input("  Sam  ");
        page.Find("form").Submit();

        Assert.Equal("Hello, Sam!", Heading(page));
        Assert.Equal("✓ Thanks, Sam. We'll greet you by name next time you visit on this browser.", page.Find(".alert-success").TextContent);
        Assert.Equal(["Save name", "Forget my name"], ButtonTexts(page));
        Assert.Single(save.Invocations);
    }

    [Fact]
    public void TheSuccessMessageGoesAwayAfter5Seconds()
    {
        _browser.SetupVoid("saveName", "Sam").SetVoidResult();
        var page = OpenPage();
        page.Find("input").Input("Sam");
        page.Find("form").Submit();

        _clock.Advance(TimeSpan.FromSeconds(4));
        Assert.Single(page.FindAll(".alert-success"));

        _clock.Advance(TimeSpan.FromSeconds(1));
        page.WaitForAssertion(() => Assert.Empty(page.FindAll(".alert")));
    }

    [Fact]
    public void SavingADifferentNameReplacesTheOldOne()
    {
        _browser.SetupVoid("saveName", "Alex").SetVoidResult();
        var page = OpenPage(savedName: "Sam");

        page.Find("input").Input("Alex");
        page.Find("form").Submit();

        Assert.Equal("Hello, Alex!", Heading(page));
    }

    [Fact]
    public void TheSaveButtonSaysSavingWhileItWorks()
    {
        var save = _browser.SetupVoid("saveName", "Sam");
        var page = OpenPage();
        page.Find("input").Input("Sam");

        page.Find("form").Submit();

        var button = page.Find("button");
        Assert.Equal("Saving…", button.TextContent.Trim());
        Assert.True(button.HasAttribute("disabled"));

        save.SetVoidResult();
        page.WaitForAssertion(() => Assert.Equal("Save name", page.Find("button").TextContent.Trim()));
    }

    [Fact]
    public void SavingOnlySpacesShowsAnErrorAndKeepsTheSavedName()
    {
        var page = OpenPage(savedName: "Sam");

        page.Find("input").Input("   ");
        page.Find("form").Submit();

        Assert.Equal("Hello, Sam!", Heading(page));
        Assert.Equal("Type your name, then select Save name.", page.Find(".invalid-feedback").TextContent);
        Assert.Contains("is-invalid", page.Find("input").ClassName);
        Assert.DoesNotContain(_browser.Invocations, call => call.Identifier == "saveName");
        Assert.Single(JSInterop.Invocations["Blazor._internal.domWrapper.focus"]);
    }

    [Fact]
    public void TheEmptyNameErrorGoesOnceANameIsTyped()
    {
        var page = OpenPage();
        page.Find("form").Submit();
        Assert.Single(page.FindAll(".invalid-feedback"));

        page.Find("input").Input("S");

        Assert.Empty(page.FindAll(".invalid-feedback"));
    }

    [Fact]
    public void A50CharacterNameIsSaved()
    {
        var fiftyCharacters = new string('a', 50);
        _browser.SetupVoid("saveName", fiftyCharacters).SetVoidResult();
        var page = OpenPage();

        page.Find("input").Input(fiftyCharacters);
        page.Find("form").Submit();

        Assert.Equal($"Hello, {fiftyCharacters}!", Heading(page));
        Assert.Contains("text-break", page.Find("h1").ClassName); // Long names wrap instead of running off the screen.
        Assert.Empty(page.FindAll(".invalid-feedback"));
    }

    [Fact]
    public void A51CharacterNameIsRefusedAndKeptInTheField()
    {
        var fiftyOneCharacters = new string('a', 51);
        var page = OpenPage(savedName: "Sam");

        page.Find("input").Input(fiftyOneCharacters);
        page.Find("form").Submit();

        Assert.Equal("Hello, Sam!", Heading(page));
        Assert.Equal("Your name can be up to 50 characters. Shorten it, then select Save name.", page.Find(".invalid-feedback").TextContent);
        Assert.Equal(fiftyOneCharacters, page.Find("input").GetAttribute("value"));
        Assert.DoesNotContain(_browser.Invocations, call => call.Identifier == "saveName");
    }

    [Fact]
    public void LeavingTheFieldWithATooLongNameShowsTheErrorStraightAway()
    {
        var page = OpenPage();

        page.Find("input").Input(new string('a', 51));
        page.Find("input").Blur();

        Assert.Equal(VisitorName.TooLongError, page.Find(".invalid-feedback").TextContent);
    }

    [Fact]
    public void LeavingTheFieldEmptyDoesNotShowAnError()
    {
        var page = OpenPage();

        page.Find("input").Blur();

        Assert.Empty(page.FindAll(".invalid-feedback"));
    }

    [Fact]
    public void TheTooLongErrorGoesOnceTheNameIsShortened()
    {
        var page = OpenPage();
        page.Find("input").Input(new string('a', 51));
        page.Find("input").Blur();

        page.Find("input").Input(new string('a', 50));

        Assert.Empty(page.FindAll(".invalid-feedback"));
    }

    [Fact]
    public void WhenTheBrowserBlocksSavingTheVisitorIsGreetedForThisVisitAndTold()
    {
        _browser.SetupVoid("saveName", "Sam").SetException(new JSException("Storage blocked"));
        var page = OpenPage();

        page.Find("input").Input("Sam");
        page.Find("form").Submit();

        Assert.Equal("Hello, Sam!", Heading(page));
        Assert.Equal(SaveError, page.Find(".alert-danger").TextContent);
        Assert.Equal(["Save name", "Forget my name"], ButtonTexts(page));

        _clock.Advance(TimeSpan.FromSeconds(10));
        Assert.Single(page.FindAll(".alert-danger")); // Errors stay until the visitor acts.
    }

    [Fact]
    public void ForgetMyNameGoesBackToHelloWorld()
    {
        _browser.SetupVoid("forgetName").SetVoidResult();
        var page = OpenPage(savedName: "Sam");

        page.FindAll("button")[1].Click();

        Assert.Equal("Hello, world!", Heading(page));
        Assert.Equal("", page.Find("input").GetAttribute("value"));
        Assert.Equal(["Save name"], ButtonTexts(page));
        Assert.Equal("✓ " + ForgottenMessage, page.Find(".alert-success").TextContent);
        Assert.Single(JSInterop.Invocations["Blazor._internal.domWrapper.focus"]);
    }

    [Fact]
    public void TheForgetButtonSaysForgettingWhileItWorks()
    {
        var forget = _browser.SetupVoid("forgetName");
        var page = OpenPage(savedName: "Sam");

        page.FindAll("button")[1].Click();

        var button = page.FindAll("button")[1];
        Assert.Equal("Forgetting…", button.TextContent.Trim());
        Assert.True(button.HasAttribute("disabled"));
        Assert.True(page.FindAll("button")[0].HasAttribute("disabled"));

        forget.SetVoidResult();
        page.WaitForAssertion(() => Assert.Equal("Hello, world!", Heading(page)));
    }

    [Fact]
    public void WhenTheBrowserBlocksForgettingTheNameIsKeptAndTheVisitorIsTold()
    {
        _browser.SetupVoid("forgetName").SetException(new JSException("Storage blocked"));
        var page = OpenPage(savedName: "Sam");

        page.FindAll("button")[1].Click();

        Assert.Equal("Hello, Sam!", Heading(page));
        Assert.Equal("Sam", page.Find("input").GetAttribute("value"));
        Assert.Equal(ForgetError, page.Find(".alert-danger").TextContent);
    }

    [Fact]
    public void AfterABlockedSaveForgetMyNameStillGoesBackToHelloWorld()
    {
        _browser.SetupVoid("saveName", "Sam").SetException(new JSException("Storage blocked"));
        _browser.SetupVoid("forgetName").SetException(new JSException("Storage blocked"));
        var page = OpenPage();
        page.Find("input").Input("Sam");
        page.Find("form").Submit();

        page.FindAll("button")[1].Click();

        Assert.Equal("Hello, world!", Heading(page));
        Assert.Equal("✓ " + ForgottenMessage, page.Find(".alert-success").TextContent);
    }

    [Fact]
    public void WhenAnEarlierNameIsStillSavedABlockedForgetShowsTheError()
    {
        _browser.SetupVoid("saveName", "Alex").SetException(new JSException("Storage blocked"));
        _browser.SetupVoid("forgetName").SetException(new JSException("Storage blocked"));
        var page = OpenPage(savedName: "Sam");
        page.Find("input").Input("Alex");
        page.Find("form").Submit();

        page.FindAll("button")[1].Click();

        // "Sam" is still in the browser, so saying it was forgotten would be untrue.
        Assert.Equal("Hello, Alex!", Heading(page));
        Assert.Equal(ForgetError, page.Find(".alert-danger").TextContent);
        Assert.Empty(page.FindAll(".alert-success"));
    }

    [Fact]
    public void ForgettingClearsAFieldError()
    {
        _browser.SetupVoid("forgetName").SetVoidResult();
        var page = OpenPage(savedName: "Sam");
        page.Find("input").Input("");
        page.Find("form").Submit();

        page.FindAll("button")[1].Click();

        Assert.Empty(page.FindAll(".invalid-feedback"));
    }
}
