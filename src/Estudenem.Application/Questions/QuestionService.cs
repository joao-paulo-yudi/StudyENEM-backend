using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Common.Caching;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Application.Questions;

/// <summary>
/// Banco de questões (RF03, RF09): catálogo de áreas/disciplinas/conteúdos e listagem.
/// O conteúdo só muda com um deploy (carga das provas via migration), então tudo que é
/// lido daqui fica em cache na memória até o processo reiniciar: crawler e visita repetida
/// não voltam ao banco. Sem isso, cada página pública relia um ano inteiro de prova do
/// Neon e a transferência gratuita do mês acabou em oito dias.
/// </summary>
public sealed class QuestionService(IApplicationDbContext db, IMemoryCache cache)
{
    public Task<QuestionCatalogDto> GetCatalogAsync(CancellationToken ct = default) =>
        cache.GetOrFillAsync("questoes:catalogo", LoadCatalogAsync, ct);

    /// <summary>Anos com questões, do mais recente ao mais antigo.</summary>
    public Task<List<int>> GetYearsAsync(CancellationToken ct = default) =>
        cache.GetOrFillAsync("questoes:anos", async token =>
            await db.Questions.Select(q => q.Year).Distinct().OrderByDescending(y => y).ToListAsync(token), ct);

    /// <summary>
    /// Banco de questões com gabarito e metadados do INEP. Sem <paramref name="take"/> retorna tudo
    /// que o filtro alcança, como a tela de questões espera (ela filtra e busca no navegador);
    /// com <paramref name="skip"/>/<paramref name="take"/> pagina no banco.
    /// </summary>
    public Task<List<QuestionBankItemDto>> GetBankAsync(
        int? year, string? areaCode, int? subjectId, int? topicId,
        int? skip = null, int? take = null, CancellationToken ct = default)
    {
        int offset = Math.Max(skip ?? 0, 0);
        int? limit = take is null ? null : Math.Clamp(take.Value, 1, 1000);
        return cache.GetOrFillAsync($"questoes:banco:{year}:{areaCode}:{subjectId}:{topicId}:{offset}:{limit}",
            token => LoadBankAsync(year, areaCode, subjectId, topicId, offset, limit, token), ct);
    }

    /// <summary>Lista pública das questões de uma prova, na ordem do caderno.</summary>
    public Task<List<PublicQuestionSummaryDto>> GetPublicIndexAsync(int year, CancellationToken ct = default) =>
        cache.GetOrFillAsync($"questoes:indice:{year}", token => LoadPublicIndexAsync(year, token), ct);

    /// <summary>Questão da página pública pelo ano e pelo endereço ("42", "3-ingles"); nula se não existir.</summary>
    public async Task<PublicQuestionDto?> GetPublicQuestionAsync(int year, string slug, CancellationToken ct = default)
    {
        if (!QuestionSlug.TryParse(slug, out int number, out string? language)) return null;

        string key = $"questoes:publica:{year}:{QuestionSlug.For(number, language)}";
        if (cache.TryGetValue(key, out PublicQuestionDto? cached)) return cached;

        var question = await LoadBankItemsAsync(
            db.Questions.AsNoTracking()
                .Where(q => q.Year == year && q.Number == number && q.ForeignLanguage == language), ct);
        if (question.Count == 0) return null;

        // Anterior e próxima na ordem do caderno: só número e língua de cada questão do ano
        // (poucos KB, também em cache), em vez do ano inteiro com enunciados e alternativas.
        var order = await cache.GetOrFillAsync($"questoes:ordem:{year}", async token =>
            await db.Questions.AsNoTracking()
                .Where(q => q.Year == year)
                .OrderBy(q => q.Number).ThenBy(q => q.ForeignLanguage)
                .Select(q => new { q.Number, q.ForeignLanguage })
                .ToListAsync(token), ct);
        int index = order.FindIndex(q => q.Number == number && q.ForeignLanguage == language);

        string? SlugAt(int i) => i >= 0 && i < order.Count
            ? QuestionSlug.For(order[i].Number, order[i].ForeignLanguage)
            : null;
        var page = new PublicQuestionDto(SlugAt(index)!, question[0], SlugAt(index - 1), SlugAt(index + 1));
        cache.SetNeverExpires(key, page);
        return page;
    }

