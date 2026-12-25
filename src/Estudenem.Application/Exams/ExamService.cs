using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Common.Caching;
using Estudenem.Application.Common.Exceptions;
using Estudenem.Application.Questions;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.Common;
using Estudenem.Domain.Entities;
using Estudenem.Domain.Exams;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Application.Exams;

/// <summary>Simulados: montagem (RF02), correção e resultado (RF04) e histórico (RF08).</summary>
public sealed class ExamService(IApplicationDbContext db, IMemoryCache cache, TimeProvider clock)
{
    public async Task<StartAttemptResponseDto> StartAttemptAsync(int userId, StartAttemptDto dto, CancellationToken ct = default)
    {
        var mode = AttemptModes.Normalize(dto.Mode);
        var language = ForeignLanguages.Normalize(dto.ForeignLanguage);

        if (dto.Year is int year)
        {
            if (!await db.Questions.AnyAsync(q => q.Year == year, ct))
                throw new NotFoundException($"Não há questões do ENEM {year} no banco.");
            // Algumas edições só têm as questões 1 a 5 de uma das línguas (veja tools/enem-import/README.md).
            bool hasLanguageQuestions = mode == AttemptModes.General || dto.AreaCode == "LC";
            if (hasLanguageQuestions && !await db.Questions.AnyAsync(q => q.Year == year && q.ForeignLanguage == language, ct))
                throw new InvalidRequestException(
                    $"O ENEM {year} não tem as questões de {(language == ForeignLanguages.English ? "inglês" : "espanhol")} no banco. Escolha a outra língua estrangeira.");
        }

        // Prova completa: todas as questões de uma edição, na ordem do caderno. Só nela entram as
        // questões anuladas pelo INEP (sem gabarito), para manter a numeração original; elas não
        // contam na correção. Sem edição escolhida, as questões são sorteadas entre todas.
        bool fullExam = mode == AttemptModes.General && dto.Year.HasValue && dto.Count >= QuestionSelector.FullExamQuestions;
        // O sorteio só precisa de id, área, ano e número: carregar enunciados e alternativas de
        // todas as elegíveis transferia o banco inteiro do Neon a cada simulado geral.
        // A carga completa é só das questões sorteadas, mais abaixo.
        var query = db.Questions.AsNoTracking()
            .Where(q => (fullExam || q.CorrectOption != null)
                        && (q.ForeignLanguage == null || q.ForeignLanguage == language)
                        && (dto.Year == null || q.Year == dto.Year));

        Area? area = null;
        Topic? topic = null;
        FoundationalSkill? skill = null;
        if (mode == AttemptModes.Focused)
        {
            if (dto.TopicId is not null || !string.IsNullOrWhiteSpace(dto.TopicCode))
            {
                topic = (dto.TopicId is int id
                            ? await db.Topics.FindAsync([id], ct)
                            : await db.Topics.FirstOrDefaultAsync(t => t.Code == dto.TopicCode, ct))
                        ?? throw new NotFoundException("Conteúdo não encontrado.");
                int topicId = topic.Id;
                query = query.Where(q => q.TopicId == topicId);
            }
            else if (!string.IsNullOrWhiteSpace(dto.FoundationalSkillCode))
            {
                skill = await db.FoundationalSkills.FirstOrDefaultAsync(s => s.Code == dto.FoundationalSkillCode, ct)
                    ?? throw new NotFoundException("Habilidade fundamental não encontrada.");
                int skillId = skill.Id;
                query = query.Where(q => q.FoundationalSkills.Any(s => s.Id == skillId));
            }
            else if (!string.IsNullOrWhiteSpace(dto.AreaCode))
            {
                area = await db.Areas.FirstOrDefaultAsync(a => a.Code == dto.AreaCode, ct)
                    ?? throw new NotFoundException("Área não encontrada.");
                query = query.Where(q => q.AreaId == area.Id);
            }
            else
            {
                throw new InvalidRequestException("Informe a área ou o conteúdo do simulado focado.");
            }
        }

        var pool = await query
            .Select(q => new { q.Id, q.AreaId, AreaOrder = q.Area.Order, q.Year, q.Number })
            .ToListAsync(ct);
        // O treino de uma habilidade fundamental mistura áreas (gráficos aparecem em Matemática, Natureza e Humanas):
        // as vagas são divididas entre elas, como no simulado geral.
        var stubs = pool.Select(p => new Question
        {
            Id = p.Id, AreaId = p.AreaId, Year = p.Year, Number = p.Number,
            Area = new Area { Id = p.AreaId, Order = p.AreaOrder },
        }).ToList();
        var drawn = QuestionSelector.Select(stubs, balanceAreas: mode == AttemptModes.General || skill is not null, dto.Count, Random.Shared);
        if (drawn.Count == 0)
            throw new ConflictException("Não há questões disponíveis para essa configuração.");

        var drawnIds = drawn.Select(q => q.Id).ToList();
        var loaded = await db.Questions.AsNoTracking()
            .Include(q => q.Area)
            .Include(q => q.Subject)
            .Include(q => q.Topic)
            .Include(q => q.Alternatives)
            .AsSplitQuery()
            .Where(q => drawnIds.Contains(q.Id))
            .ToListAsync(ct);
        var byId = loaded.ToDictionary(q => q.Id);
        var selected = drawnIds.Select(id => byId[id]).ToList();

        var attempt = new Attempt
        {
            UserId = userId,
            Mode = mode,
            AreaId = area?.Id ?? (topic is null ? null : selected[0].AreaId),
            TopicId = topic?.Id,
            FoundationalSkillId = skill?.Id,
            ForeignLanguage = language,
            StartedAt = clock.GetUtcNow().UtcDateTime,
            TimeLimitSeconds = dto.Timed ? selected.Count * QuestionSelector.SecondsPerQuestion : null,
        };
        int order = 0;
        foreach (var q in selected)
            attempt.Answers.Add(new AttemptAnswer { QuestionId = q.Id, Order = ++order });

        db.Attempts.Add(attempt);
        await db.SaveChangesAsync(ct);

        return new StartAttemptResponseDto(attempt.Id, attempt.TimeLimitSeconds, selected.Select(q => new ExamQuestionDto(
            q.Id, q.Year, q.Number, q.Area.Code, q.Area.Name, q.Subject.Name, q.Topic.Name, q.ForeignLanguage, q.Statement,
            q.Alternatives.OrderBy(a => a.Letter).Select(a => new AlternativeDto(a.Letter, a.Text)).ToList()
        )).ToList());
    }

