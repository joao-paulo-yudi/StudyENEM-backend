using Estudenem.Domain.Analytics;

namespace Estudenem.Domain.StudyPlans;

/// <summary>Prioridade de um conteúdo no plano, derivada do domínio estimado (ou do índice de dificuldade).</summary>
public enum StudyPriority
{
    High,
    Medium,
    Low,
}

public static class StudyPriorityExtensions
{
    /// <summary>Faixas do índice de dificuldade: alta a partir de 0,6, média a partir de 0,4.</summary>
    public static StudyPriority FromDifficulty(double difficultyIndex) =>
        difficultyIndex >= 0.6 ? StudyPriority.High
        : difficultyIndex >= 0.4 ? StudyPriority.Medium
        : StudyPriority.Low;

    /// <summary>Faixas do domínio estimado: alta abaixo de 40%, média abaixo de 70%.</summary>
    public static StudyPriority FromMastery(double mastery) =>
        mastery < 0.4 ? StudyPriority.High
        : mastery < 0.7 ? StudyPriority.Medium
        : StudyPriority.Low;

    /// <summary>
    /// Faixa de um conteúdo pelo domínio estimado. Com poucas respostas (<see cref="MasteryEstimate.InsufficientEvidence"/>)
    /// a prioridade fica no máximo média: um erro em uma questão não basta para pôr o conteúdo entre os mais urgentes,
    /// ao lado de outro em que o estudante errou doze de doze.
    /// </summary>
    public static StudyPriority FromMastery(MasteryEstimate estimate)
    {
        var priority = FromMastery(estimate.Mastery);
        return estimate.InsufficientEvidence && priority == StudyPriority.High ? StudyPriority.Medium : priority;
    }

    /// <summary>Rótulo exibido e usado no contrato da API.</summary>
    public static string ToLabel(this StudyPriority priority) => priority switch
    {
        StudyPriority.High => "alta",
        StudyPriority.Medium => "média",
        _ => "baixa",
    };
}
