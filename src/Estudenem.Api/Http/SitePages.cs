using System.Text;
using System.Text.Encodings.Web;
using System.Text.RegularExpressions;
using System.Text.Unicode;
using Estudenem.Application.Materials;
using Estudenem.Application.Questions;
using Microsoft.Extensions.Options;

namespace Estudenem.Api.Http;

/// <summary>Título, descrição e conteúdo de uma página, como o servidor a entrega antes do Angular carregar.</summary>
/// <param name="Title">Conteúdo de &lt;title&gt;.</param>
/// <param name="Description">Meta description, o resumo mostrado pelos buscadores.</param>
/// <param name="Body">HTML colocado dentro de &lt;app-root&gt;; o Angular o substitui ao iniciar.</param>
/// <param name="Indexable">Falso nas telas internas (exigem login): os buscadores não devem listá-las.</param>
/// <param name="Status">Código HTTP: 404 para prova ou questão inexistente.</param>
internal sealed record SitePage(string Title, string Description, string Body, bool Indexable = true, int Status = 200);

/// <summary>
/// Conteúdo das páginas públicas renderizado no servidor, em HTML simples. O Angular desenha a tela no
/// navegador, mas robôs que não executam JavaScript (alguns buscadores e o verificador do AdSense) só
/// leem o HTML recebido: sem isto, eles veriam uma página vazia. Quem usa o site vê o mesmo conteúdo,
/// substituído pelo Angular assim que ele inicia.
/// </summary>
internal static class SitePages
{
    public const string Product = "EstudEnem";
    public const string DefaultDescription =
        "Simulados do ENEM com questões oficiais, nota estimada pela TRI e um plano de estudos montado a partir dos seus erros. Gratuito.";

    private static readonly SitePage AppPage = new(Product, DefaultDescription, string.Empty);

    public static async Task<SitePage> DescribeAsync(PathString path, QuestionService questions, IMaterialCatalog materials, CancellationToken ct)
    {
        string[] segments = (path.Value ?? "/").Trim('/').Split('/', StringSplitOptions.RemoveEmptyEntries);
        return segments switch
        {
            [] => Landing(await questions.GetYearsAsync(ct)),
            ["enem"] => (await questions.GetYearsAsync(ct)) is [var latest, ..] ? await YearAsync(latest, questions, ct) : NotFound(),
            ["enem", var y] when int.TryParse(y, out int year) => await YearAsync(year, questions, ct),
            ["enem", var y, "questao", var slug] when int.TryParse(y, out int year) => await QuestionAsync(year, slug, questions, ct),
            ["materiais"] => MaterialIndex(materials),
            ["materiais", var code] => materials.Find(code) is { } material ? Material(material) : NotFound(),
            ["como-funciona"] => HowItWorks(),
            ["login"] or ["legal", ..] => AppPage,
            _ => AppPage with { Indexable = false },
        };
    }

    private static SitePage Landing(List<int> years)
    {
        var body = new StringBuilder();
        body.Append("<main class=\"seo-page\"><h1>EstudEnem: simulados do ENEM com nota TRI e plano de estudos</h1>");
        body.Append("<p>Resolva questões oficiais do ENEM, veja a nota estimada pela Teoria de Resposta ao Item (o mesmo ")
            .Append("modelo usado pelo INEP), descubra em quais conteúdos você mais erra e receba um plano de estudos ")
            .Append("semanal com videoaulas e exercícios para cada um deles. Gratuito.</p><ul>");
        foreach (int year in years)
            body.Append($"<li><a href=\"/enem/{year}\">Questões do ENEM {year} com gabarito</a></li>");
        body.Append("<li><a href=\"/materiais\">Materiais de estudo de todos os conteúdos</a></li>");
        body.Append("<li><a href=\"/como-funciona\">Como funciona: Learning Analytics, TRI e BNCC</a></li>");
        body.Append("<li><a href=\"/login?modo=cadastro\">Criar conta grátis</a></li></ul></main>");
        return new SitePage("EstudEnem — simulados do ENEM com nota TRI e plano de estudos", DefaultDescription, body.ToString());
    }

    private static async Task<SitePage> YearAsync(int year, QuestionService questions, CancellationToken ct)
    {
        var items = await questions.GetPublicIndexAsync(year, ct);
        if (items.Count == 0) return NotFound();

        var body = new StringBuilder();
        body.Append($"<main class=\"seo-page\"><h1>Questões do ENEM {year} com gabarito</h1>");
        body.Append($"<p>As {items.Count} questões da prova do ENEM {year}, com gabarito oficial, habilidade da matriz ")
            .Append("de referência e dificuldade pela TRI, organizadas por área do conhecimento.</p>");
        foreach (var area in items.GroupBy(i => i.AreaName))
        {
            body.Append($"<h2>{E(area.Key)}</h2><ul>");
            foreach (var q in area)
            {
                body.Append($"<li><a href=\"/enem/{year}/questao/{E(q.Slug)}\">Questão {q.Number}{LanguageSuffix(q.ForeignLanguage)}</a>")
                    .Append($" — {E(q.Subject)} · {E(q.Topic)}: {E(q.Excerpt)}</li>");
            }
            body.Append("</ul>");
        }
        body.Append("</main>");
        return new SitePage($"Questões do ENEM {year} com gabarito | {Product}",
            $"Todas as {items.Count} questões do ENEM {year} com gabarito oficial, conteúdo, habilidade e dificuldade TRI.",
            body.ToString());
    }

