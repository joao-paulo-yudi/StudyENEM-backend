using Estudenem.Application.Common.Abstractions;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.Common;
using Estudenem.Domain.Entities;
using Estudenem.Domain.Exams;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Estudenem.Infrastructure.Persistence.Seed;

/// <summary>
/// Dados de demonstração: contas com um histórico de simulados para que os dashboards e o plano de
/// estudos tenham conteúdo. O banco de questões não é criado aqui, e sim pela migration CargaEnem2022.
/// </summary>
public sealed class DemoSeeder
{
    private readonly AppDbContext db;
    private readonly DemoAccountRegistry registry;
    private readonly IPasswordHasher passwords;
    private readonly ILogger<DemoSeeder> logger;

    public DemoSeeder(AppDbContext db, DemoAccountRegistry registry, IPasswordHasher passwords, ILogger<DemoSeeder> logger)
    {
        this.db = db;
        this.registry = registry;
        this.passwords = passwords;
        this.logger = logger;
    }

    /// <summary>
    /// Cria as contas que faltam e o histórico de cada conta que ainda não tem simulados. Contas que já
    /// existem recebem o nome e a senha configurados (assim uma senha nova no .env vale sem reset);
    /// históricos existentes não são alterados. Idempotente.
    /// </summary>
    public async Task ApplyAsync(CancellationToken ct = default)
    {
        registry.Validate();

        foreach (var account in registry.Accounts())
        {
            var user = await db.Users.FirstOrDefaultAsync(u => u.Email == account.Email, ct);
            if (user is null)
            {
                user = NewUser(account);
                db.Users.Add(user);
                await db.SaveChangesAsync(ct);
            }
            else if (user.Name != account.Name || !passwords.Verify(account.Password, user.PasswordHash, user.PasswordSalt))
            {
                var fresh = NewUser(account);
                user.Name = fresh.Name;
                user.PasswordHash = fresh.PasswordHash;
                user.PasswordSalt = fresh.PasswordSalt;
                await db.SaveChangesAsync(ct);
                logger.LogInformation("Nome e senha de {Email} atualizados conforme a configuração.", account.Email);
            }

            if (!await db.Attempts.AnyAsync(a => a.UserId == user.Id, ct) && await SeedHistoryAsync(user, ct))
                logger.LogInformation("Histórico de demonstração criado para {Email}.", account.Email);
        }
    }

    /// <summary>
    /// Volta o banco ao estado inicial da avaliação: apaga todos os simulados e todas as contas fora da
    /// lista de demonstração (demoNN e extras), inclusive as criadas pelos avaliadores, restaura nome e
    /// senha das contas da lista e recria os históricos. Essas contas mantêm o id, então quem já estava
    /// logado continua na mesma conta; os ids das contas apagadas nunca são reaproveitados.
    /// </summary>
    public async Task ResetAsync(CancellationToken ct = default)
    {
        registry.Validate();
        // Sem contas demoNN, o reset apagaria as contas reais do desenvolvimento.
        // Com a demonstração desligada a lista fica vazia, e o reset apagaria todas as contas.
        if (!registry.Options.Enabled || registry.Options.Accounts == 0)
            throw new InvalidOperationException("O reset só existe no ambiente de avaliação (Demo__Accounts maior que zero).");

        var accounts = registry.Accounts().ToDictionary(a => a.Email);
        var emails = accounts.Keys.ToList();

        await using (var transaction = await db.Database.BeginTransactionAsync(ct))
        {
            // simulado → resposta/resultado e usuario → simulado são apagados em cascata.
            int attempts = await db.Attempts.ExecuteDeleteAsync(ct);
            int users = await db.Users.Where(u => !emails.Contains(u.Email)).ExecuteDeleteAsync(ct);

            foreach (var user in await db.Users.Where(u => emails.Contains(u.Email)).ToListAsync(ct))
            {
                var fresh = NewUser(accounts[user.Email]);
                user.Name = fresh.Name;
                user.PasswordHash = fresh.PasswordHash;
                user.PasswordSalt = fresh.PasswordSalt;
                user.GoogleId = null;
                user.TermsVersion = null;
                user.TermsAcceptedAt = null;
                user.AgeGroup = null;
                user.GuardianConsent = false;
            }
            await db.SaveChangesAsync(ct);
            await transaction.CommitAsync(ct);

            logger.LogInformation("Reset: {Attempts} simulados e {Users} contas fora da lista de demonstração apagados.", attempts, users);
        }

        db.ChangeTracker.Clear();
        await ApplyAsync(ct);
    }

    private User NewUser(DemoAccount account)
    {
        var (hash, salt) = passwords.Hash(account.Password);
        return new User
        {
            Name = account.Name,
            Email = account.Email,
            PasswordHash = hash,
            PasswordSalt = salt,
            CreatedAt = DateTime.UtcNow.AddDays(-80),
        };
    }

    // As respostas são sorteadas pelo próprio modelo da TRI (3PL) com os parâmetros reais dos
    // itens e uma proficiência θ por área que cresce ao longo das semanas: aluno mais forte em
    // Linguagens, depois Humanas e Natureza, e claramente mais fraco em Matemática.
    private static readonly Dictionary<string, (double Start, double End)> DemoTheta = new()
    {
        ["LC"] = (0.70, 1.20),
        ["CH"] = (0.30, 0.80),
        ["CN"] = (-0.10, 0.40),
        ["MT"] = (-0.50, 0.00),
    };

