namespace Estudenem.Domain.StudyPlans;

/// <summary>Um conteúdo do plano de estudos, com o esforço sugerido.</summary>
/// <param name="Mastery">Taxa de acerto do conteúdo, arredondada (0 a 100).</param>
/// <param name="Attempts">Questões do conteúdo respondidas no histórico.</param>
/// <param name="Step">Posição na ordem sugerida de estudo (1 = comece por aqui).</param>
public sealed record StudyPlanItem(
    int TopicId,
    string Topic,
    int SubjectId,
    string Subject,
    string AreaCode,
    StudyPriority Priority,
    double DifficultyIndex,
    int Mastery,
    int Attempts,
    string Reason,
    int Step,
    int EstimatedMinutes,
    int RecommendedQuestions);

/// <summary>Para onde leva o botão de uma tarefa do cronograma.</summary>
public enum StudyTaskAction
{
    Train,
    Exam,
    Review,
}

public static class StudyTaskActionExtensions
{
    public static string ToLabel(this StudyTaskAction action) => action switch
    {
        StudyTaskAction.Train => "treinar",
        StudyTaskAction.Exam => "simulado",
        _ => "revisar",
    };
}

/// <summary>Tarefa do cronograma. <see cref="TopicId"/> é nulo no simulado e na revisão de domingo.</summary>
public sealed record StudyTask(
    int? TopicId,
    string Topic,
    string Subject,
    string? AreaCode,
    string Activity,
    int Minutes,
    StudyTaskAction Action);

/// <summary>Um dia do cronograma semanal.</summary>
public sealed record StudyDay(string Day, int TotalMinutes, IReadOnlyList<StudyTask> Tasks);