    private static async Task<SitePage> QuestionAsync(int year, string slug, QuestionService questions, CancellationToken ct)
    {
        var page = await questions.GetPublicQuestionAsync(year, slug, ct);
        if (page is null) return NotFound();
        var q = page.Question;
        string name = $"Questão {q.Number} do ENEM {year}{LanguageSuffix(q.ForeignLanguage)}";

        var body = new StringBuilder();
        body.Append($"<main class=\"seo-page\"><h1>{E(name)}</h1>");
        body.Append($"<p>{E(q.AreaName)} · {E(q.Subject)} · {E(q.Topic)}</p>");
        foreach (string paragraph in PlainText.Paragraphs(q.Statement))
            body.Append($"<p>{E(paragraph)}</p>");
        body.Append("<ol type=\"A\">");
        foreach (var alternative in q.Alternatives)
            body.Append($"<li>{E(string.Join(' ', PlainText.Paragraphs(alternative.Text)))}</li>");
        body.Append("</ol>");
        body.Append($"<p>Habilidade H{q.Skill} da matriz de referência: {E(q.SkillDescription)}</p>");
        if (q.TopicCode is not null)
            body.Append($"<p><a href=\"/materiais/{E(q.TopicCode)}\">Aula sobre {E(q.Topic)}</a></p>");
        body.Append("<nav>");
        if (page.PreviousSlug is not null) body.Append($"<a href=\"/enem/{year}/questao/{E(page.PreviousSlug)}\">Questão anterior</a> ");
        body.Append($"<a href=\"/enem/{year}\">Todas as questões do ENEM {year}</a>");
        if (page.NextSlug is not null) body.Append($" <a href=\"/enem/{year}/questao/{E(page.NextSlug)}\">Próxima questão</a>");
        body.Append("</nav></main>");

        return new SitePage($"{name} — {q.Topic} | {Product}",
            $"{name} ({q.Subject}, {q.Topic}) com gabarito: {PlainText.Excerpt(q.Statement, 110)}",
            body.ToString());
    }

    private static SitePage MaterialIndex(IMaterialCatalog materials)
    {
        var body = new StringBuilder();
        body.Append("<main class=\"seo-page\"><h1>Materiais de estudo para o ENEM</h1>");
        body.Append("<p>Aulas gratuitas para cada objeto de conhecimento da BNCC cobrado no ENEM e para as habilidades ")
            .Append("fundamentais que atravessam a prova: leitura de textos, gráficos, tabelas e mapas, cálculo, ")
            .Append("proporção, unidades, álgebra, geometria, argumentação e método científico.</p>");
        foreach (var group in materials.All.GroupBy(m => m.Kind == MaterialKinds.Skill ? "Habilidades fundamentais" : m.Subject ?? "Outros"))
        {
            body.Append($"<h2>{E(group.Key)}</h2><ul>");
            foreach (var m in group)
                body.Append($"<li><a href=\"/materiais/{E(m.Code)}\">{E(m.Title)}</a> — {E(m.Summary)}</li>");
            body.Append("</ul>");
        }
        body.Append("</main>");
        return new SitePage($"Materiais de estudo para o ENEM | {Product}",
            "Aulas gratuitas de todos os conteúdos do ENEM organizados pela BNCC, com exemplos resolvidos, erros comuns e exercícios.",
            body.ToString());
    }

    private static SitePage Material(MaterialDto material)
    {
        var info = material.Info;
        var body = new StringBuilder();
        body.Append($"<main class=\"seo-page\"><h1>{E(info.Title)}</h1><p>{E(info.Summary)}</p>");
        foreach (string block in Regex.Split(material.Markdown, @"\n\s*\n"))
        {
            string text = string.Join(' ', PlainText.Paragraphs(block));
            if (text.Length == 0) continue;
            body.Append(block.TrimStart().StartsWith("## ", StringComparison.Ordinal) ? $"<h2>{E(text)}</h2>" : $"<p>{E(text)}</p>");
        }
        body.Append("<nav><a href=\"/materiais\">Todos os materiais</a></nav></main>");
        string context = info.Kind == MaterialKinds.Skill ? "habilidade fundamental" : info.Subject ?? "ENEM";
        return new SitePage($"{info.Title} — {context} | {Product}", $"{info.Summary} Aula gratuita para o ENEM.", body.ToString());
    }

