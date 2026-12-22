namespace Estudenem.Domain.Analytics;

/// <summary>Uma resposta usada pelo rastreamento do conhecimento, na ordem em que aconteceu.</summary>
/// <param name="At">Quando a resposta foi dada (fim do simulado).</param>
/// <param name="TriA">Parâmetros oficiais do item no modelo de 3 parâmetros; nulos se o INEP não os publicou.</param>
public readonly record struct TracingObservation(DateTime At, bool Correct, double? TriA, double? TriB, double? TriC);

/// <summary>Domínio estimado de um conteúdo.</summary>
/// <param name="Mastery">Probabilidade de o estudante dominar o conteúdo hoje (0 a 1).</param>
/// <param name="Observations">Respostas usadas na estimativa.</param>
/// <param name="LastPracticed">Data da resposta mais recente.</param>
public sealed record MasteryEstimate(double Mastery, int Observations, DateTime? LastPracticed)
{
    /// <summary>Com menos de três respostas a estimativa ainda depende muito da suposição inicial.</summary>
    public bool InsufficientEvidence => Observations < KnowledgeTracing.MinimumObservations;
}

/// <summary>
/// Rastreamento bayesiano do conhecimento (Bayesian Knowledge Tracing; Corbett e Anderson, 1995) na variante
/// KT-IDEM (Pardos e Heffernan, 2011), em que a chance de acerto casual e a de erro por descuido dependem do item.
///
/// O estudante domina ou não domina o conteúdo; a cada resposta, a probabilidade de domínio P(L) é atualizada
/// pelo teorema de Bayes:
///
///   acerto: P(L | acerto) = P(L)·(1 − s) / [P(L)·(1 − s) + (1 − P(L))·g]
///   erro:   P(L | erro)   = P(L)·s       / [P(L)·s       + (1 − P(L))·(1 − g)]
///
/// e, como a resposta comentada também ensina, uma parcela de quem não dominava passa a dominar:
///
///   P(L) ← P(L | resposta) + (1 − P(L | resposta))·T
///
/// Os parâmetros por item vêm da TRI do próprio ENEM, sem treinamento com dados de outros alunos:
/// g (acerto casual) é a probabilidade de acerto de quem está um desvio-padrão abaixo da média (θ = −1, cerca de
/// 400 pontos) e s (descuido) é a de erro de quem está um desvio-padrão acima (θ = +1, cerca de 600 pontos), pelo
/// modelo de 3 parâmetros com os parâmetros oficiais do INEP. Assim, acertar uma questão fácil prova pouco, errar
/// uma questão muito difícil pesa pouco, e o contrário pesa muito.
///
/// Esquecimento: entre duas respostas, e até hoje, o domínio acima da suposição inicial cai em direção a ela com
/// meia-vida de <see cref="ForgettingHalfLifeDays"/> dias. Um conteúdo dominado há meses e nunca revisto volta a
/// subir no plano; um conteúdo com domínio baixo continua baixo.
/// </summary>
public static class KnowledgeTracing
{
    /// <summary>P(L₀): chance de domínio antes de qualquer resposta.</summary>
    public const double InitialMastery = 0.3;
    /// <summary>T: chance de aprender o conteúdo a cada questão respondida e corrigida.</summary>
    public const double LearningRate = 0.1;
    /// <summary>Meia-vida do esquecimento, em dias.</summary>
    public const double ForgettingHalfLifeDays = 90;
    /// <summary>Proficiência (métrica do INEP) que representa quem domina e quem não domina o conteúdo.</summary>
    public const double MasterTheta = 1.0, NonMasterTheta = -1.0;
    /// <summary>Itens sem parâmetros da TRI: acerto casual de uma em cinco alternativas e descuido moderado.</summary>
    public const double DefaultGuess = 0.2, DefaultSlip = 0.3;
    public const int MinimumObservations = 3;

    /// <summary>
    /// Teto do acerto casual e do descuido. Acima de ~0,5 o modelo fica degenerado (Baker; Corbett; Aleven, 2008): nas
    /// questões dificílimas do ENEM, quem domina o conteúdo também erraria quase sempre, o erro deixaria de ser
    /// evidência e a transição de aprendizagem faria o domínio <i>subir</i> a cada erro (16 erros em 16 questões
    /// chegavam a 36%). Corbett e Anderson (1995) limitam o acerto casual a 0,3; aqui o mesmo teto vale para os dois.
    /// </summary>
    public const double MaxGuess = 0.3, MaxSlip = 0.3;

    /// <summary>Acerto casual (g) e descuido (s) do item.</summary>
    public static (double Guess, double Slip) ItemParameters(double? a, double? b, double? c)
    {
        if (a is not double ai || b is not double bi || c is not double ci) return (DefaultGuess, DefaultSlip);
        double guess = TriScorer.Probability(ai, bi, ci, NonMasterTheta);
        double slip = 1 - TriScorer.Probability(ai, bi, ci, MasterTheta);
        return (Math.Clamp(guess, 0.01, MaxGuess), Math.Clamp(slip, 0.02, MaxSlip));
    }

    /// <summary>Atualização de Bayes de uma resposta, seguida da transição de aprendizagem.</summary>
    public static double Update(double mastery, bool correct, double guess, double slip)
    {
        double posterior = correct
            ? mastery * (1 - slip) / (mastery * (1 - slip) + (1 - mastery) * guess)
            : mastery * slip / (mastery * slip + (1 - mastery) * (1 - guess));
        return posterior + (1 - posterior) * LearningRate;
    }

    /// <summary>
    /// Esquecimento depois de <paramref name="days"/> dias sem praticar: o domínio acima da suposição inicial cai em
    /// direção a ela. Abaixo dela nada muda: ficar sem praticar não pode fazer o domínio de um conteúdo em que o
    /// estudante errou tudo subir sozinho.
    /// </summary>
    public static double Forget(double mastery, double days) =>
        days <= 0 || mastery <= InitialMastery
            ? mastery
            : InitialMastery + (mastery - InitialMastery) * Math.Pow(0.5, days / ForgettingHalfLifeDays);

    /// <summary>Domínio na data <paramref name="asOf"/>, percorrendo as respostas em ordem cronológica.</summary>
    public static MasteryEstimate Trace(IEnumerable<TracingObservation> observations, DateTime asOf)
    {
        double mastery = InitialMastery;
        DateTime? last = null;
        int count = 0;

        foreach (var o in observations.OrderBy(o => o.At))
        {
            if (last is DateTime previous) mastery = Forget(mastery, (o.At - previous).TotalDays);
            var (guess, slip) = ItemParameters(o.TriA, o.TriB, o.TriC);
            mastery = Update(mastery, o.Correct, guess, slip);
            last = o.At;
            count++;
        }

        if (last is DateTime lastAt) mastery = Forget(mastery, (asOf - lastAt).TotalDays);
        return new MasteryEstimate(Math.Round(mastery, 3), count, last);
    }
}
