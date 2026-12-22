using System.IO.Compression;
using System.Security;
using System.Text;
using System.Text.RegularExpressions;
using Estudenem.Application.Materials;
using Estudenem.Application.Questions;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.Extensions.Options;

namespace Estudenem.Api.Http;

/// <summary>
/// Arquivos públicos servidos pela própria API: as imagens das questões (wwwroot/midia), o ads.txt e,
/// na imagem de produção (Dockerfile da raiz), o build do Angular em wwwroot. Assim um único container
/// atende o site e a API na mesma origem, sem nginx e sem CORS, e pode ser replicado à vontade.
/// No Docker Compose do desenvolvimento o nginx continua servindo o Angular, e wwwroot só tem a mídia.
/// </summary>
internal static partial class SiteHosting
{
    /// <summary>Arquivos do build com hash no nome (outputHashing: all), que nunca mudam de conteúdo.</summary>
    [GeneratedRegex(@"-[A-Z0-9]{8}\.[a-z0-9]+$")]
    private static partial Regex HashedAsset();

    private static readonly StaticFileOptions StaticFiles = new() { OnPrepareResponse = SetCacheHeaders };

    /// <summary>Compressão das respostas de texto, como o gzip que o nginx fazia.</summary>
    public static IServiceCollection AddSiteCompression(this IServiceCollection services)
    {
        services.AddResponseCompression(o =>
        {
            // O TLS termina no proxy da plataforma; para a API todo acesso chega por ele.
            o.EnableForHttps = true;
            o.Providers.Add<BrotliCompressionProvider>();
            o.Providers.Add<GzipCompressionProvider>();
            o.MimeTypes = ["text/html", "text/css", "text/plain", "text/javascript", "application/javascript",
                "application/json", "application/problem+json", "image/svg+xml"];
        });
        services.Configure<BrotliCompressionProviderOptions>(o => o.Level = CompressionLevel.Fastest);
        services.Configure<GzipCompressionProviderOptions>(o => o.Level = CompressionLevel.Fastest);
        return services;
    }

    public static void UseSiteFiles(this WebApplication app) => app.UseStaticFiles(StaticFiles);

    /// <summary>
    /// ads.txt do AdSense e, se o build do Angular estiver em wwwroot, as rotas da SPA (com o conteúdo das
    /// páginas públicas já no HTML), o robots.txt e o sitemap.xml.
    /// </summary>
    public static void MapSite(this WebApplication app)
    {
        app.MapGet("/ads.txt", (IOptions<AdsOptions> ads) => ads.Value.Enabled
                ? Results.Text(ads.Value.AdsTxt, "text/plain; charset=utf-8")
                : Results.NotFound())
            .ExcludeFromDescription();

        var renderer = app.Services.GetRequiredService<SitePageRenderer>();
        if (!renderer.Available) return;

        app.MapGet("/robots.txt", (HttpRequest request) => Results.Text(
                $"User-agent: *\nAllow: /\n\nSitemap: {renderer.BaseUrl(request)}/sitemap.xml\n", "text/plain; charset=utf-8"))
            .ExcludeFromDescription();

        app.MapGet("/sitemap.xml", async (HttpContext context, QuestionService questions, IMaterialCatalog materials, CancellationToken ct) =>
            {
                context.Response.Headers.CacheControl = "public, max-age=3600";
                return Results.Text(await SitemapAsync(renderer.BaseUrl(context.Request), questions, materials, ct),
                    "application/xml; charset=utf-8");
            })
            .ExcludeFromDescription();

        // Caminho de API inexistente responde 404 em JSON, e não com a página do Angular.
        app.MapFallback("/api/{**path}", () => Results.Problem(
                statusCode: StatusCodes.Status404NotFound, title: "Não encontrado",
                detail: "Este endereço não existe na API."))
            .ExcludeFromDescription();

        // Rotas do Angular (/home, /enem/2022, ...) recebem o index.html montado para a página;
        // arquivo inexistente (com extensão) dá 404.
        app.MapFallback("{*path:nonfile}", async (HttpContext context, QuestionService questions, IMaterialCatalog materials, ILogger<SitePageRenderer> logger, CancellationToken ct) =>
        {
            SitePage page;
            try
            {
                page = await SitePages.DescribeAsync(context.Request.Path, questions, materials, ct);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // Sem o banco, a página sai sem o conteúdo pré-renderizado; o Angular mostra o erro dele.
                logger.LogWarning("Conteúdo da página {Path} indisponível: {Message}", context.Request.Path, ex.Message);
                page = new SitePage(SitePages.Product, SitePages.DefaultDescription, string.Empty);
            }
            context.Response.Headers.CacheControl = "no-cache"; // um deploy novo chega sem limpar o cache
            return Results.Content(renderer.Render(page, context.Request), "text/html; charset=utf-8", Encoding.UTF8, page.Status);
        });
    }

    /// <summary>Páginas públicas para os buscadores: início, provas, cada questão, materiais e os documentos legais.</summary>
    private static async Task<string> SitemapAsync(string baseUrl, QuestionService questions, IMaterialCatalog materials, CancellationToken ct)
    {
        var paths = new List<string> { "/" };
        foreach (int year in await questions.GetYearsAsync(ct))
        {
            paths.Add($"/enem/{year}");
            paths.AddRange((await questions.GetPublicIndexAsync(year, ct)).Select(q => $"/enem/{year}/questao/{q.Slug}"));
        }
        paths.Add("/materiais");
        paths.AddRange(materials.All.Select(m => $"/materiais/{m.Code}"));
        paths.Add("/como-funciona");
        paths.AddRange(["/legal/privacidade", "/legal/termos", "/legal/cookies", "/legal/sobre"]);

        var xml = new StringBuilder("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n");
        xml.Append("<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n");
        foreach (string path in paths)
            xml.Append("  <url><loc>").Append(SecurityElement.Escape(baseUrl + path)).Append("</loc></url>\n");
        return xml.Append("</urlset>\n").ToString();
    }

    private static void SetCacheHeaders(StaticFileResponseContext context)
    {
        var headers = context.Context.Response.Headers;
        string name = context.File.Name;
        if (name == "index.html")
            headers.CacheControl = "no-cache"; // revalidado sempre: um deploy novo chega sem limpar o cache
        else if (HashedAsset().IsMatch(name))
            headers.CacheControl = "public, max-age=31536000, immutable";
        else if (context.Context.Request.Path.StartsWithSegments("/midia"))
            headers.CacheControl = "public, max-age=604800";
    }
}
