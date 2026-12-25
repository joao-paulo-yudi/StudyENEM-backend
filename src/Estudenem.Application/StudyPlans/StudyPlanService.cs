using Estudenem.Application.Analytics;
using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Common.Caching;
using Estudenem.Application.Diagnosis;
using Estudenem.Application.Materials;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.StudyPlans;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Application.StudyPlans;

/// <summary>
/// Plano de estudos (RF06). Estima o domínio de cada conteúdo pelo rastreamento do conhecimento
/// (<see cref="KnowledgeTracing"/>), ordena os conteúdos pela necessidade de estudo, dimensiona o esforço sugerido,
/// anexa a aula da plataforma e as fontes externas, acrescenta as habilidades fundamentais diagnosticadas como
/// dificuldade (<see cref="FoundationalSkillDiagnosis"/>) e distribui tudo num cronograma semanal.
/// As regras ficam em <see cref="StudyPlanner"/> e <see cref="StudyResourceRecommender"/>.
/// </summary>
public sealed class StudyPlanService(IApplicationDbContext db, IMemoryCache cache, IMaterialCatalog materials, TimeProvider clock)
{
    public async Task<StudyPlanDto> GetPlanAsync(int userId, CancellationToken ct = default)
    {
        var answers = await db.AttemptAnswers.AsNoTracking().ForAnalytics(userId).ToListAsync(ct);
        var catalog = await cache.StudyResourcesAsync(db, ct);
        var skills = await cache.FoundationalSkillsAsync(db, ct);

        var plan = BuildItems(answers, clock.GetUtcNow().UtcDateTime);
        var weakSkills = DiagnosisService.Priorities(DiagnosisService.Diagnose(answers, skills, materials));

        var items = plan
            .Select(item => StudyPlanItemDto.From(item,
                StudyResourceRecommender.Recommend(item.TopicId, item.SubjectId, item.Topic, catalog)
                    .Select(StudyResourceDto.From)
                    .ToList(),
                MaterialLinkDto.From(materials.Summary(item.Code))))
            .ToList();

        var focus = weakSkills.Select(s => new SkillFocus(s.Id, s.Code, s.Name)).ToList();

        return new StudyPlanDto(
            items.Count,
            plan.Count(i => i.Priority == StudyPriority.High),
            plan.Count(i => i.Priority == StudyPriority.Medium),
            plan.Count(i => i.Priority == StudyPriority.Low),
            items.Sum(i => i.EstimatedMinutes),
            items,
            StudyPlanner.BuildSchedule(plan, focus).Select(StudyPlanDayDto.From).ToList(),
            weakSkills);
    }

    /// <summary>Itens do plano a partir das respostas carregadas por <see cref="LearnerEvidence.ForAnalytics"/>.</summary>
    internal static List<StudyPlanItem> BuildItems(IReadOnlyCollection<Domain.Entities.AttemptAnswer> answers, DateTime asOf) =>
        StudyPlanner.BuildItems(
            PerformanceCalculator.ByTopic(answers),
            LearnerEvidence.TopicMastery(answers, asOf),
            LearnerEvidence.TopicCodes(answers));
}