    private async Task<QuestionCatalogDto> LoadCatalogAsync(CancellationToken ct)
    {
        var counts = await db.Questions
            .GroupBy(q => q.TopicId)
            .Select(g => new { TopicId = g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.TopicId, x => x.Count, ct);

        var areas = await db.Areas.AsNoTracking()
            .Include(a => a.Subjects).ThenInclude(s => s.Topics)
            .OrderBy(a => a.Order)
            .ToListAsync(ct);

        var years = await GetYearsAsync(ct);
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

    private Task<List<QuestionBankItemDto>> LoadBankAsync(
        int? year, string? areaCode, int? subjectId, int? topicId, int skip, int? take, CancellationToken ct)
    {
        var query = db.Questions.AsNoTracking().AsQueryable();
        if (year.HasValue) query = query.Where(q => q.Year == year);
        if (!string.IsNullOrWhiteSpace(areaCode)) query = query.Where(q => q.Area.Code == areaCode);
        if (subjectId.HasValue) query = query.Where(q => q.SubjectId == subjectId);
        if (topicId.HasValue) query = query.Where(q => q.TopicId == topicId);

        query = query.OrderByDescending(q => q.Year).ThenBy(q => q.Number).ThenBy(q => q.ForeignLanguage);
        if (skip > 0) query = query.Skip(skip);
        if (take.HasValue) query = query.Take(take.Value);
        return LoadBankItemsAsync(query, ct);
    }

    /// <summary>
    /// Projeta só as colunas do DTO, uma linha por questão, e busca as alternativas numa
    /// segunda consulta enxuta. Antes o Include de alternativas duplicava o enunciado
    /// inteiro uma vez por alternativa no resultado vindo do banco.
    /// </summary>
    private async Task<List<QuestionBankItemDto>> LoadBankItemsAsync(IQueryable<Question> query, CancellationToken ct)
    {
        var rows = await query.Select(q => new
        {
            q.Id,
            q.Year,
            q.Number,
            q.Day,
            AreaCode = q.Area.Code,
            AreaName = q.Area.Name,
            q.SubjectId,
            Subject = q.Subject.Name,
            q.TopicId,
            Topic = q.Topic.Name,
            TopicCode = q.Topic.Code,
            q.ForeignLanguage,
            Skill = q.Skill.Code,
            SkillDescription = q.Skill.Description,
            q.Statement,
            q.CorrectOption,
            q.AreaId,
            q.TriB,
            q.TriExclusionReason,
        }).ToListAsync(ct);
        if (rows.Count == 0) return [];

        var ids = rows.Select(r => r.Id).ToList();
        var alternatives = (await db.Alternatives.AsNoTracking()
                .Where(a => ids.Contains(a.QuestionId))
                .OrderBy(a => a.Letter)
                .Select(a => new { a.QuestionId, a.Letter, a.Text })
                .ToListAsync(ct))
            .GroupBy(a => a.QuestionId)
            .ToDictionary(g => g.Key, g => g.Select(a => new AlternativeDto(a.Letter, a.Text)).ToList());

        var scales = await cache.TriScaleLookupAsync(db, ct);

        return rows.Select(q => new QuestionBankItemDto(
            q.Id, q.Year, q.Number, q.Day,
            q.AreaCode, q.AreaName,
            q.SubjectId, q.Subject,
            q.TopicId, q.Topic,
            q.ForeignLanguage,
            q.Skill, q.SkillDescription,
            q.Statement,
            alternatives.GetValueOrDefault(q.Id) ?? [],
            q.CorrectOption,
            q.TriB.HasValue && scales.TryGetValue((q.AreaId, q.Year), out var scale)
                ? Math.Round(TriScorer.DifficultyOnEnemScale(q.TriB.Value, scale))
                : null,
            q.TriExclusionReason,
            q.TopicCode
        )).ToList();
    }

    private async Task<List<PublicQuestionSummaryDto>> LoadPublicIndexAsync(int year, CancellationToken ct)
    {
        // Só o resumo: metadados e o começo do enunciado cortado no próprio SQL.
        // 4000 caracteres cobrem imagem/tabela no início e ainda geram o mesmo excerpt de 160.
        var rows = await db.Questions.AsNoTracking()
            .Where(q => q.Year == year)
            .OrderBy(q => q.Number).ThenBy(q => q.ForeignLanguage)
            .Select(q => new
            {
                q.Number,
                q.ForeignLanguage,
                AreaCode = q.Area.Code,
                AreaName = q.Area.Name,
                Subject = q.Subject.Name,
                Topic = q.Topic.Name,
                // O Postgres limita o substring sozinho; o condicional mantém a projeção
                // válida também para enunciado curto em qualquer provedor.
                StatementStart = q.Statement.Length > 4000 ? q.Statement.Substring(0, 4000) : q.Statement,
            })
            .ToListAsync(ct);

        return rows.Select(q => new PublicQuestionSummaryDto(
            QuestionSlug.For(q.Number, q.ForeignLanguage), year, q.Number, q.ForeignLanguage,
            q.AreaCode, q.AreaName, q.Subject, q.Topic, PlainText.Excerpt(q.StatementStart, 160)))
            .ToList();
    }
}
