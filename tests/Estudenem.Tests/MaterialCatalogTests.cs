using System.Text.RegularExpressions;
using Estudenem.Application.Common.Exceptions;
using Estudenem.Application.Materials;
using Estudenem.Infrastructure.Materials;
using Estudenem.Infrastructure.Persistence;

namespace Estudenem.Tests;

/// <summary>
/// Materiais de estudo da plataforma: todo arquivo embutido precisa ter cabeçalho válido, e todo objeto de
/// conhecimento da BNCC e toda habilidade fundamental (exceto os eixos cognitivos) precisa ter a sua aula.
/// A lista de códigos vem do mesmo script que a migration TaxonomiaBncc executa no banco.
/// </summary>
public class MaterialCatalogTests
{
    private static readonly EmbeddedMaterialCatalog Catalog = new();
    private static readonly string Taxonomy = SqlScript.Load("bncc_taxonomia.sql");

    [Fact]
    public void All_TodoArquivoTemCabecalhoETexto()
    {
        Assert.NotEmpty(Catalog.All);
        foreach (var info in Catalog.All)
        {
            Assert.Contains(info.Kind, new[] { MaterialKinds.Topic, MaterialKinds.Skill });
            Assert.False(string.IsNullOrWhiteSpace(info.Title), info.Code);
            Assert.False(string.IsNullOrWhiteSpace(info.Summary), info.Code);
            Assert.InRange(info.Minutes, 5, 120);

            var material = Catalog.Find(info.Code)!;
            Assert.Contains("## Pratique", material.Markdown);
            Assert.DoesNotContain("\n---\n", material.Markdown[..Math.Min(200, material.Markdown.Length)]);
        }
    }

    [Fact]
    public void All_CadaObjetoDaBnccTemSuaAula()
    {
        var topics = SqlValuesReader.ReadRows(Taxonomy, "conteudo");
        Assert.Equal(79, topics.Count);

        foreach (var topic in topics)
        {
            string code = (string)topic["codigo"]!;
            var material = Catalog.Summary(code);
            Assert.True(material is not null, $"Falta a aula do objeto {code}.");
            Assert.Equal(MaterialKinds.Topic, material!.Kind);
            Assert.Equal((string)topic["area"]!, material.AreaCode);
            Assert.Equal((string)topic["componente"]!, material.Subject);
        }
    }

    [Fact]
    public void All_CadaHabilidadeFundamentalTemSuaAula()
    {
        int start = Taxonomy.IndexOf("INSERT INTO componente", StringComparison.Ordinal);
        int end = Taxonomy.IndexOf("ON CONFLICT", start, StringComparison.Ordinal);
        var skills = Regex.Matches(Taxonomy[start..end], @"\('([A-Z-]+)', '[^']*', '(\w+)'")
            .Where(m => m.Groups[2].Value != "eixo")
            .Select(m => m.Groups[1].Value)
            .ToList();
        Assert.Equal(12, skills.Count);

        foreach (string code in skills)
        {
            var material = Catalog.Summary(code);
            Assert.True(material is not null, $"Falta a aula da habilidade {code}.");
            Assert.Equal(MaterialKinds.Skill, material!.Kind);
        }

        Assert.Equal(79 + 12, Catalog.All.Count);
    }

    [Fact]
    public void Find_IgnoraMaiusculasEEspacos()
    {
        Assert.NotNull(Catalog.Find(" mat-pro "));
        Assert.Null(Catalog.Find("NAO-EXISTE"));
        Assert.Null(Catalog.Summary(null));
    }

    [Fact]
    public void Parse_CabecalhoCompleto_LeCamposEOrdem()
    {
        const string text = "\uFEFF---\r\ncodigo: x-1\r\ntitulo: Título: com dois-pontos\r\ntipo: conteudo\r\n" +
                            "area: MT\r\nordem: 7\r\nresumo: Uma frase.\r\n---\r\n\r\n## Texto\r\n";

        var (order, material) = EmbeddedMaterialCatalog.Parse(text, "teste.md");

        Assert.Equal(7, order);
        Assert.Equal("X-1", material.Info.Code);
        Assert.Equal("Título: com dois-pontos", material.Info.Title);
        Assert.Equal("MT", material.Info.AreaCode);
        Assert.Null(material.Info.Subject);
        Assert.Equal(30, material.Info.Minutes);
        Assert.Equal("## Texto", material.Markdown);
    }

    [Theory]
    [InlineData("## Sem cabeçalho")]
    [InlineData("---\ncodigo: A\ntitulo: B\ntipo: conteudo\nresumo: C\n")]
    [InlineData("---\ncodigo: A\ntipo: conteudo\nresumo: C\n---\ntexto")]
    public void Parse_CabecalhoInvalido_FalhaComONomeDoArquivo(string text)
    {
        var error = Assert.Throws<InvalidDataException>(() => EmbeddedMaterialCatalog.Parse(text, "aula.md"));
        Assert.Contains("aula.md", error.Message);
    }

    [Fact]
    public void List_HabilidadesAntesDosConteudosNaOrdemDasAreas()
    {
        var list = new MaterialService(Catalog).List();

        int firstTopic = list.ToList().FindIndex(m => m.Kind == MaterialKinds.Topic);
        Assert.All(list.Take(firstTopic), m => Assert.Equal(MaterialKinds.Skill, m.Kind));
        Assert.All(list.Skip(firstTopic), m => Assert.Equal(MaterialKinds.Topic, m.Kind));

        string[] areas = list.Skip(firstTopic).Select(m => m.AreaCode!).Distinct().ToArray();
        Assert.Equal(new[] { "LC", "CH", "CN", "MT" }, areas);
    }

    [Fact]
    public void Get_CodigoDesconhecido_LancaNotFound()
    {
        Assert.Throws<NotFoundException>(() => new MaterialService(Catalog).Get("NAO-EXISTE"));
    }
}
