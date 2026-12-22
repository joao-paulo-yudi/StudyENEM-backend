using Estudenem.Application.Questions;
using Estudenem.Domain.Analytics;

namespace Estudenem.Application.Exams;

/// <summary>
/// Configuração do simulado. Mode: "geral" (questões de todas as áreas, na ordem do ENEM)
/// ou "foco" (uma área via AreaCode, um conteúdo via TopicId ou TopicCode, ou uma habilidade fundamental via
/// FoundationalSkillCode, por exemplo "GRAFICO"). Year restringe as questões a uma edição do ENEM; sem ele,
/// são sorteadas entre todas.
/// </summary>
public sealed record StartAttemptDto(
    string? Mode, int Count, string? AreaCode, int? TopicId, string? ForeignLanguage, bool Timed, int? Year = null,
    string? FoundationalSkillCode = null, string? TopicCode = null);

/// <summary>Questão apresentada no simulado (sem gabarito).</summary>
public sealed record ExamQuestionDto(
    int Id,
    int Year,
    int Number,
    string AreaCode,
    string AreaName,
    string Subject,
    string Topic,
    string? ForeignLanguage,
    string Statement,
    List<AlternativeDto> Alternatives
);

public sealed record StartAttemptResponseDto(int AttemptId, int? TimeLimitSeconds, List<ExamQuestionDto> Questions);

/// <summary>SelectedOption nulo = questão em branco (conta como erro, como no ENEM).</summary>
public sealed record SubmitAnswerDto(int QuestionId, char? SelectedOption, int? TimeSpentSeconds);

public sealed record SubmitAttemptDto(int? TimeTakenSeconds, List<SubmitAnswerDto>? Answers);

/// <summary>Nota estimada pela TRI na escala do ENEM, erro-padrão e itens usados.</summary>
public sealed record TriScoreDto(double Score, double StandardError, int Items)
{
    public static TriScoreDto? From(TriScore? score) =>
        score is null ? null : new TriScoreDto(score.Score, score.StandardError, score.Items);
}

public sealed record AreaResultDto(
    string AreaCode,
    string AreaName,
    int Total,
    int Correct,
    double Percentage,
    TriScoreDto? Tri,
    double? AverageTimeSeconds
);

public sealed record TopicResultDto(int TopicId, string Topic, string Subject, string AreaCode, int Total, int Correct, double Percentage);

public sealed record AnswerResultDto(
    int QuestionId,
    int Order,
    int Year,
    int Number,
    string AreaCode,
    string Subject,
    string Topic,
    char? SelectedOption,
    char? CorrectOption,
    bool IsCorrect,
    int? TimeSpentSeconds
);

public sealed record AttemptResultDto(
    int AttemptId,
    string Mode,
    string? AreaCode,
    string? Topic,
    DateTime StartedAt,
    DateTime FinishedAt,
    int? TimeTakenSeconds,
    int TotalQuestions,
    int CorrectAnswers,
    double Percentage,
    double? TriAverage,
    List<AreaResultDto> ByArea,
    List<TopicResultDto> ByTopic,
    List<AnswerResultDto> Answers
);

public sealed record AttemptSummaryDto(
    int AttemptId,
    DateTime Date,
    string Mode,
    string? AreaCode,
    string? Topic,
    int Total,
    int Correct,
    double Percentage,
    double? TriAverage,
    int? TimeTakenSeconds,
    List<AreaResultDto> ByArea
);
