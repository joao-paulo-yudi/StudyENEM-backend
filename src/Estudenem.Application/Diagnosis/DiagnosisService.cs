using System.Globalization;
using Estudenem.Application.Analytics;
using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Common.Caching;
using Estudenem.Application.Materials;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.Common;
using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Application.Diagnosis;

/// <summary>
/// Diagnóstico das habilidades fundamentais (<see cref="FoundationalSkillDiagnosis"/>): para cada habilidade da
/// matriz Q, compara os acertos com os previstos pela TRI para o nível do estudante e explica o resultado em texto.
/// </summary>
public sealed class DiagnosisService(IApplicationDbContext db, IMemoryCache cache, IMaterialCatalog materials)
{
    private static readonly CultureInfo PtBr = new("pt-BR");

    /// <summary>Simulados mais recentes usados na evolução (o diagnóstico é refeito a cada um).</summary>
    public const int TimelineCheckpoints = 15;

    public async Task<DiagnosisDto> GetAsync(int userId, CancellationToken ct = default)
    {
        var answers = await db.AttemptAnswers.AsNoTracking().ForAnalytics(userId).ToListAsync(ct);
        var skills = await cache.FoundationalSkillsAsync(db, ct);

        var evidence = LearnerEvidence.ToSkillEvidence(answers);
        var results = FoundationalSkillDiagnosis.Diagnose(evidence).ToDictionary(r => r.Code);
        var dtos = skills.Select(s => ToDto(s, results.GetValueOrDefault(s.Code) ?? Empty(s.Code), materials)).ToList();

        var groups = FoundationalSkillGroups.DisplayOrder
            .Select(g => new FoundationalSkillGroupDto(g, FoundationalSkillGroups.Label(g), dtos.Where(d => d.Group == g).ToList()))
            .Where(g => g.Skills.Count > 0)
            .ToList();

        var priorities = Priorities(dtos);

        var trackable = skills.Where(s => s.Group != FoundationalSkillGroups.CognitiveAxis).Select(s => s.Code).ToList();
        var checkpoints = answers.Select(LearnerEvidence.AnsweredAt).Distinct().Order().TakeLast(TimelineCheckpoints);
        var timeline = FoundationalSkillDiagnosis.Timeline(evidence, checkpoints)
            .Select(point =>
            {
                var byCode = point.Results.ToDictionary(r => r.Code);
                return new SkillTimelinePointDto(point.At, trackable.ToDictionary(code => code, code =>
                    byCode.TryGetValue(code, out var r) && r.Status != SkillStatus.Insufficient ? (double?)r.Gap : null));
            })
            .ToList();

        var byUnit = answers
            .Where(a => a.Question.Topic.ThematicUnit != null)
            .GroupBy(a => (a.Question.Area.Code, a.Question.Area.Order, Unit: a.Question.Topic.ThematicUnit!))
            .Select(g =>
            {
                int total = g.Count(), correct = g.Count(a => a.IsCorrect);
                return (g.Key.Order, Dto: new BnccUnitPerformanceDto(g.Key.Code, g.Key.Unit, total, correct,
                    PerformanceCalculator.Percentage(correct, total), g.Select(a => a.Question.TopicId).Distinct().Count()));
            })
            .OrderBy(x => x.Order).ThenBy(x => x.Dto.Percentage)
            .Select(x => x.Dto)
            .ToList();

        return new DiagnosisDto(answers.Select(a => a.QuestionId).Distinct().Count(), priorities, groups, timeline, byUnit);
    }

    /// <summary>Habilidades a reforçar: dificuldades e depois atenções, pelo resíduo padronizado (sem os eixos).</summary>
    public static List<FoundationalSkillResultDto> Priorities(IEnumerable<FoundationalSkillResultDto> skills) =>
        skills
            .Where(d => d.Group != FoundationalSkillGroups.CognitiveAxis
                        && (d.Status == SkillStatus.Difficulty.ToLabel() || d.Status == SkillStatus.Attention.ToLabel()))
            .OrderBy(d => d.Status == SkillStatus.Difficulty.ToLabel() ? 0 : 1)
            .ThenBy(d => d.Z)
            .ToList();

    /// <summary>Diagnóstico pronto para o plano de estudos (mesmas regras de <see cref="GetAsync"/>).</summary>
    public static List<FoundationalSkillResultDto> Diagnose(IEnumerable<AttemptAnswer> answers, IEnumerable<FoundationalSkill> skills, IMaterialCatalog materials)
    {
        var results = FoundationalSkillDiagnosis.Diagnose(LearnerEvidence.ToSkillEvidence(answers)).ToDictionary(r => r.Code);
        return skills.OrderBy(s => s.Order)
            .Select(s => ToDto(s, results.GetValueOrDefault(s.Code) ?? Empty(s.Code), materials))
            .ToList();
    }

    private static SkillResult Empty(string code) => FoundationalSkillDiagnosis.Summarize(code, []);

    private static FoundationalSkillResultDto ToDto(FoundationalSkill skill, SkillResult r, IMaterialCatalog materials) =>
        new(skill.Id, skill.Code, skill.Name, skill.Group, skill.Description, r.Answered, r.Correct, r.Expected,
            r.ObservedRate, r.ExpectedRate, r.Gap, r.Z, r.Status.ToLabel(), Explain(skill, r),
            MaterialLinkDto.From(materials.Summary(skill.Code)));

    /// <summary>Explicação em linguagem simples, com os números que sustentam o diagnóstico.</summary>
    public static string Explain(FoundationalSkill skill, SkillResult r)
    {
        string name = char.ToLower(skill.Name[0], PtBr) + skill.Name[1..];
        if (r.Answered == 0) return $"Você ainda não respondeu questões que exigem {name}.";

        string observed = $"Nas {r.Answered} {(r.Answered == 1 ? "questão" : "questões")} que exigem {name}, você acertou " +
                          $"{r.Correct} ({r.ObservedRate.ToString("0", PtBr)}%).";
        if (r.Status == SkillStatus.Insufficient)
            return $"{observed} Ainda são poucas para um diagnóstico: são necessárias ao menos {FoundationalSkillDiagnosis.MinimumEvidence}.";

        string expected = $" Pelo seu nível na área e pela dificuldade dessas questões, o esperado era " +
                          $"{r.Expected.ToString("0.#", PtBr)} ({r.ExpectedRate.ToString("0", PtBr)}%).";
        string verdict = r.Status switch
        {
            SkillStatus.Difficulty => " Você está bem abaixo do esperado: essa habilidade pode estar derrubando questões de vários conteúdos.",
            SkillStatus.Attention => " Você está abaixo do esperado; vale reforçar.",
            SkillStatus.Strength => " Você está bem acima do esperado: é um ponto forte.",
            _ => " Seu desempenho está dentro do esperado.",
        };
        return observed + expected + verdict;
    }
}
