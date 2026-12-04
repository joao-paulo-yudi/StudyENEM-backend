using Estudenem.Application.Exams;
using Estudenem.Application.StudyPlans;
using Estudenem.Domain.Analytics;

namespace Estudenem.Application.Dashboard;

/// <summary>
/// Indicadores de desempenho (métricas da Seção 3.1.2 do relatório):
/// (i) taxa de acerto por área; (ii) taxa de acerto por conteúdo; (iii) evolução temporal
/// (histórico por simulado e por área); (iv) índice de dificuldade por conteúdo;
/// (v) tempo médio por questão; e a nota estimada pela TRI por área.
/// </summary>
public sealed record PerformanceSummaryDto(
    string StudentName,
    int TotalAttempts,
    int TotalQuestions,
    int TotalCorrect,
    int TotalTimeSeconds,
    double? AverageTimePerQuestion,
    double? TriAverage,
    List<AreaPerformanceDto> ByArea,
    List<SubjectPerformanceDto> BySubject,
    List<TopicPerformanceDto> ByTopic,
    List<AttemptSummaryDto> History,
    ComparisonDto? LastComparison,
    List<StudyPlanItemDto> StudyPlan
);

/// <summary>Tri: proficiência acumulada, estimada com a resposta mais recente de cada questão da área.</summary>
public sealed record AreaPerformanceDto(
    string AreaCode,
    string AreaName,
    int Total,
    int Correct,
    double Percentage,
    TriScoreDto? Tri,
    double? AverageTimeSeconds
);

public sealed record SubjectPerformanceDto(string Subject, string AreaCode, int Total, int Correct, double Percentage);

/// <summary>DifficultyIndex = erros / questões respondidas no conteúdo (0 a 1), acumulado no histórico.</summary>
public sealed record TopicPerformanceDto(
    int TopicId,
    string Topic,
    string Subject,
    string AreaCode,
    int Total,
    int Correct,
    double Percentage,
    double DifficultyIndex,
    double? AverageTimeSeconds
)
{
    public static TopicPerformanceDto From(TopicPerformance t) =>
        new(t.TopicId, t.Topic, t.Subject, t.AreaCode, t.Total, t.Correct, t.Percentage, t.DifficultyIndex, t.AverageTimeSeconds);
}

/// <summary>Comparação entre os dois últimos simulados: taxas de acerto, a diferença e a variação da nota TRI.</summary>
public sealed record ComparisonDto(double CurrentPercentage, double PreviousPercentage, double PercentageDelta, double? TriAverageDelta);
