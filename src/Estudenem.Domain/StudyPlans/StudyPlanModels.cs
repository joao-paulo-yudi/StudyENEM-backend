namespace Estudenem.Domain.StudyPlans;

/// <summary>Um conteúdo do plano de estudos, com o esforço sugerido.</summary>
/// <param name="Mastery">Taxa de acerto do conteúdo, arredondada (0 a 100).</param>
/// <param name="EstimatedMastery">Domínio estimado pelo rastreamento do conhecimento (0 a 100); nulo sem o modelo.</param>
/// <param name="InsufficientEvidence">Menos de três respostas no conteúdo: a estimativa ainda é frágil.</param>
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
    int RecommendedQuestions,
    int? EstimatedMastery = null,
    bool InsufficientEvidence = false,
    string? Code = null,
    DateTime? LastPracticed = null);

/// <summary>Habilidade fundamental que o cronograma manda praticar (diagnosticada como dificuldade ou atenção).</summary>
public sealed record SkillFocus(int FoundationalSkillId, string Code, string Name);

/// <summary>Para onde leva o botão de uma tarefa do cronograma.</summary>
public enum StudyTaskAction
{
    Train,
    Exam,
    Review,
    /// <summary>Praticar uma habilidade fundamental (material da habilidade e questões que a exigem).</summary>
    Practice,
}

public static class StudyTaskActionExtensions
{
    public static string ToLabel(this StudyTaskAction action) => action switch
    {
        StudyTaskAction.Train => "treinar",
        StudyTaskAction.Exam => "simulado",
        StudyTaskAction.Practice => "praticar",
        _ => "revisar",
    };
}

/// <summary>
/// Tarefa do cronograma. <see cref="TopicId"/> é nulo no simulado e na revisão de domingo e nas tarefas de habilidade
/// fundamental, que trazem <see cref="FoundationalSkillId"/>. <see cref="MaterialCode"/> é o código do conteúdo ou da
/// habilidade, que identifica o material de estudo da plataforma.
/// </summary>
public sealed record StudyTask(
    int? TopicId,
    string Topic,
    string Subject,
    string? AreaCode,
    string Activity,
    int Minutes,
    StudyTaskAction Action,
    int? FoundationalSkillId = null,
    string? MaterialCode = null);

/// <summary>Um dia do cronograma semanal.</summary>
public sealed record StudyDay(string Day, int TotalMinutes, IReadOnlyList<StudyTask> Tasks);
