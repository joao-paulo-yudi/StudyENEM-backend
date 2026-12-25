using Estudenem.Application.Exams;
using Estudenem.Application.Questions;
using Estudenem.Domain.Entities;
using Estudenem.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Tests;

/// <summary>
/// Banco de questões com cache: o conteúdo só muda com deploy, então leitura repetida
/// não volta ao banco (foi a releitura constante que estourou a transferência do Neon).
/// </summary>
public class QuestionServiceTests
{
    private static AppDbContext NewDb() =>
        new(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options);

    private static QuestionService NewService(AppDbContext db) =>
        new(db, new MemoryCache(new MemoryCacheOptions()));

    /// <summary>Uma área com questões de língua estrangeira e comuns, em duas edições.</summary>
    private static async Task SeedAsync(AppDbContext db)
    {
        var area = new Area { Id = 1, Code = "LC", Name = "Linguagens", Order = 1 };
        var subject = new Subject { Id = 1, AreaId = 1, Name = "Língua Portuguesa" };
        var topic = new Topic { Id = 1, SubjectId = 1, Name = "Interpretação", Code = "POR-INT" };
        var skill = new Skill { Id = 1, AreaId = 1, Code = 1, Competency = 1, Description = "Habilidade 1" };
        db.AddRange(area, subject, topic, skill);

        int id = 0;
        foreach (var (year, number, language) in new (int, int, string?)[]
                 {
                     (2022, 1, "espanhol"), (2022, 1, "ingles"), (2022, 2, null), (2022, 3, null),
                     (2023, 1, "ingles"),
                 })
        {
            var question = new Question
            {
                Id = ++id, AreaId = 1, SubjectId = 1, TopicId = 1, SkillId = 1,
                Year = year, Number = number, Day = 1, ForeignLanguage = language,
                Statement = $"Enunciado da questão {number} de {year}. " + new string('x', 300),
                CorrectOption = 'A', ClassificationMethod = "manual",
            };
            foreach (char letter in "ABCDE")
                question.Alternatives.Add(new Alternative { Letter = letter, Text = $"Alternativa {letter}" });
            db.Questions.Add(question);
        }
        await db.SaveChangesAsync();
    }

    [Fact]
    public async Task AnosEIndice_VemDoCache_NasLeiturasSeguintes()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var service = NewService(db);

        Assert.Equal([2023, 2022], await service.GetYearsAsync());
        Assert.Equal(4, (await service.GetPublicIndexAsync(2022)).Count);

        // Conteúdo novo só entra com deploy (processo novo): a leitura repetida não volta ao banco.
        db.Questions.Add(new Question
        {
            Id = 99, AreaId = 1, SubjectId = 1, TopicId = 1, SkillId = 1,
            Year = 2024, Number = 1, Day = 1, Statement = "Nova edição.", CorrectOption = 'A',
            ClassificationMethod = "manual",
        });
        await db.SaveChangesAsync();

        Assert.Equal([2023, 2022], await service.GetYearsAsync());
        Assert.Equal(4, (await service.GetPublicIndexAsync(2022)).Count);
    }

    [Fact]
    public async Task QuestaoPublica_TrazVizinhasNaOrdemDoCaderno()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var service = NewService(db);

        var ingles = await service.GetPublicQuestionAsync(2022, "1-ingles");
        Assert.NotNull(ingles);
        Assert.Equal("1-espanhol", ingles.PreviousSlug);
        Assert.Equal("2", ingles.NextSlug);
        Assert.Equal(5, ingles.Question.Alternatives.Count);

        var segunda = await service.GetPublicQuestionAsync(2022, "2");
        Assert.NotNull(segunda);
        Assert.Equal("1-ingles", segunda.PreviousSlug);
        Assert.Equal("3", segunda.NextSlug);

        Assert.Null(await service.GetPublicQuestionAsync(2022, "99"));
        Assert.Null(await service.GetPublicQuestionAsync(2022, "abc"));
    }

    [Fact]
    public async Task IndicePublico_ResumeEnunciadoSemAlternativas()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var service = NewService(db);

        var index = await service.GetPublicIndexAsync(2022);

        Assert.Equal(["1-espanhol", "1-ingles", "2", "3"], index.Select(q => q.Slug));
        Assert.All(index, q => Assert.True(q.Excerpt.Length <= 161));
    }

    [Fact]
    public async Task Banco_SemTakeRetornaTudo_ComSkipETakePagina()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var service = NewService(db);

        var all = await service.GetBankAsync(null, null, null, null);
        Assert.Equal(5, all.Count);
        Assert.All(all, q => Assert.Equal(5, q.Alternatives.Count));

        var page = await service.GetBankAsync(null, null, null, null, skip: 1, take: 2);
        Assert.Equal(2, page.Count);
        Assert.Equal(all.Skip(1).Take(2).Select(q => q.Id), page.Select(q => q.Id));

        var year = await service.GetBankAsync(2022, null, null, null, take: 2);
        Assert.Equal([1, 1], year.Select(q => q.Number));
    }

    [Fact]
    public async Task SimuladoGeral_SorteiaDoPoolECarregaSoAsSelecionadas()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var exams = new ExamService(db, new MemoryCache(new MemoryCacheOptions()), TimeProvider.System);

        var started = await exams.StartAttemptAsync(1,
            new StartAttemptDto("geral", Count: 2, AreaCode: null, TopicId: null,
                ForeignLanguage: "ingles", Timed: false));

        Assert.Equal(2, started.Questions.Count);
        Assert.All(started.Questions, q => Assert.Equal(5, q.Alternatives.Count));
        Assert.Equal(2, await db.AttemptAnswers.CountAsync());
    }
}
