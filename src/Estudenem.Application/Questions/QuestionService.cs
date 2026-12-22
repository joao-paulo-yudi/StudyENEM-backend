using Estudenem.Application.Common.Abstractions;
using Estudenem.Domain.Analytics;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.Questions;

/// <summary>Banco de questões (RF03, RF09): catálogo de áreas/disciplinas/conteúdos e listagem.</summary>
public sealed class QuestionService(IApplicationDbContext db)
{
    public async Task<QuestionCatalogDto> GetCatalogAsync(CancellationToken ct = default)
    {
        var counts = await db.Questions
            .GroupBy(q => q.TopicId)
            .Select(g => new { TopicId = g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.TopicId, x => x.Count, ct);

        var areas = await db.Areas.AsNoTracking()
            .Include(a => a.Subjects).ThenInclude(s => s.Topics)
            .OrderBy(a => a.Order)
            .ToListAsync(ct);

        var years = await db.Questions.Select(q => q.Year).Distinct().OrderByDescending(y => y).ToListAsync(ct);
        var languages = await db.Questions
            .Where(q => q.ForeignLanguage != null)
            .Select(q => new { q.Year, q.ForeignLanguage })
            .Distinct()
            .ToListAsync(ct);
        var editions = years.Select(y => new EditionDto(y, languages
            .Where(l => l.Year == y).Select(l => l.ForeignLanguage!).Order().ToList())).ToList();

        return new QuestionCatalogDto(years, editions, areas.Select(a => new AreaCatalogDto(
            a.Id, a.Code, a.Name,
            a.Subjects.SelectMany(s => s.Topics).Sum(t => counts.GetValueOrDefault(t.Id)),
            a.Subjects.OrderBy(s => s.Name).Select(s => new SubjectDto(
                s.Id, s.Name,
                s.Topics.OrderBy(t => t.Name).Select(t => new TopicDto(t.Id, t.Name, counts.GetValueOrDefault(t.Id))).ToList()
            )).ToList()
        )).ToList());
    }

    public async Task<List<QuestionBankItemDto>> GetBankAsync(
        int? year, string? areaCode, int? subjectId, int? topicId, CancellationToken ct = default)
    {
        var scales = PerformanceCalculator.ScaleLookup(await db.TriScales.AsNoTracking().ToListAsync(ct));

        var query = db.Questions.AsNoTracking()
            .Include(q => q.Area)
            .Include(q => q.Subject)
            .Include(q => q.Topic)
            .Include(q => q.Skill)
            .Include(q => q.Alternatives)
            .AsQueryable();

        if (year.HasValue) query = query.Where(q => q.Year == year);
        if (!string.IsNullOrWhiteSpace(areaCode)) query = query.Where(q => q.Area.Code == areaCode);
        if (subjectId.HasValue) query = query.Where(q => q.SubjectId == subjectId);
        if (topicId.HasValue) query = query.Where(q => q.TopicId == topicId);

        var questions = await query
            .OrderByDescending(q => q.Year).ThenBy(q => q.Number).ThenBy(q => q.ForeignLanguage)
            .ToListAsync(ct);

        return questions.Select(q => new QuestionBankItemDto(
            q.Id, q.Year, q.Number, q.Day,
            q.Area.Code, q.Area.Name,
            q.SubjectId, q.Subject.Name,
            q.TopicId, q.Topic.Name,
            q.ForeignLanguage,
            q.Skill.Code, q.Skill.Description,
            q.Statement,
            q.Alternatives.OrderBy(a => a.Letter).Select(a => new AlternativeDto(a.Letter, a.Text)).ToList(),
            q.CorrectOption,
            q.TriB.HasValue && scales.TryGetValue((q.AreaId, q.Year), out var scale)
                ? Math.Round(TriScorer.DifficultyOnEnemScale(q.TriB.Value, scale))
                : null,
            q.TriExclusionReason,
            q.Topic.Code
        )).ToList();
    }

    /// <summary>Anos com questões, do mais recente ao mais antigo.</summary>
    public Task<List<int>> GetYearsAsync(CancellationToken ct = default) =>
        db.Questions.Select(q => q.Year).Distinct().OrderByDescending(y => y).ToListAsync(ct);

    /// <summary>Lista pública das questões de uma prova, na ordem do caderno.</summary>
    public async Task<List<PublicQuestionSummaryDto>> GetPublicIndexAsync(int year, CancellationToken ct = default) =>
        (await GetBankAsync(year, null, null, null, ct))
            .Select(q => new PublicQuestionSummaryDto(
                QuestionSlug.For(q.Number, q.ForeignLanguage), q.Year, q.Number, q.ForeignLanguage,
                q.AreaCode, q.AreaName, q.Subject, q.Topic, PlainText.Excerpt(q.Statement, 160)))
            .ToList();

    /// <summary>Questão da página pública pelo ano e pelo endereço ("42", "3-ingles"); nula se não existir.</summary>
    public async Task<PublicQuestionDto?> GetPublicQuestionAsync(int year, string slug, CancellationToken ct = default)
    {
        if (!QuestionSlug.TryParse(slug, out int number, out string? language)) return null;

        var questions = await GetBankAsync(year, null, null, null, ct);
        int index = questions.FindIndex(q => q.Number == number && q.ForeignLanguage == language);
        if (index < 0) return null;

        string? SlugAt(int i) => i >= 0 && i < questions.Count
            ? QuestionSlug.For(questions[i].Number, questions[i].ForeignLanguage)
            : null;
        return new PublicQuestionDto(SlugAt(index)!, questions[index], SlugAt(index - 1), SlugAt(index + 1));
    }
}
