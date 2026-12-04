namespace Estudenem.Domain.StudyPlans;

/// <summary>Prioridade de um conteúdo no plano, derivada do índice de dificuldade.</summary>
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

    /// <summary>Rótulo exibido e usado no contrato da API.</summary>
    public static string ToLabel(this StudyPriority priority) => priority switch
    {
        StudyPriority.High => "alta",
        StudyPriority.Medium => "média",
        _ => "baixa",
    };
}