    private static SitePage HowItWorks()
    {
        const string body =
            "<main class=\"seo-page\"><h1>Como funciona o EstudEnem</h1>" +
            "<p>O EstudEnem aplica Learning Analytics ao estudo para o ENEM: coleta as respostas dos simulados, estima a nota " +
            "pela Teoria de Resposta ao Item (modelo de três parâmetros, o mesmo do INEP) e transforma os resultados em um plano de estudos.</p>" +
            "<h2>Conteúdos organizados pela BNCC</h2><p>Cada questão é classificada em área, componente curricular e objeto de conhecimento da BNCC.</p>" +
            "<h2>Habilidades fundamentais</h2><p>Uma matriz Q associa cada questão às habilidades que ela exige, como leitura de gráficos, " +
            "interpretação de texto e cálculo. O desempenho em cada habilidade é comparado ao esperado pela TRI para a proficiência do estudante.</p>" +
            "<h2>Domínio ao longo do tempo</h2><p>Um modelo de Bayesian Knowledge Tracing estima o domínio de cada conteúdo a partir da sequência de respostas.</p>" +
            "<h2>Como a plataforma foi criada</h2><p>Projeto de TCC desenvolvido com design centrado no usuário, avaliação heurística e avaliação de aceitação com estudantes.</p>" +
            "<nav><a href=\"/materiais\">Materiais de estudo</a> <a href=\"/login?modo=cadastro\">Criar conta grátis</a></nav></main>";
        return new SitePage($"Como funciona: Learning Analytics, TRI e BNCC | {Product}",
            "Como o EstudEnem usa Learning Analytics, TRI e a BNCC para identificar dificuldades de conteúdo e habilidades fundamentais e montar o plano de estudos.",
            body);
    }

    private static SitePage NotFound() =>
        new($"Página não encontrada | {Product}", DefaultDescription, string.Empty, Indexable: false, Status: StatusCodes.Status404NotFound);

    private static string LanguageSuffix(string? language) => language switch
    {
        "ingles" => " (Inglês)",
        "espanhol" => " (Espanhol)",
        _ => string.Empty,
    };

    /// <summary>Escapa o texto para HTML mantendo os acentos legíveis (sem virar &amp;#227;).</summary>
    public static string E(string text) => Html.Encode(text);

    private static readonly HtmlEncoder Html = HtmlEncoder.Create(UnicodeRanges.All);
}

/// <summary>
/// Monta o index.html do Angular para cada rota: título, descrição, endereço canônico, a meta tag de
/// verificação do AdSense e o conteúdo de <see cref="SitePages"/>.
/// </summary>
internal sealed partial class SitePageRenderer(IWebHostEnvironment environment, IOptions<AdsOptions> ads, IConfiguration configuration)
{
    private readonly Lazy<string?> template = new(() =>
    {
        var file = environment.WebRootFileProvider.GetFileInfo("index.html");
        if (!file.Exists) return null;
        using var reader = new StreamReader(file.CreateReadStream());
        return reader.ReadToEnd();
    });

    /// <summary>Só na imagem de produção o build do Angular está em wwwroot.</summary>
    public bool Available => template.Value is not null;

    /// <summary>Endereço público do site: Site__Url, ou o do próprio pedido (já com o esquema do proxy).</summary>
    public string BaseUrl(HttpRequest request) =>
        configuration["Site:Url"]?.TrimEnd('/') is { Length: > 0 } url ? url : $"{request.Scheme}://{request.Host}";

    public string Render(SitePage page, HttpRequest request)
    {
        static string E(string text) => SitePages.E(text);

        var head = new StringBuilder();
        head.Append($"<title>{E(page.Title)}</title>");
        head.Append($"\n  <meta name=\"description\" content=\"{E(page.Description)}\">");
        head.Append($"\n  <meta property=\"og:title\" content=\"{E(page.Title)}\">");
        head.Append($"\n  <meta property=\"og:description\" content=\"{E(page.Description)}\">");
        head.Append("\n  <meta property=\"og:type\" content=\"website\">");
        if (page.Indexable)
            head.Append($"\n  <link rel=\"canonical\" href=\"{E(BaseUrl(request) + request.Path)}\">");
        else
            head.Append("\n  <meta name=\"robots\" content=\"noindex\">");
        if (ads.Value.Enabled)
            head.Append($"\n  <meta name=\"google-adsense-account\" content=\"{E(ads.Value.AdClient)}\">");

        string html = Title().Replace(template.Value!, head.ToString().Replace("$", "$$"), 1);
        return html.Replace("<app-root></app-root>", $"<app-root>{page.Body}</app-root>");
    }

    [GeneratedRegex("<title>[^<]*</title>")]
    private static partial Regex Title();
}
