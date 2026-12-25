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
    /// Respostas de simulados finalizados projetadas só nos campos que a análise usa (área, componente,
    /// objeto, matriz Q, parâmetros da TRI e data do simulado), da mais recente para a mais antiga.
    /// Questões anuladas pelo INEP não entram nos indicadores.
    /// Sem a projeção, cada abertura do painel, do diagnóstico e do plano relia do Neon o enunciado
    /// inteiro de todas as questões já respondidas pelo estudante — o histórico todo, toda vez.
    /// </summary>
    public static IQueryable<AttemptAnswer> ForAnalytics(this IQueryable<AttemptAnswer> answers, int userId) =>
        answers
            .Where(a => a.Attempt.UserId == userId && a.Attempt.FinishedAt != null && a.Question.CorrectOption != null)
            .OrderByDescending(a => a.Attempt.FinishedAt)
            .Select(a => new AttemptAnswer
            {
                Id = a.Id,
                AttemptId = a.AttemptId,
                QuestionId = a.QuestionId,
                Order = a.Order,
                SelectedOption = a.SelectedOption,
                IsCorrect = a.IsCorrect,
                TimeSpentSeconds = a.TimeSpentSeconds,
                Attempt = new Attempt
                {
                    Id = a.Attempt.Id,
                    StartedAt = a.Attempt.StartedAt,
                    FinishedAt = a.Attempt.FinishedAt,
                },
                Question = new Question
                {
                    Id = a.Question.Id,
                    AreaId = a.Question.AreaId,
                    SubjectId = a.Question.SubjectId,
                    TopicId = a.Question.TopicId,
                    Year = a.Question.Year,
                    CorrectOption = a.Question.CorrectOption,
                    TriA = a.Question.TriA,
                    TriB = a.Question.TriB,
                    TriC = a.Question.TriC,
                    Area = new Area
                    {
                        Id = a.Question.Area.Id,
                        Code = a.Question.Area.Code,
                        Name = a.Question.Area.Name,
                        Order = a.Question.Area.Order,
                    },
                    Subject = new Subject { Id = a.Question.Subject.Id, Name = a.Question.Subject.Name },
                    Topic = new Topic
                    {
                        Id = a.Question.Topic.Id,
                        Name = a.Question.Topic.Name,
                        Code = a.Question.Topic.Code,
                        ThematicUnit = a.Question.Topic.ThematicUnit,
                    },
                    FoundationalSkills = a.Question.FoundationalSkills
                        .Select(s => new FoundationalSkill { Id = s.Id, Code = s.Code })
                        .ToList(),
                },
            });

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