    public async Task<AttemptResultDto> SubmitAttemptAsync(int userId, int attemptId, SubmitAttemptDto dto, CancellationToken ct = default)
    {
        var attempt = await db.Attempts
            .Include(a => a.Answers)
            .FirstOrDefaultAsync(a => a.Id == attemptId && a.UserId == userId, ct)
            ?? throw new NotFoundException("Simulado não encontrado.");
        if (attempt.FinishedAt is not null)
            throw new ConflictException("Este simulado já foi finalizado.");

        // A correção só precisa de gabarito, área, ano e parâmetros da TRI: carregar as questões
        // inteiras transferia o enunciado de todas elas do Neon a cada simulado enviado.
        var questionIds = attempt.Answers.Select(a => a.QuestionId).ToList();
        var questions = await db.Questions.AsNoTracking()
            .Where(q => questionIds.Contains(q.Id))
            .Select(q => new Question
            {
                Id = q.Id, AreaId = q.AreaId, Year = q.Year,
                CorrectOption = q.CorrectOption, TriA = q.TriA, TriB = q.TriB, TriC = q.TriC,
            })
            .ToDictionaryAsync(q => q.Id, ct);

        var submitted = (dto.Answers ?? [])
            .GroupBy(a => a.QuestionId)
            .ToDictionary(g => g.Key, g => g.Last());

        foreach (var answer in attempt.Answers)
        {
            if (submitted.TryGetValue(answer.QuestionId, out var s))
            {
                answer.SelectedOption = NormalizeOption(s.SelectedOption);
                answer.TimeSpentSeconds = s.TimeSpentSeconds is >= 0 ? s.TimeSpentSeconds : null;
            }
            // Em branco conta como erro, como no ENEM.
            char? correctOption = questions[answer.QuestionId].CorrectOption;
            answer.IsCorrect = answer.SelectedOption is not null
                               && correctOption is not null
                               && answer.SelectedOption == correctOption;
        }

        attempt.FinishedAt = clock.GetUtcNow().UtcDateTime;
        attempt.TimeTakenSeconds = dto.TimeTakenSeconds is >= 0
            ? dto.TimeTakenSeconds
            : attempt.Answers.Sum(a => a.TimeSpentSeconds ?? 0);

        var scales = await cache.TriScaleLookupAsync(db, ct);
        // Cópias soltas para o cálculo: ligar a questão projetada à resposta rastreada faria o
        // EF tentar gravar a questão de novo no SaveChanges.
        var evidence = attempt.Answers.Select(a => new AttemptAnswer
        {
            IsCorrect = a.IsCorrect,
            TimeSpentSeconds = a.TimeSpentSeconds,
            Question = questions[a.QuestionId],
        });
        foreach (var result in PerformanceCalculator.BuildAttemptResults(evidence, scales))
            attempt.Results.Add(result);

        await db.SaveChangesAsync(ct);
        return await GetAttemptResultAsync(userId, attemptId, ct);
    }

