using Estudenem.Domain.StudyPlans;

namespace Estudenem.Application.StudyPlans;

/// <summary>
/// Plano de estudos (RF06): os conteúdos ordenados pelo índice de dificuldade do histórico,
/// com o esforço sugerido, as fontes de estudo recomendadas e um cronograma semanal.
/// </summary>
public sealed record StudyPlanDto(
    int TotalTopics,
    int HighPriority,
    int MediumPriority,
    int LowPriority,
    // Soma do tempo sugerido para os conteúdos do plano.
    int EstimatedMinutes,
    // Conteúdos com menor aproveitamento, em ordem de prioridade.
    List<StudyPlanItemDto> Items,
    List<StudyPlanDayDto> Schedule
);

/// <summary>Um conteúdo do plano, com o esforço sugerido e as fontes de estudo.</summary>
public sealed record StudyPlanItemDto(
    int TopicId,
    string Topic,
    string Subject,
    string AreaCode,
    string Priority,
    double DifficultyIndex,
    int Mastery,
    int Attempts,
    string Reason,
    // Posição do conteúdo na ordem sugerida de estudo (1 = comece por aqui).
    int Step,
    // Tempo de estudo sugerido, proporcional ao índice de dificuldade.
    int EstimatedMinutes,
    // Quantidade de questões sugerida para o treino do conteúdo.
    int RecommendedQuestions,
    // Vídeos, exercícios e materiais recomendados; vazia no resumo do dashboard.
    List<StudyResourceDto> Resources
)
{
    public static StudyPlanItemDto From(StudyPlanItem item, List<StudyResourceDto>? resources = null) =>
        new(item.TopicId, item.Topic, item.Subject, item.AreaCode, item.Priority.ToLabel(),
            item.DifficultyIndex, item.Mastery, item.Attempts, item.Reason, item.Step,
            item.EstimatedMinutes, item.RecommendedQuestions, resources ?? []);
}

/// <summary>Fonte de estudo recomendada, já com a busca do conteúdo aplicada à URL.</summary>
public sealed record StudyResourceDto(
    string Kind,
    string Title,
    string Provider,
    string Url,
    string? Description
)
{
    public static StudyResourceDto From(RecommendedResource r) => new(r.Kind, r.Title, r.Provider, r.Url, r.Description);
}

/// <summary>Um dia do cronograma semanal sugerido.</summary>
public sealed record StudyPlanDayDto(
    string Day,
    int TotalMinutes,
    List<StudyPlanTaskDto> Tasks
)
{
    public static StudyPlanDayDto From(StudyDay day) => new(day.Day, day.TotalMinutes, day.Tasks
        .Select(t => new StudyPlanTaskDto(t.TopicId, t.Topic, t.Subject, t.AreaCode, t.Activity, t.Minutes, t.Action.ToLabel()))
        .ToList());
}

/// <summary>Tarefa do cronograma: o que estudar, por quanto tempo e de que forma.</summary>
public sealed record StudyPlanTaskDto(
    // Nulo nas tarefas que não são de um conteúdo (o simulado e a revisão de domingo).
    int? TopicId,
    string Topic,
    string Subject,
    string? AreaCode,
    string Activity,
    int Minutes,
    // Para onde o botão da tarefa leva: "treinar", "simulado" ou "revisar".
    string Action
);
