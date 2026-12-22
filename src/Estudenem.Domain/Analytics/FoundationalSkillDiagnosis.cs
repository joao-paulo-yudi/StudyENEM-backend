namespace Estudenem.Domain.Analytics;

/// <summary>Uma resposta, com o que o diagnóstico precisa saber da questão.</summary>
/// <param name="SkillCodes">Habilidades fundamentais da questão (linha da matriz Q).</param>
public sealed record SkillEvidence(
    int QuestionId,
    int AreaId,
    DateTime AnsweredAt,
    bool Correct,
    double? TriA,
    double? TriB,
    double? TriC,
    IReadOnlyCollection<string> SkillCodes);

/// <summary>Situação de uma habilidade fundamental no diagnóstico.</summary>
public enum SkillStatus
{
    /// <summary>Menos de <see cref="FoundationalSkillDiagnosis.MinimumEvidence"/> questões respondidas.</summary>
    Insufficient,
    /// <summary>Acertos bem abaixo do esperado para o nível do estudante.</summary>
    Difficulty,
    /// <summary>Acertos abaixo do esperado, ainda sem evidência forte.</summary>
    Attention,
    Adequate,
    /// <summary>Acertos bem acima do esperado.</summary>
    Strength,
}

public static class SkillStatusExtensions
{
    public static string ToLabel(this SkillStatus status) => status switch
    {
        SkillStatus.Difficulty => "dificuldade",
        SkillStatus.Attention => "atenção",
        SkillStatus.Adequate => "adequada",
        SkillStatus.Strength => "ponto forte",
        _ => "poucos dados",
    };
}

/// <summary>Resultado de uma habilidade fundamental.</summary>
/// <param name="Expected">Acertos esperados (soma das probabilidades de acerto).</param>
/// <param name="Gap">Diferença entre a taxa de acerto observada e a esperada, em pontos percentuais.</param>
/// <param name="Z">Resíduo padronizado (observado − esperado) / desvio-padrão; nulo sem variância.</param>
public sealed record SkillResult(
    string Code,
    int Answered,
    int Correct,
    double Expected,
    double ObservedRate,
    double ExpectedRate,
    double Gap,
    double? Z,
    SkillStatus Status);

/// <summary>
/// Diagnóstico das habilidades fundamentais (leitura de gráficos, cálculo, interpretação de texto…) pelo
/// <b>resíduo da TRI</b>: compara os acertos do estudante nas questões que exigem a habilidade com os acertos que o
/// próprio nível dele na área prevê para aquelas questões.
///
///   1. A proficiência θ de cada área é estimada pela TRI (EAP) com todas as respostas do estudante na área.
///   2. Para cada questão, a chance de acerto esperada é P(θ) no modelo de 3 parâmetros com os parâmetros oficiais
///      do item. Sem parâmetros, usa-se a taxa de acerto do estudante na área, suavizada: (acertos + 1) / (n + 2).
///   3. Para cada habilidade k da matriz Q: O = acertos, E = Σ P, V = Σ P·(1 − P) e o resíduo padronizado
///      z = (O − E) / √V, com correção de continuidade de 0,5.
///
/// Errar muitas questões difíceis não aparece como dificuldade, porque elas já têm baixa chance esperada; e quem
/// é fraco na área inteira não recebe a mesma dificuldade em tudo. O que sobra é a dificuldade <i>específica</i>:
/// por exemplo, um estudante que vai bem em Matemática, mas erra as questões com gráfico mais do que o esperado.
///
/// É a mesma ideia da análise de subescores e do método do espaço de regras (Tatsuoka, 1983), que comparam o
/// padrão de respostas com o previsto pela TRI a partir de uma matriz Q.
/// </summary>
public static class FoundationalSkillDiagnosis
{
    public const int MinimumEvidence = 5;
    /// <summary>z ≤ −1,28: abaixo do esperado com 90% de confiança (teste unilateral).</summary>
    public const double DifficultyZ = -1.28;
    /// <summary>z ≤ −0,67: abaixo do esperado com 75% de confiança.</summary>
    public const double AttentionZ = -0.67;
    public const double StrengthZ = 1.28;
    /// <summary>Diferença mínima, em pontos percentuais, para a diferença ter importância prática.</summary>
    public const double DifficultyGap = -8, AttentionGap = -4, StrengthGap = 8;