    public async Task<AttemptResultDto> GetAttemptResultAsync(int userId, int attemptId, CancellationToken ct = default)
    {
        var attempt = await db.Attempts.AsNoTracking()
            .FinishedWithResults(userId)
            .FirstOrDefaultAsync(a => a.Id == attemptId, ct)
            ?? throw new NotFoundException("Resultado não encontrado.");

        // Só os metadados que a tela de resultado mostra; o enunciado não entra no DTO.
        var rows = await db.AttemptAnswers.AsNoTracking()
            .Where(a => a.AttemptId == attemptId)
            .OrderBy(a => a.Order)
            .Select(a => new
            {
                a.QuestionId,
                a.Order,
                a.SelectedOption,
                a.IsCorrect,
                a.TimeSpentSeconds,
                a.Question.Year,
                a.Question.Number,
                AreaCode = a.Question.Area.Code,
                Subject = a.Question.Subject.Name,
                a.Question.TopicId,
                Topic = a.Question.Topic.Name,
                a.Question.CorrectOption,
            })
            .ToListAsync(ct);

        var summary = attempt.ToSummary();
        var byTopic = rows
            .Where(a => a.CorrectOption is not null)
            .GroupBy(a => a.TopicId)
            .Select(g =>
            {
                var q = g.First();
                int total = g.Count(), correct = g.Count(a => a.IsCorrect);
                return new TopicResultDto(q.TopicId, q.Topic, q.Subject, q.AreaCode, total, correct,
                    PerformanceCalculator.Percentage(correct, total));
            })
            .OrderBy(t => t.Percentage).ThenByDescending(t => t.Total)
            .ToList();

        var answers = rows.Select(a => new AnswerResultDto(
            a.QuestionId, a.Order, a.Year, a.Number, a.AreaCode,
            a.Subject, a.Topic,
            a.SelectedOption, a.CorrectOption, a.IsCorrect, a.TimeSpentSeconds
        )).ToList();

        return new AttemptResultDto(
            attempt.Id, attempt.Mode, attempt.Area?.Code, attempt.Topic?.Name ?? attempt.FoundationalSkill?.Name,
            attempt.StartedAt, attempt.FinishedAt!.Value, attempt.TimeTakenSeconds,
            summary.Total, summary.Correct, summary.Percentage, summary.TriAverage,
            summary.ByArea, byTopic, answers);
    }

    public async Task<List<AttemptSummaryDto>> GetHistoryAsync(int userId, CancellationToken ct = default)
    {
        var attempts = await db.Attempts.AsNoTracking()
            .FinishedWithResults(userId)
            .OrderByDescending(a => a.FinishedAt)
            .ToListAsync(ct);

        return attempts.Select(a => a.ToSummary()).ToList();
    }

    private static char? NormalizeOption(char? option)
    {
        if (option is null) return null;
        char c = char.ToUpperInvariant(option.Value);
        return c is >= 'A' and <= 'E' ? c : null;
    }
}
