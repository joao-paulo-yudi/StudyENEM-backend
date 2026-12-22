using Estudenem.Domain.Analytics;

namespace Estudenem.Tests;

public class FoundationalSkillDiagnosisTests
{
    private static readonly DateTime Day = new(2026, 11, 1, 0, 0, 0, DateTimeKind.Utc);

    /// <summary>
    /// Banco sintético de uma área: 60 questões de dificuldade variada, metade com gráfico. O estudante tem
    /// θ = 0,5 e responde exatamente o esperado, exceto nas questões com gráfico, em que só acerta as fáceis.
    /// </summary>
    private static List<SkillEvidence> Student(bool weakWithGraphs)
    {
        var list = new List<SkillEvidence>();
        for (int i = 0; i < 60; i++)
        {
            double b = -2 + 4.0 * (i % 20) / 19;
            bool graph = i % 2 == 0;
            double p = TriScorer.Probability(1.5, b, 0.2, 0.5);
            // Acerta as questões em que a chance passa de 50%; com gráfico, só as de chance acima de 85%.
            bool correct = weakWithGraphs && graph ? p > 0.85 : p > 0.5;
            string[] skills = graph ? ["GRAFICO", "CALCULO"] : ["CALCULO"];
            list.Add(new SkillEvidence(i, 1, Day.AddDays(i / 10), correct, 1.5, b, 0.2, skills));
        }
        return list;
    }

    [Fact]
    public void ApontaDificuldadeEspecificaNaHabilidade()
    {
        var results = FoundationalSkillDiagnosis.Diagnose(Student(weakWithGraphs: true)).ToDictionary(r => r.Code);

        Assert.Equal(SkillStatus.Difficulty, results["GRAFICO"].Status);
        Assert.True(results["GRAFICO"].Gap < 0);
        Assert.Equal("GRAFICO", FoundationalSkillDiagnosis.Diagnose(Student(true))[0].Code);
    }

    [Fact]
    public void EstudanteSemDificuldadeEspecificaFicaAdequado()
    {
        var results = FoundationalSkillDiagnosis.Diagnose(Student(weakWithGraphs: false)).ToDictionary(r => r.Code);

        Assert.NotEqual(SkillStatus.Difficulty, results["GRAFICO"].Status);
        Assert.NotEqual(SkillStatus.Difficulty, results["CALCULO"].Status);
    }

    [Fact]
    public void ErrarQuestoesDificeisNaoEhDificuldade()
    {
        // θ = 0: responde o esperado nas questões medianas e erra as 10 dificílimas com gráfico, que só o acerto
        // casual da TRI (c = 0,15) poderia salvar. Isso é o previsto para o nível dele, não uma dificuldade.
        var medianas = Enumerable.Range(0, 30)
            .Select(i => new SkillEvidence(i, 1, Day, i % 2 == 0, 1.5, 0.0, 0.2, ["CALCULO"]));
        var dificeis = Enumerable.Range(30, 10)
            .Select(i => new SkillEvidence(i, 1, Day, false, 2.0, 3.5, 0.15, ["GRAFICO"]));

        var r = FoundationalSkillDiagnosis.Diagnose(medianas.Concat(dificeis)).Single(x => x.Code == "GRAFICO");
        Assert.NotEqual(SkillStatus.Difficulty, r.Status);
    }

    [Fact]
    public void PoucasQuestoesNaoGeramDiagnostico()
    {
        var few = Student(true).Where(e => e.SkillCodes.Contains("GRAFICO")).Take(FoundationalSkillDiagnosis.MinimumEvidence - 1);
        var r = FoundationalSkillDiagnosis.Diagnose(few).First(x => x.Code == "GRAFICO");

        Assert.Equal(SkillStatus.Insufficient, r.Status);
    }

    [Fact]
    public void UsaARespostaMaisRecenteDeCadaQuestao()
    {
        var first = new SkillEvidence(1, 1, Day, false, null, null, null, ["TABELA"]);
        var retry = first with { AnsweredAt = Day.AddDays(5), Correct = true };

        var r = FoundationalSkillDiagnosis.Diagnose([first, retry]).Single();
        Assert.Equal(1, r.Answered);
        Assert.Equal(1, r.Correct);
    }

    [Fact]
    public void SemParametrosUsaATaxaSuavizadaDaArea()
    {
        var evidence = new[]
        {
            new SkillEvidence(1, 7, Day, true, null, null, null, ["MAPA"]),
            new SkillEvidence(2, 7, Day, false, null, null, null, ["MAPA"]),
        };
        var expected = FoundationalSkillDiagnosis.ExpectedProbabilities(evidence);

        Assert.Equal(0.5, expected[1], 9); // (1 + 1) / (2 + 2)
    }

    [Fact]
    public void LinhaDoTempoRecalculaACadaSimulado()
    {
        var evidence = Student(true);
        var timeline = FoundationalSkillDiagnosis.Timeline(evidence, [Day, Day.AddDays(2), Day.AddDays(5)]);

        Assert.Equal(3, timeline.Count);
        Assert.True(timeline[0].Results.Sum(r => r.Answered) < timeline[^1].Results.Sum(r => r.Answered));
    }
}
