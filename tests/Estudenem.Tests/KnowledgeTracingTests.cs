using Estudenem.Domain.Analytics;

namespace Estudenem.Tests;

public class KnowledgeTracingTests
{
    private static readonly DateTime Today = new(2026, 12, 1, 12, 0, 0, DateTimeKind.Utc);

    private static TracingObservation Answer(int daysAgo, bool correct, double? b = 0.5) =>
        new(Today.AddDays(-daysAgo), correct, b is null ? null : 2.0, b, b is null ? null : 0.2);

    [Fact]
    public void SemRespostasODominioEhASuposicaoInicial()
    {
        var estimate = KnowledgeTracing.Trace([], Today);

        Assert.Equal(KnowledgeTracing.InitialMastery, estimate.Mastery);
        Assert.True(estimate.InsufficientEvidence);
    }

    [Fact]
    public void AcertosSobemEErrosDescemODominio()
    {
        var acertos = KnowledgeTracing.Trace([Answer(3, true), Answer(2, true), Answer(1, true)], Today);
        var erros = KnowledgeTracing.Trace([Answer(3, false), Answer(2, false), Answer(1, false)], Today);

        Assert.True(acertos.Mastery > 0.8);
        Assert.True(erros.Mastery < 0.2);
        Assert.False(acertos.InsufficientEvidence);
    }

    [Fact]
    public void MuitosErrosPesamMaisQueUmErro()
    {
        // O índice de dificuldade empata 1 erro em 1 questão com 10 erros em 10; o domínio estimado não.
        var umErro = KnowledgeTracing.Trace([Answer(1, false)], Today);
        var dezErros = KnowledgeTracing.Trace(Enumerable.Range(1, 10).Select(d => Answer(d, false)), Today);

        Assert.True(dezErros.Mastery < umErro.Mastery);
        Assert.True(umErro.InsufficientEvidence);
    }

    [Fact]
    public void ErrarQuestaoMuitoDificilPesaMenosQueErrarQuestaoFacil()
    {
        var dificil = KnowledgeTracing.Trace([Answer(1, false, b: 3.0)], Today);
        var facil = KnowledgeTracing.Trace([Answer(1, false, b: -1.5)], Today);

        Assert.True(dificil.Mastery > facil.Mastery);
    }

    [Fact]
    public void ErrarSempreNuncaSobeODominio()
    {
        // Mesmo em questões dificílimas, cada erro mantém ou baixa o domínio (sem o teto de s, ele subia).
        double mastery = KnowledgeTracing.InitialMastery;
        var (guess, slip) = KnowledgeTracing.ItemParameters(1.5, 3.0, 0.25);
        for (int i = 0; i < 16; i++)
        {
            double next = KnowledgeTracing.Update(mastery, false, guess, slip);
            Assert.True(next <= mastery + 1e-9);
            mastery = next;
        }
        Assert.True(mastery < 0.2);
        Assert.Equal(KnowledgeTracing.MaxSlip, slip);
    }

    [Fact]
    public void AcertoCasualEDescuidoVemDaTriDoItem()
    {
        var (guess, slip) = KnowledgeTracing.ItemParameters(2.0, 0.0, 0.2);

        Assert.Equal(TriScorerProbability(2.0, 0.0, 0.2, -1), guess, 6);
        Assert.Equal(1 - TriScorerProbability(2.0, 0.0, 0.2, 1), slip, 6);
        Assert.Equal((KnowledgeTracing.DefaultGuess, KnowledgeTracing.DefaultSlip), KnowledgeTracing.ItemParameters(null, null, null));
    }

    [Fact]
    public void DominioDecaiSemPratica()
    {
        var respostas = new[] { Answer(200, true), Answer(199, true), Answer(198, true) };
        var logoDepois = KnowledgeTracing.Trace(respostas, Today.AddDays(-197));
        var hoje = KnowledgeTracing.Trace(respostas, Today);

        Assert.True(hoje.Mastery < logoDepois.Mastery);
        Assert.True(hoje.Mastery > KnowledgeTracing.InitialMastery);
        Assert.Equal(KnowledgeTracing.InitialMastery + 0.5 * (0.9 - KnowledgeTracing.InitialMastery),
            KnowledgeTracing.Forget(0.9, KnowledgeTracing.ForgettingHalfLifeDays), 9);
    }

    [Fact]
    public void ErrosAntigosNaoViramDominioComOTempo()
    {
        // Sem praticar, o domínio de quem errou tudo não pode subir em direção à suposição inicial.
        var erros = new[] { Answer(120, false), Answer(119, false), Answer(118, false) };
        var logoDepois = KnowledgeTracing.Trace(erros, Today.AddDays(-117));
        var hoje = KnowledgeTracing.Trace(erros, Today);

        Assert.Equal(logoDepois.Mastery, hoje.Mastery);
        Assert.Equal(0.15, KnowledgeTracing.Forget(0.15, 365));
    }

    [Fact]
    public void OrdemDasRespostasImporta()
    {
        // Quem errou no começo e passou a acertar domina mais do que quem fez o caminho inverso.
        var melhorou = KnowledgeTracing.Trace([Answer(4, false), Answer(3, false), Answer(2, true), Answer(1, true)], Today);
        var piorou = KnowledgeTracing.Trace([Answer(4, true), Answer(3, true), Answer(2, false), Answer(1, false)], Today);

        Assert.True(melhorou.Mastery > piorou.Mastery);
    }

    private static double TriScorerProbability(double a, double b, double c, double theta) =>
        TriScorer.Probability(a, b, c, theta);
}