    /// <summary>
    /// Diagnóstico com a resposta mais recente de cada questão (como a proficiência acumulada do painel),
    /// ordenado da maior dificuldade para o maior ponto forte.
    /// </summary>
    public static List<SkillResult> Diagnose(IEnumerable<SkillEvidence> evidence)
    {
        var latest = evidence
            .GroupBy(e => e.QuestionId)
            .Select(g => g.MaxBy(e => e.AnsweredAt)!)
            .ToList();
        var expected = ExpectedProbabilities(latest);

        return latest
            .SelectMany(e => e.SkillCodes.Select(code => (Code: code, Evidence: e)))
            .GroupBy(x => x.Code)
            .Select(g => Summarize(g.Key, g.Select(x => (x.Evidence.Correct, expected[x.Evidence.QuestionId])).ToList()))
            .OrderBy(r => r.Status == SkillStatus.Insufficient ? 1 : 0)
            .ThenBy(r => r.Z ?? 0)
            .ThenBy(r => r.Code, StringComparer.Ordinal)
            .ToList();
    }

    /// <summary>Probabilidade de acerto esperada de cada questão, dado o nível do estudante na área.</summary>
    public static Dictionary<int, double> ExpectedProbabilities(IReadOnlyCollection<SkillEvidence> latest)
    {
        var result = new Dictionary<int, double>();
        foreach (var area in latest.GroupBy(e => e.AreaId))
        {
            var withParameters = area.Where(e => e.TriA.HasValue && e.TriB.HasValue && e.TriC.HasValue).ToList();
            var theta = TriScorer.EstimateTheta(withParameters.Select(e =>
                new TriScorer.ItemResponse(e.TriA!.Value, e.TriB!.Value, e.TriC!.Value, e.Correct)))?.Theta;
            double smoothedRate = (area.Count(e => e.Correct) + 1.0) / (area.Count() + 2.0);

            foreach (var e in area)
            {
                result[e.QuestionId] = theta is double t && e.TriA.HasValue && e.TriB.HasValue && e.TriC.HasValue
                    ? TriScorer.Probability(e.TriA.Value, e.TriB.Value, e.TriC.Value, t)
                    : smoothedRate;
            }
        }
        return result;
    }

    public static SkillResult Summarize(string code, IReadOnlyList<(bool Correct, double Probability)> items)
    {
        int n = items.Count, correct = items.Count(i => i.Correct);
        double expected = items.Sum(i => i.Probability);
        double variance = items.Sum(i => i.Probability * (1 - i.Probability));
        // Correção de continuidade (Yates): os acertos são uma contagem, e sem ela a aproximação normal exagera o
        // resíduo quando o número esperado de acertos é pequeno (por exemplo, errar 10 questões dificílimas).
        double deviation = correct - expected;
        double corrected = Math.Sign(deviation) * Math.Max(Math.Abs(deviation) - 0.5, 0);
        double? z = variance > 1e-9 ? corrected / Math.Sqrt(variance) : null;
        double observedRate = n > 0 ? (double)correct / n : 0, expectedRate = n > 0 ? expected / n : 0;
        double gap = 100 * (observedRate - expectedRate);

        var status = n < MinimumEvidence || z is null ? SkillStatus.Insufficient
            : z <= DifficultyZ && gap <= DifficultyGap ? SkillStatus.Difficulty
            : z <= AttentionZ && gap <= AttentionGap ? SkillStatus.Attention
            : z >= StrengthZ && gap >= StrengthGap ? SkillStatus.Strength
            : SkillStatus.Adequate;

        return new SkillResult(code, n, correct, Math.Round(expected, 1), Math.Round(100 * observedRate, 1),
            Math.Round(100 * expectedRate, 1), Math.Round(gap, 1), z is double zv ? Math.Round(zv, 2) : null, status);
    }

    /// <summary>
    /// Evolução do diagnóstico: o resultado de cada habilidade recalculado com as respostas dadas até cada data
    /// (normalmente, o fim de cada simulado).
    /// </summary>
    public static List<(DateTime At, List<SkillResult> Results)> Timeline(IReadOnlyCollection<SkillEvidence> evidence, IEnumerable<DateTime> checkpoints) =>
        checkpoints
            .Distinct()
            .Order()
            .Select(at => (at, Diagnose(evidence.Where(e => e.AnsweredAt <= at))))
            .ToList();
}
