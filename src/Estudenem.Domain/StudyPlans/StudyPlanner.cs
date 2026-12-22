using System.Globalization;
using Estudenem.Domain.Analytics;

namespace Estudenem.Domain.StudyPlans;

/// <summary>
/// Regras do plano de estudos (RF06): transforma o desempenho por conteúdo em itens priorizados, com
/// tempo e quantidade de questões sugeridos, e distribui os mais críticos num cronograma semanal.
/// </summary>
public static class StudyPlanner
{
    private static readonly CultureInfo PtBr = new("pt-BR");

    /// <summary>Dias de estudo do cronograma; o domingo fica reservado ao simulado e à revisão.</summary>
    private static readonly string[] StudyDays = ["Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado"];

    /// <summary>Carga diária que o cronograma tenta respeitar; um dia só recebe mais um
    /// conteúdo enquanto estiver abaixo dela.</summary>
    public const int DailyMinutesTarget = 120;

    /// <summary>
    /// Itens do plano em ordem de necessidade de estudo.
    /// <para>
    /// Com o domínio estimado (<see cref="KnowledgeTracing"/>), a necessidade é 1 − domínio: o modelo já pondera o
    /// tamanho da amostra, a dificuldade de cada questão e o tempo desde a última prática. Sem ele, a necessidade é o
    /// índice de dificuldade (proporção de erros), na ordem recebida de <see cref="PerformanceCalculator.ByTopic"/>.
    /// O índice de dificuldade continua em cada item, como indicador descritivo.
    /// </para>
    /// </summary>
    public static List<StudyPlanItem> BuildItems(
        IEnumerable<TopicPerformance> byTopic,
        IReadOnlyDictionary<int, MasteryEstimate>? mastery = null,
        IReadOnlyDictionary<int, string?>? codes = null)
    {
        var ranked = byTopic
            .Select(t => (Topic: t, Mastery: mastery?.GetValueOrDefault(t.TopicId)))
            .Select(x => (x.Topic, x.Mastery,
                Need: x.Mastery is null ? x.Topic.DifficultyIndex : 1 - x.Mastery.Mastery,
                Priority: x.Mastery is null ? StudyPriorityExtensions.FromDifficulty(x.Topic.DifficultyIndex) : StudyPriorityExtensions.FromMastery(x.Mastery)))
            // Primeiro a faixa de prioridade (alta, média, baixa), depois a necessidade de estudo dentro dela.
            .OrderBy(x => x.Priority)
            .ThenByDescending(x => x.Need)
            .ThenByDescending(x => x.Topic.Total)
            .ThenBy(x => x.Topic.Topic, PerformanceCalculator.NameOrder)
            .ThenBy(x => x.Topic.TopicId)
            .ToList();

        return ranked.Select((x, index) =>
        {
            var t = x.Topic;
            int wrong = t.Total - t.Correct;
            string evidence = $"{wrong} {(wrong == 1 ? "erro" : "erros")} em {t.Total} {(t.Total == 1 ? "questão" : "questões")}";
            string reason = x.Mastery is null
                ? $"{evidence} · índice de dificuldade {t.DifficultyIndex.ToString("0.00", PtBr)}"
                : $"{evidence} · domínio estimado {Math.Round(100 * x.Mastery.Mastery)}%" +
                  (x.Mastery.InsufficientEvidence ? " (poucas respostas)" : "");
            return new StudyPlanItem(
                t.TopicId, t.Topic, t.SubjectId, t.Subject, t.AreaCode,
                x.Priority,
                t.DifficultyIndex, (int)Math.Round(t.Percentage), t.Total, reason,
                index + 1,
                EstimatedMinutes(x.Need),
                RecommendedQuestions(x.Need),
                x.Mastery is null ? null : (int)Math.Round(100 * x.Mastery.Mastery),
                x.Mastery?.InsufficientEvidence ?? false,
                codes?.GetValueOrDefault(t.TopicId),
                x.Mastery?.LastPracticed);
        }).ToList();
    }

    /// <summary>Tempo sugerido: 30 min de base, crescendo até 75 min conforme a necessidade de estudo (0 a 1).</summary>
    public static int EstimatedMinutes(double need) =>
        (int)Math.Round((30 + need * 45) / 5) * 5;

