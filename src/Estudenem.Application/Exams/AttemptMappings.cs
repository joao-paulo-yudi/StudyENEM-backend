using Estudenem.Domain.Analytics;
using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.Exams;

/// <summary>Conversões de simulados para os DTOs da API, compartilhadas com o dashboard.</summary>
internal static class AttemptMappings
{
    /// <summary>Resumo de um simulado finalizado; exige <c>Results.Area</c>, <c>Area</c> e <c>Topic</c> carregados.</summary>
    public static AttemptSummaryDto ToSummary(this Attempt attempt)
    {
        var results = attempt.Results.OrderBy(r => r.Area.Order).ToList();
        int total = results.Sum(r => r.TotalQuestions);
        int correct = results.Sum(r => r.TotalCorrect);

        return new AttemptSummaryDto(
            attempt.Id, attempt.FinishedAt!.Value, attempt.Mode, attempt.Area?.Code, attempt.Topic?.Name ?? attempt.FoundationalSkill?.Name,
            total, correct, PerformanceCalculator.Percentage(correct, total),
            PerformanceCalculator.TriAverage(results.Select(r => r.TriScore)),
            attempt.TimeTakenSeconds,
            results.Select(r => new AreaResultDto(
                r.Area.Code, r.Area.Name, r.TotalQuestions, r.TotalCorrect, r.Percentage,
                r.TriScore is double score ? new TriScoreDto(score, r.TriStandardError ?? 0, r.TriItems) : null,
                r.AverageTimeSeconds
            )).ToList());
    }

    /// <summary>Simulados finalizados do usuário, com o que <see cref="ToSummary"/> precisa.</summary>
    public static IQueryable<Attempt> FinishedWithResults(this IQueryable<Attempt> attempts, int userId) =>
        attempts
            .Include(a => a.Area)
            .Include(a => a.Topic)
            .Include(a => a.FoundationalSkill)
            .Include(a => a.Results).ThenInclude(r => r.Area)
            .Where(a => a.UserId == userId && a.FinishedAt != null);
}
