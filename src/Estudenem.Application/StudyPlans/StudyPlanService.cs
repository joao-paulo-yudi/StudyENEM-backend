using Estudenem.Application.Common.Abstractions;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.StudyPlans;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.StudyPlans;

/// <summary>
/// Plano de estudos (RF06). Ordena os conteúdos pelo índice de dificuldade do histórico de
/// respostas, dimensiona o esforço sugerido para cada um, anexa as fontes de estudo
/// recomendadas (vídeos, exercícios e materiais) e distribui tudo num cronograma semanal.
/// As regras ficam em <see cref="StudyPlanner"/> e <see cref="StudyResourceRecommender"/>.
/// </summary>
public sealed class StudyPlanService(IApplicationDbContext db)
{
    public async Task<StudyPlanDto> GetPlanAsync(int userId, CancellationToken ct = default)
    {
        var answers = await db.AttemptAnswers.AsNoTracking()
            .Include(a => a.Question).ThenInclude(q => q.Area)
            .Include(a => a.Question).ThenInclude(q => q.Subject)
            .Include(a => a.Question).ThenInclude(q => q.Topic)
            .AsSplitQuery()
            // Questões anuladas pelo INEP não entram nos indicadores.
            .Where(a => a.Attempt.UserId == userId && a.Attempt.FinishedAt != null && a.Question.CorrectOption != null)
            .ToListAsync(ct);

        var catalog = await db.StudyResources.AsNoTracking().ToListAsync(ct);
        var plan = StudyPlanner.BuildItems(PerformanceCalculator.ByTopic(answers));

        var items = plan
            .Select(item => StudyPlanItemDto.From(item, StudyResourceRecommender
                .Recommend(item.TopicId, item.SubjectId, item.Topic, catalog)
                .Select(StudyResourceDto.From)
                .ToList()))
            .ToList();

        return new StudyPlanDto(
            items.Count,
            plan.Count(i => i.Priority == StudyPriority.High),
            plan.Count(i => i.Priority == StudyPriority.Medium),
            plan.Count(i => i.Priority == StudyPriority.Low),
            items.Sum(i => i.EstimatedMinutes),
            items,
            StudyPlanner.BuildSchedule(plan).Select(StudyPlanDayDto.From).ToList());
    }
}
