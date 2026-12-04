namespace Estudenem.Domain.Analytics;

/// <summary>
/// Desempenho acumulado num conteúdo. <see cref="DifficultyIndex"/> é a proporção de erros no histórico
/// (0 a 1), sem ponderar o tamanho da amostra (limitação discutida no TCC).
/// </summary>
public sealed record TopicPerformance(
    int TopicId,
    string Topic,
    int SubjectId,
    string Subject,
    string AreaCode,
    int Total,
    int Correct,
    double Percentage,
    double DifficultyIndex,
    double? AverageTimeSeconds);
