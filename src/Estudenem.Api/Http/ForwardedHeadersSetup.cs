using System.Net;
using Microsoft.AspNetCore.HttpOverrides;
using IPNetwork = Microsoft.AspNetCore.HttpOverrides.IPNetwork;

namespace Estudenem.Api.Http;

/// <summary>
/// Cabeçalhos X-Forwarded-* repassados pelo proxy reverso: o nginx do frontend e, na avaliação
/// remota, o cloudflared antes dele. Sem isto a API veria todo acesso como HTTP vindo do IP do
/// container do nginx, e não como HTTPS vindo do navegador.
/// </summary>
/// <remarks>
/// Na nuvem (Azure Container Apps, Cloud Run etc.) o proxy da plataforma não fica nas redes privadas
/// do Docker. Lá a API só é alcançável por ele, então <c>ForwardedHeaders__TrustAllProxies=true</c>
/// aceita os cabeçalhos de qualquer origem, e <c>ForwardedHeaders__ForwardLimit</c> diz quantos
/// proxies há entre o navegador e a API (1 só com a plataforma; 2 com a Cloudflare na frente).
/// </remarks>
public static class ForwardedHeadersSetup
{
    public const string Section = "ForwardedHeaders";

    /// <summary>Redes privadas (RFC 1918), onde ficam os containers do Docker Compose.</summary>
    private static readonly IPNetwork[] PrivateNetworks =
    [
        new(IPAddress.Parse("10.0.0.0"), 8),
        new(IPAddress.Parse("172.16.0.0"), 12),
        new(IPAddress.Parse("192.168.0.0"), 16),
    ];

    public static void Configure(ForwardedHeadersOptions options, IConfiguration? configuration = null)
    {
        options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;

        bool trustAll = configuration?.GetValue($"{Section}:TrustAllProxies", false) ?? false;
        if (trustAll)
        {
            // Listas vazias: o middleware aceita os cabeçalhos de qualquer proxy.
            options.KnownNetworks.Clear();
            options.KnownProxies.Clear();
        }
        else
        {
            // Por padrão só o loopback é confiável; o nginx e o cloudflared chegam pela rede do Compose.
            foreach (var network in PrivateNetworks)
                options.KnownNetworks.Add(network);
        }

        // Na avaliação a cadeia é navegador → Cloudflare → cloudflared → nginx → API: são dois
        // saltos confiáveis (nginx e cloudflared) até o IP do cliente informado pela Cloudflare.
        // Os valores mais à esquerda além do limite, que o navegador poderia forjar, são ignorados.
        options.ForwardLimit = configuration?.GetValue($"{Section}:ForwardLimit", 2) ?? 2;
    }
}
