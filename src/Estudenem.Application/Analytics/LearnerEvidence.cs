using Estudenem.Domain.Analytics;
using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.Analytics;

/// <summary>
/// Consulta e conversão das respostas do estudante para os modelos de análise: o rastreamento do conhecimento
/// por conteúdo (<see cref="KnowledgeTracing"/>) e o diagnóstico das habilidades fundamentais
/// (<see cref="FoundationalSkillDiagnosis"/>). Compartilhado pelo painel, pelo diagnóstico e pelo plano.
/// </summary>
internal static class LearnerEvidence
{
    /// <summary>
    /// Respostas de simulados finalizados, com a questão (área, componente, objeto e matriz Q) e o simulado.
    /// Questões anuladas pelo INEP não entram nos indicadores.
    /// </summary>
    public static IQueryable<AttemptAnswer> ForAnalytics(this IQueryable<AttemptAnswer> answers, int userId) =>
        answers
            .Include(a => a.Attempt)
            .Include(a => a.Question).ThenInclude(q => q.Area)
            .Include(a => a.Question).ThenInclude(q => q.Subject)
            .Include(a => a.Question).ThenInclude(q => q.Topic)
            .Include(a => a.Question).ThenInclude(q => q.FoundationalSkills)
            .AsSplitQuery()
            .Where(a => a.Attempt.UserId == userId && a.Attempt.FinishedAt != null && a.Question.CorrectOption != null);

    public static DateTime AnsweredAt(AttemptAnswer a) => a.Attempt.FinishedAt ?? a.Attempt.StartedAt;

    public static List<SkillEvidence> ToSkillEvidence(IEnumerable<AttemptAnswer> answers) =>
        answers.Select(a => new SkillEvidence(
                a.QuestionId, a.Question.AreaId, AnsweredAt(a), a.IsCorrect,
                a.Question.TriA, a.Question.TriB, a.Question.TriC,
                a.Question.FoundationalSkills.Select(s => s.Code).ToList()))
            .ToList();

    /// <summary>Domínio estimado de cada conteúdo respondido, na data <paramref name="asOf"/>.</summary>
    public static Dictionary<int, MasteryEstimate> TopicMastery(IEnumerable<AttemptAnswer> answers, DateTime asOf) =>
        answers
            .GroupBy(a => a.Question.TopicId)
            .ToDictionary(g => g.Key, g => KnowledgeTracing.Trace(g.Select(a => new TracingObservation(
                AnsweredAt(a), a.IsCorrect, a.Question.TriA, a.Question.TriB, a.Question.TriC)), asOf));

    public static Dictionary<int, string?> TopicCodes(IEnumerable<AttemptAnswer> answers) =>
        answers.GroupBy(a => a.Question.TopicId).ToDictionary(g => g.Key, g => g.First().Question.Topic.Code);
}
