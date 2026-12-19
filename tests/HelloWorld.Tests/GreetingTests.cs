using HelloWorld;

namespace HelloWorld.Tests;

public class GreetingTests
{
    [Fact]
    public void SaysHello()
    {
        Assert.Equal("Hello, world!", Greeting.Hello());
    }
}