using System.Text.Json;
using System.Text.RegularExpressions;
using Estudenem.Infrastructure.Persistence;
using Estudenem.Domain.Entities;
using Estudenem.Domain.Analytics;

namespace Estudenem.Tests;

/// <summary>
/// Validação da TRI contra cada edição do ENEM no banco: padrões de resposta reais de participantes (microdados
/// do INEP, caderno AZUL) precisam reproduzir a nota oficial divulgada. Os parâmetros dos itens e as escalas vêm do
/// script de carga da edição (enem_&lt;ano&gt;.sql, executado pela migration CargaEnem&lt;ano&gt;). Os arquivos
/// Dados/tri_validacao_&lt;ano&gt;.json têm só os padrões de resposta e as notas oficiais, exportados por
/// tools/enem-import/importar_enem.py.
/// </summary>
public class TriScorerTests
{
    private static readonly Dictionary<string, int> FirstQuestion = new() { ["LC"] = 1, ["CH"] = 46, ["CN"] = 91, ["MT"] = 136 };

    /// <summary>Edições com script de carga embutido no assembly da infraestrutura.</summary>
    private static readonly int[] Years = typeof(SqlScript).Assembly.GetManifestResourceNames()
        .Select(name => Regex.Match(name, @"\.enem_(\d{4})\.sql$"))
        .Where(m => m.Success)
        .Select(m => int.Parse(m.Groups[1].Value))
        .Order()
        .ToArray();

    private static readonly Dictionary<int, Edition> Editions = Years.ToDictionary(y => y, Edition.Load);

    public static IEnumerable<object?[]> OfficialScores() =>
        Editions.Values.SelectMany(e => e.Cases.Select(c => new object?[] { e.Year, c.Area, c.Lingua, c.Respostas, c.NotaOficial }));

    [Fact]
    public void HaVariasEdicoesComValidacao()
    {
        Assert.Contains(2022, Years);
        Assert.True(Years.Length > 1, "Esperadas as cargas de várias edições do ENEM.");
    }

    [Fact]
    public void CadaEdicaoTemAsEscalasEAsQuestoesDaProva()
    {
        foreach (var edition in Editions.Values)
        {
            // As questões 6 a 180 são comuns a todos os participantes; 1 a 5 dependem da língua estrangeira.
            var numbers = edition.Items.Select(q => q.Numero).ToHashSet();
            Assert.All(Enumerable.Range(1, 180), n => Assert.Contains(n, numbers));
            Assert.Equal(edition.Items.Count, edition.Items.Select(q => (q.Numero, q.Lingua)).Distinct().Count());

            // Uma área só tem escala se os parâmetros do INEP reproduzem as notas oficiais (controle de qualidade do
            // importador); sem escala, nenhum item da área tem parâmetros. Toda área com escala tem participantes
            // reais para conferir a nota.
            Assert.NotEmpty(edition.Scales);
            Assert.Equal(edition.Scales.Keys.Order(), edition.Cases.Select(c => c.Area).Distinct().Order());
            Assert.All(edition.Items.Where(q => !edition.Scales.ContainsKey(q.Area)), q => Assert.Null(q.A));
        }
        Assert.Equal(["CH", "CN", "LC", "MT"], Editions[2022].Scales.Keys.Order());
        Assert.Equal(185, Editions[2022].Items.Count);
    }

    [Theory]
    [MemberData(nameof(OfficialScores))]
    public void ReproduzANotaOficialDoInep(int ano, string area, string? lingua, string respostas, double notaOficial)
    {
        var edition = Editions[ano];
        var items = new List<TriScorer.ItemResponse>();

        for (int i = 0; i < respostas.Length; i++)
        {
            int number = FirstQuestion[area] + i;
            string? language = area == "LC" && number <= 5 ? lingua : null;
            var item = edition.Items.Single(q => q.Area == area && q.Numero == number && q.Lingua == language);
            if (item.A is null) continue; // item desconsiderado pelo INEP

            items.Add(new TriScorer.ItemResponse(item.A.Value, item.B!.Value, item.C!.Value,
                respostas[i].ToString() == item.Gabarito));
        }

        var estimate = TriScorer.EstimateTheta(items);
        Assert.NotNull(estimate);

        double nota = TriScorer.ToEnemScale(estimate.Value.Theta, edition.Scales[area]);
        // As notas oficiais são publicadas com uma casa decimal.
        Assert.InRange(nota, notaOficial - 0.2, notaOficial + 0.2);
    }

    [Fact]
    public void SemItensNaoHaEstimativa() =>
        Assert.Null(TriScorer.EstimateTheta([]));

    [Fact]
    public void AcertarItemDificilValeMaisQueAcertarItemFacil()
    {
        // Mesmo número de acertos, padrões diferentes: a TRI considera a coerência das respostas.
        var facil = (A: 2.0, B: -1.0, C: 0.15);
        var dificil = (A: 2.0, B: 2.0, C: 0.15);

        var acertouFacil = TriScorer.EstimateTheta([
            new(facil.A, facil.B, facil.C, true), new(dificil.A, dificil.B, dificil.C, false)])!.Value;
        var acertouDificil = TriScorer.EstimateTheta([
            new(facil.A, facil.B, facil.C, false), new(dificil.A, dificil.B, dificil.C, true)])!.Value;

        Assert.True(acertouFacil.Theta > acertouDificil.Theta,
            "Errar a questão fácil e acertar a difícil é um padrão incoerente e deve resultar em proficiência menor.");
    }

    [Fact]
    public void MaisAcertosAumentamAProficiencia()
    {
        // Acerta sempre os itens mais fáceis primeiro (padrão coerente).
        var itens = Editions[2022].Items.Where(q => q.Area == "MT" && q.A is not null).Take(20).OrderBy(q => q.B).ToList();
        double previous = double.NegativeInfinity;
        for (int acertos = 0; acertos <= itens.Count; acertos += 5)
        {
            var theta = TriScorer.EstimateTheta(itens.Select((q, i) =>
                new TriScorer.ItemResponse(q.A!.Value, q.B!.Value, q.C!.Value, i < acertos)))!.Value.Theta;
            Assert.True(theta > previous);
            previous = theta;
        }
    }

    private sealed record Edition(int Year, List<ItemData> Items, Dictionary<string, TriScale> Scales, List<ValidationCase> Cases)
    {
        public static Edition Load(int year)
        {
            string script = SqlScript.Load($"enem_{year}.sql");
            var items = SqlValuesReader.ReadRows(script, "questao")
                .Select(r => new ItemData((string)r["area"]!, (int)(double)r["numero"]!, (string?)r["lingua"], (string?)r["gabarito"],
                    (double?)r["tri_a"], (double?)r["tri_b"], (double?)r["tri_c"]))
                .ToList();
            var scales = SqlValuesReader.ReadRows(script, "escala_tri")
                .ToDictionary(r => (string)r["area"]!, r => new TriScale { Intercept = (double)r["intercepto"]!, Slope = (double)r["inclinacao"]! });
            var data = JsonSerializer.Deserialize<ValidationData>(
                File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "Dados", $"tri_validacao_{year}.json")),
                new JsonSerializerOptions { PropertyNameCaseInsensitive = true })!;
            return new Edition(year, items, scales, data.Casos);
        }
    }

    private sealed record ItemData(string Area, int Numero, string? Lingua, string? Gabarito, double? A, double? B, double? C);
    private sealed record ValidationData(List<ValidationCase> Casos);
    private sealed record ValidationCase(string Area, string? Lingua, string Respostas, double NotaOficial);
}
