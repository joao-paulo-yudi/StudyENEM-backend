using System.Net;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;
using Estudenem.Api.Http;

namespace Estudenem.Tests;

/// <summary>
/// API atrás do proxy, como na avaliação remota: navegador → Cloudflare → cloudflared → nginx → API.
/// O esquema e o IP precisam ser os do navegador; cabeçalhos vindos de fora das redes do Docker,
/// ignorados.
/// </summary>
public class ForwardedHeadersSetupTests
{
    private static async Task<HttpContext> SendAsync(string remoteIp, string forwardedFor, string forwardedProto,
        Dictionary<string, string?>? settings = null)
    {
        var options = new ForwardedHeadersOptions();
        var configuration = new ConfigurationBuilder().AddInMemoryCollection(settings ?? []).Build();
        ForwardedHeadersSetup.Configure(options, configuration);
        var middleware = new ForwardedHeadersMiddleware(_ => Task.CompletedTask, NullLoggerFactory.Instance, Options.Create(options));

        var context = new DefaultHttpContext();
        context.Request.Scheme = "http";
        context.Connection.RemoteIpAddress = IPAddress.Parse(remoteIp);
        context.Request.Headers["X-Forwarded-For"] = forwardedFor;
        context.Request.Headers["X-Forwarded-Proto"] = forwardedProto;
        await middleware.Invoke(context);
        return context;
    }

    [Fact]
    public async Task PeloTunelValemOEsquemaEOIpDoNavegador()
    {
        // O nginx (172.18.0.4) acrescenta o IP do cloudflared (172.18.0.5) ao do cliente, vindo da Cloudflare.
        var context = await SendAsync("172.18.0.4", "203.0.113.7, 172.18.0.5", "https");

        Assert.Equal("https", context.Request.Scheme);
        Assert.Equal(IPAddress.Parse("203.0.113.7"), context.Connection.RemoteIpAddress);
    }

    [Fact]
    public async Task EnderecoIPv4MapeadoEmIPv6DoKestrelEhReconhecidoComoProxy()
    {
        // Escutando em http://+:8080, o Kestrel informa o nginx como ::ffff:172.18.0.4.
        var context = await SendAsync("::ffff:172.18.0.4", "172.18.0.1", "https");

        Assert.Equal("https", context.Request.Scheme);
        Assert.Equal(IPAddress.Parse("172.18.0.1"), context.Connection.RemoteIpAddress);
    }

    [Fact]
    public async Task CabecalhosDeOrigemForaDaRedeDoDockerSaoIgnorados()
    {
        var context = await SendAsync("203.0.113.50", "198.51.100.1", "https");

        Assert.Equal("http", context.Request.Scheme);
        Assert.Equal(IPAddress.Parse("203.0.113.50"), context.Connection.RemoteIpAddress);
    }

    private static readonly Dictionary<string, string?> Nuvem = new()
    {
        ["ForwardedHeaders:TrustAllProxies"] = "true",
        ["ForwardedHeaders:ForwardLimit"] = "1",
    };

    [Fact]
    public async Task Configure_NuvemComProxyForaDasRedesPrivadas_UsaOIpDoNavegador()
    {
        // O proxy da plataforma (100.100.0.9, fora da RFC 1918) acrescenta o IP de quem o acessou.
        var context = await SendAsync("100.100.0.9", "203.0.113.7", "https", Nuvem);

        Assert.Equal("https", context.Request.Scheme);
        Assert.Equal(IPAddress.Parse("203.0.113.7"), context.Connection.RemoteIpAddress);
    }

    [Fact]
    public async Task Configure_NuvemComIpForjadoPeloNavegador_IgnoraOValorForjado()
    {
        // O navegador mandou "198.51.100.1"; o proxy acrescentou o IP real à direita.
        var context = await SendAsync("100.100.0.9", "198.51.100.1, 203.0.113.7", "https", Nuvem);

        Assert.Equal(IPAddress.Parse("203.0.113.7"), context.Connection.RemoteIpAddress);
    }
}