    /// <summary>Treino sugerido, na mesma escala da necessidade de estudo.</summary>
    public static int RecommendedQuestions(double need) =>
        need >= 0.6 ? 15 : need >= 0.4 ? 10 : 5;

    /// <summary>Tempo de cada sessão de prática de uma habilidade fundamental.</summary>
    public const int SkillPracticeMinutes = 30;

    /// <summary>Quantas habilidades fundamentais o cronograma inclui por semana.</summary>
    public const int MaxSkillsPerWeek = 2;

    /// <summary>
    /// Cronograma da semana. Os conteúdos entram por ordem de prioridade e cada um vai para
    /// o dia mais vago que ainda não tem a sua área, de modo que a semana não concentre a
    /// mesma matéria num dia só nem ultrapasse muito a carga diária. A distribuição para
    /// quando todos os dias atingem <see cref="DailyMinutesTarget"/>; o domingo fecha a
    /// semana com um simulado e a revisão dos erros.
    /// </summary>
    public static List<StudyDay> BuildSchedule(IReadOnlyList<StudyPlanItem> items, IReadOnlyList<SkillFocus>? skills = null)
    {
        var week = StudyDays.Select(_ => new List<StudyTask>()).ToList();

        // As habilidades fundamentais entram antes dos conteúdos, em dias separados (segunda e quinta): elas atravessam
        // vários conteúdos, e melhorar a leitura de um gráfico ajuda em todas as questões que têm gráfico.
        if (items.Count > 0)
        {
            foreach (var (skill, index) in (skills ?? []).Take(MaxSkillsPerWeek).Select((s, i) => (s, i)))
            {
                week[index * 3].Add(new StudyTask(
                    null, skill.Name, "Habilidade fundamental", null,
                    "Estude o material da habilidade na plataforma e resolva 10 questões que a exigem.",
                    SkillPracticeMinutes, StudyTaskAction.Practice, skill.FoundationalSkillId, skill.Code));
            }
        }

        foreach (var item in items)
        {
            if (ChooseDay(week, item.AreaCode) is not int day) break;
            week[day].Add(new StudyTask(
                item.TopicId, item.Topic, item.Subject, item.AreaCode,
                Activity(item), item.EstimatedMinutes, StudyTaskAction.Train, MaterialCode: item.Code));
        }

        var days = week
            .Select((tasks, index) => new StudyDay(StudyDays[index], tasks.Sum(t => t.Minutes), tasks))
            .Where(d => d.Tasks.Count > 0)
            .ToList();

        if (days.Count > 0)
        {
            List<StudyTask> sunday =
            [
                new(null, "Simulado da semana", "Todas as áreas", null,
                    "Faça um simulado para medir o efeito da semana de estudos.", 90, StudyTaskAction.Exam),
                new(null, "Revisão dos erros", "Todas as áreas", null,
                    "Releia as questões erradas do simulado e refaça as que ainda gerarem dúvida.", 30, StudyTaskAction.Review),
            ];
            days.Add(new StudyDay("Domingo", sunday.Sum(t => t.Minutes), sunday));
        }

        return days;
    }

    /// <summary>
    /// Dia que recebe o próximo conteúdo: entre os que ainda não fecharam a carga diária,
    /// prefere um sem a área do conteúdo e, entre esses, o mais vago. Devolve <c>null</c>
    /// quando a semana já está cheia.
    /// </summary>
    private static int? ChooseDay(List<List<StudyTask>> week, string areaCode)
    {
        var open = Enumerable.Range(0, week.Count)
            .Where(day => week[day].Sum(t => t.Minutes) < DailyMinutesTarget)
            .ToList();

        if (open.Count == 0) return null;

        return open
            .OrderBy(day => week[day].Any(t => t.AreaCode == areaCode) ? 1 : 0)
            .ThenBy(day => week[day].Sum(t => t.Minutes))
            .ThenBy(day => day)
            .First();
    }

    private static string Activity(StudyPlanItem item) => item.Priority switch
    {
        StudyPriority.High => $"Leia o material da plataforma, faça um resumo e resolva {item.RecommendedQuestions} questões.",
        StudyPriority.Medium => $"Revise a teoria e resolva {item.RecommendedQuestions} questões do conteúdo.",
        _ => $"Treino rápido: {item.RecommendedQuestions} questões para não perder o ritmo.",
    };
}