    /// <summary>
    /// Código do conteúdo em que o aluno erra todas as questões (Eletricidade: circuitos, potência e consumo).
    /// Fica fora de Matemática de propósito: a área mais fraca e o conteúdo prioritário exigem leituras diferentes
    /// do painel. Com muitas respostas erradas, o domínio estimado fica perto de zero e o conteúdo abre o plano.
    /// </summary>
    private const string WeakTopic = "FIS-ELE";

    /// <summary>
    /// Habilidade fundamental em que o aluno vai pior do que o próprio nível prevê: nas questões com gráfico, a
    /// chance de acerto dada pela TRI é multiplicada por <see cref="WeakSkillFactor"/>. É o que o diagnóstico deve
    /// apontar. (Baixar a proficiência não bastava: nas questões difíceis a chance já fica perto do acerto casual.)
    /// </summary>
    private const string WeakSkill = "GRAFICO";
    private const double WeakSkillFactor = 0.2;

    private static readonly Dictionary<string, int> DemoSecondsPerQuestion = new()
    {
        ["LC"] = 140, ["CH"] = 150, ["CN"] = 200, ["MT"] = 215,
    };

    /// <summary>Semente fixa: toda conta recebe exatamente o mesmo histórico.</summary>
    private const int HistorySeed = 20260624;

    private async Task<bool> SeedHistoryAsync(User user, CancellationToken ct)
    {
        // Ordenado por id: com a mesma semente, a mesma ordem do banco gera os mesmos sorteios.
        var pool = await db.Questions
            .Include(q => q.Area)
            .Include(q => q.Topic)
            .Include(q => q.FoundationalSkills)
            .Where(q => q.CorrectOption != null && (q.ForeignLanguage == null || q.ForeignLanguage == ForeignLanguages.English))
            .OrderBy(q => q.Id)
            .ToListAsync(ct);
        if (pool.Count == 0) return false;

        var scales = PerformanceCalculator.ScaleLookup(await db.TriScales.ToListAsync(ct));
        var rng = new Random(HistorySeed);

        // (dias atrás, modo, área em foco, conteúdo em foco, quantidade de questões)
        var specs = new (int DaysAgo, string Mode, string? Area, string? Topic, int Count)[]
        {
            (74, AttemptModes.General, null, null, 20),
            (66, AttemptModes.Focused, "MT", null, 10),
            (58, AttemptModes.General, null, null, 30),
            (47, AttemptModes.Focused, "CN", null, 15),
            (38, AttemptModes.General, null, null, 45),
            (33, AttemptModes.Focused, null, WeakTopic, 5),
            (27, AttemptModes.Focused, "MT", null, 15),
            (21, AttemptModes.Focused, null, WeakTopic, 5),
            (16, AttemptModes.General, null, null, 30),
            (6,  AttemptModes.General, null, null, 45),
        };

        for (int i = 0; i < specs.Length; i++)
        {
            var spec = specs[i];
            double progress = (double)i / (specs.Length - 1);
            var candidates = spec.Topic is not null ? pool.Where(q => q.Topic.Code == spec.Topic).ToList()
                : spec.Area is not null ? pool.Where(q => q.Area.Code == spec.Area).ToList()
                : pool;
            if (candidates.Count == 0) continue;
            var selected = QuestionSelector.Select(candidates, spec.Area is null && spec.Topic is null, spec.Count, rng);

            var startedAt = DateTime.UtcNow.AddDays(-spec.DaysAgo).AddHours(-rng.Next(1, 6));
            var attempt = new Attempt
            {
                UserId = user.Id,
                Mode = spec.Mode,
                AreaId = spec.Area is null ? null : selected[0].AreaId,
                TopicId = spec.Topic is null ? null : selected[0].TopicId,
                ForeignLanguage = ForeignLanguages.English,
                StartedAt = startedAt,
                TimeLimitSeconds = selected.Count * QuestionSelector.SecondsPerQuestion,
            };

            int order = 0;
            foreach (var q in selected)
            {
                var (start, end) = DemoTheta[q.Area.Code];
                double theta = start + (end - start) * progress;
                double pCorrect = q.Topic.Code == WeakTopic ? 0
                    : q.HasTriParameters ? TriScorer.Probability(q.TriA!.Value, q.TriB!.Value, q.TriC!.Value, theta)
                    : 0.5;
                if (q.FoundationalSkills.Any(s => s.Code == WeakSkill)) pCorrect *= WeakSkillFactor;
                bool correct = rng.NextDouble() < pCorrect;
                // Itens mais difíceis tendem a tomar mais tempo.
                double difficultyFactor = q.TriB.HasValue ? 1 + Math.Clamp(q.TriB.Value - theta, -1, 2) * 0.15 : 1;
                int seconds = (int)(DemoSecondsPerQuestion[q.Area.Code] * difficultyFactor * (0.7 + rng.NextDouble() * 0.6));

                attempt.Answers.Add(new AttemptAnswer
                {
                    Question = q,
                    QuestionId = q.Id,
                    Order = ++order,
                    SelectedOption = correct ? q.CorrectOption : WrongOption(q.CorrectOption!.Value, rng),
                    IsCorrect = correct,
                    TimeSpentSeconds = seconds,
                });
            }

            attempt.TimeTakenSeconds = attempt.Answers.Sum(a => a.TimeSpentSeconds ?? 0);
            attempt.FinishedAt = startedAt.AddSeconds(attempt.TimeTakenSeconds.Value);
            foreach (var result in PerformanceCalculator.BuildAttemptResults(attempt.Answers, scales))
                attempt.Results.Add(result);

            db.Attempts.Add(attempt);
        }

        await db.SaveChangesAsync(ct);
        return true;
    }

    private static char WrongOption(char correct, Random rng)
    {
        char c;
        do { c = (char)('A' + rng.Next(5)); } while (c == correct);
        return c;
    }
}
