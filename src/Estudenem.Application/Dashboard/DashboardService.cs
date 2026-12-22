using Estudenem.Application.Analytics;
using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Common.Exceptions;
using Estudenem.Application.Exams;
using Estudenem.Application.StudyPlans;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.StudyPlans;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.Dashboard;

/// <summary>Indicadores do dashboard (RF05) e resumo do plano de estudos (RF06).</summary>
public sealed class DashboardService(IApplicationDbContext db, TimeProvider clock)
{
    public async Task<PerformanceSummaryDto> GetSummaryAsync(int userId, CancellationToken ct = default)
    {
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == userId, ct)
                   ?? throw new NotFoundException("Usuário não encontrado.");

        var attempts = await db.Attempts.AsNoTracking()
            .FinishedWithResults(userId)
            .Include(a => a.Answers).ThenInclude(an => an.Question).ThenInclude(q => q.Area)
            .Include(a => a.Answers).ThenInclude(an => an.Question).ThenInclude(q => q.Subject)
            .Include(a => a.Answers).ThenInclude(an => an.Question).ThenInclude(q => q.Topic)
            .AsSplitQuery()
            .OrderByDescending(a => a.FinishedAt)
            .ToListAsync(ct);

        var scales = PerformanceCalculator.ScaleLookup(await db.TriScales.AsNoTracking().ToListAsync(ct));
        // Questões anuladas pelo INEP (presentes apenas na prova completa) não contam nos indicadores.
        // O rastreamento do conhecimento precisa da data de cada resposta (fim do simulado).
        foreach (var attempt in attempts)
            foreach (var answer in attempt.Answers) answer.Attempt ??= attempt;
        var answers = attempts.SelectMany(a => a.Answers).Where(a => a.Question.CorrectOption != null).ToList();

        // Para a proficiência TRI acumulada, cada questão entra uma única vez (resposta mais recente),
        // preservando a independência local entre itens pressuposta pelo modelo.
        var latestAnswers = answers.GroupBy(a => a.QuestionId).Select(g => g.First()).ToList();

        var byArea = answers
            .GroupBy(a => a.Question.AreaId)
            .Select(g =>
            {
                var area = g.First().Question.Area;
                int total = g.Count(), correct = g.Count(a => a.IsCorrect);
                return (area.Order, Dto: new AreaPerformanceDto(
                    area.Code, area.Name, total, correct,
                    PerformanceCalculator.Percentage(correct, total),
                    TriScoreDto.From(PerformanceCalculator.EstimateAreaScore(latestAnswers.Where(a => a.Question.AreaId == g.Key), scales)),
                    PerformanceCalculator.AverageTime(g)));
            })
            .OrderBy(x => x.Order)
            .Select(x => x.Dto)
            .ToList();

        var bySubject = answers
            .GroupBy(a => a.Question.SubjectId)
            .Select(g =>
            {
                var q = g.First().Question;
                int total = g.Count(), correct = g.Count(a => a.IsCorrect);
                return new SubjectPerformanceDto(q.Subject.Name, q.Area.Code, total, correct, PerformanceCalculator.Percentage(correct, total));
            })
            .OrderBy(s => s.Percentage)
            .ThenBy(s => s.Subject, PerformanceCalculator.NameOrder)
            .ToList();

        var byTopic = PerformanceCalculator.ByTopic(answers);
        // O resumo traz o plano sem as fontes de estudo; a versão completa está em GET /api/studyplan.
        var studyPlan = StudyPlanner.BuildItems(byTopic,
                LearnerEvidence.TopicMastery(answers, clock.GetUtcNow().UtcDateTime), LearnerEvidence.TopicCodes(answers))
            .Select(i => StudyPlanItemDto.From(i)).ToList();

        var history = attempts.Select(a => a.ToSummary()).ToList();

        return new PerformanceSummaryDto(
            user.Name,
            attempts.Count,
            answers.Count,
            answers.Count(a => a.IsCorrect),
            attempts.Sum(a => a.TimeTakenSeconds ?? 0),
            PerformanceCalculator.AverageTime(answers),
            PerformanceCalculator.TriAverage(byArea.Select(a => a.Tri?.Score)),
            byArea, bySubject, byTopic.Select(TopicPerformanceDto.From).ToList(), history, Compare(history), studyPlan);
    }

    /// <summary>Variação do último simulado em relação ao anterior; nula com menos de dois simulados.</summary>
    private static ComparisonDto? Compare(IReadOnlyList<AttemptSummaryDto> history)
    {
        if (history.Count < 2) return null;
        var (last, previous) = (history[0], history[1]);
        return new ComparisonDto(
            Math.Round(last.Percentage, 1),
            Math.Round(previous.Percentage, 1),
            Math.Round(last.Percentage - previous.Percentage, 1),
            last.TriAverage is double a && previous.TriAverage is double b ? Math.Round(a - b, 1) : null);
    }
}
