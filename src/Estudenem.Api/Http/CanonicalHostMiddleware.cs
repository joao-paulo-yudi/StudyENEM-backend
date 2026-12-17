using Microsoft.AspNetCore.Http.Extensions;

namespace Estudenem.Api.Http;

/// <summary>
/// Redireciona o domínio sem www (<c>estudenem.com.br</c>) para o endereço canônico de <c>Site__Url</c>
/// (<c>https://www.estudenem.com.br</c>), com 301, para que visitantes e buscadores vejam um endereço só.
/// </summary>
/// <remarks>
/// <para>
/// Os dois hostnames continuam ligados ao app: o AdSense cadastra o site pelo domínio raiz e procura o
/// <c>/ads.txt</c> nele, e o <c>/health</c> precisa responder em qualquer endereço. Esses caminhos, e o
/// <c>/.well-known</c> da validação de certificados, nunca são redirecionados.
/// </para>
/// <para>
/// Só o host igual ao canônico sem o <c>www.</c> é redirecionado: o endereço provisório
/// (<c>*.azurecontainerapps.io</c>) e o localhost continuam respondendo. Sem <c>Site__Url</c>, ou com um que não
/// comece por <c>www.</c>, nada muda. Métodos que não são GET nem HEAD recebem 308, que mantém o método e o corpo.
/// </para>
/// </remarks>
public sealed class CanonicalHostMiddleware(RequestDelegate next, IConfiguration configuration)
{
    private const string Www = "www.";

    private static readonly PathString[] NeverRedirected = ["/health", "/ads.txt", "/.well-known"];

    private readonly Uri? canonical = Parse(configuration["Site:Url"]);

    public Task InvokeAsync(HttpContext context)
    {
        var request = context.Request;
        if (canonical is null
            || !string.Equals(request.Host.Host, canonical.Host[Www.Length..], StringComparison.OrdinalIgnoreCase)
            || NeverRedirected.Any(path => request.Path.StartsWithSegments(path, StringComparison.OrdinalIgnoreCase)))
        {
            return next(context);
        }

        string target = UriHelper.BuildAbsolute(canonical.Scheme, new HostString(canonical.Authority),
            request.PathBase, request.Path, request.QueryString);
        bool safe = HttpMethods.IsGet(request.Method) || HttpMethods.IsHead(request.Method);
        context.Response.Redirect(target, permanent: true, preserveMethod: !safe);
        return Task.CompletedTask;
    }

    private static Uri? Parse(string? siteUrl) =>
        Uri.TryCreate(siteUrl?.Trim(), UriKind.Absolute, out var uri)
        && uri.Scheme is "https" or "http"
        && uri.Host.StartsWith(Www, StringComparison.OrdinalIgnoreCase)
        && uri.Host.Length > Www.Length
            ? uri
            : null;
}
