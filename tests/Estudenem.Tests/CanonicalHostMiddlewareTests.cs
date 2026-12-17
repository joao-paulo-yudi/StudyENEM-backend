using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using Estudenem.Api.Http;

namespace Estudenem.Tests;

/// <summary>
/// Domínio sem www redirecionado com 301 para o endereço canônico do Site__Url, sem afetar o /health, o
/// /ads.txt do AdSense nem os outros hostnames.
/// </summary>
public class CanonicalHostMiddlewareTests
{
    private const string SiteUrl = "https://www.estudenem.com.br";

    private static async Task<(HttpContext Context, bool NextCalled)> SendAsync(string host, string path,
        string? siteUrl = SiteUrl, string method = "GET", string query = "")
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { ["Site:Url"] = siteUrl })
            .Build();
        bool nextCalled = false;
        var middleware = new CanonicalHostMiddleware(_ => { nextCalled = true; return Task.CompletedTask; }, configuration);

        var context = new DefaultHttpContext();
        context.Request.Method = method;
        context.Request.Scheme = "https";
        context.Request.Host = new HostString(host);
        context.Request.Path = path;
        context.Request.QueryString = new QueryString(query);
        await middleware.InvokeAsync(context);
        return (context, nextCalled);
    }

    [Fact]
    public async Task DominioSemWww_RedirecionaCom301ParaOCanonicoMantendoCaminhoEConsulta()
    {
        var (context, nextCalled) = await SendAsync("estudenem.com.br", "/enem/2022/questao/42", query: "?a=1");

        Assert.False(nextCalled);
        Assert.Equal(StatusCodes.Status301MovedPermanently, context.Response.StatusCode);
        Assert.Equal("https://www.estudenem.com.br/enem/2022/questao/42?a=1", context.Response.Headers.Location);
    }

    [Fact]
    public async Task DominioSemWwwEmMaiusculasComPorta_TambemRedireciona()
    {
        var (context, _) = await SendAsync("EstudEnem.com.br:443", "/");

        Assert.Equal(StatusCodes.Status301MovedPermanently, context.Response.StatusCode);
        Assert.Equal("https://www.estudenem.com.br/", context.Response.Headers.Location);
    }

    [Theory]
    [InlineData("/health")]
    [InlineData("/ads.txt")]
    [InlineData("/ADS.TXT")]
    [InlineData("/.well-known/acme-challenge/token")]
    public async Task CaminhosQueODominioRaizPrecisaResponder_NaoSaoRedirecionados(string path)
    {
        var (context, nextCalled) = await SendAsync("estudenem.com.br", path);

        Assert.True(nextCalled);
        Assert.Equal(StatusCodes.Status200OK, context.Response.StatusCode);
    }

    [Fact]
    public async Task CaminhoQueSoComecaComHealth_EhRedirecionado()
    {
        var (context, _) = await SendAsync("estudenem.com.br", "/healthz");

        Assert.Equal(StatusCodes.Status301MovedPermanently, context.Response.StatusCode);
    }

    [Theory]
    [InlineData("www.estudenem.com.br")]
    [InlineData("estudenem.abc123.brazilsouth.azurecontainerapps.io")]
    [InlineData("localhost:8080")]
    [InlineData("outro.com.br")]
    public async Task OutrosHosts_PassamDireto(string host)
    {
        var (context, nextCalled) = await SendAsync(host, "/enem/2022");

        Assert.True(nextCalled);
        Assert.Equal(StatusCodes.Status200OK, context.Response.StatusCode);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("https://estudenem.com.br")]
    [InlineData("nao-e-um-endereco")]
    public async Task SemSiteUrlComWww_NadaMuda(string? siteUrl)
    {
        var (context, nextCalled) = await SendAsync("estudenem.com.br", "/", siteUrl);

        Assert.True(nextCalled);
        Assert.Equal(StatusCodes.Status200OK, context.Response.StatusCode);
    }

    [Fact]
    public async Task Post_RecebeStatus308_QueMantemOMetodo()
    {
        var (context, _) = await SendAsync("estudenem.com.br", "/api/auth/login", method: "POST");

        Assert.Equal(StatusCodes.Status308PermanentRedirect, context.Response.StatusCode);
        Assert.Equal("https://www.estudenem.com.br/api/auth/login", context.Response.Headers.Location);
    }
}
