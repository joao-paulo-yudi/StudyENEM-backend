using Estudenem.Application.Dashboard;
using Estudenem.Application.Diagnosis;
using Estudenem.Application.Exams;
using Estudenem.Application.Materials;
using Estudenem.Application.StudyPlans;
using Estudenem.Domain.Entities;
using Estudenem.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Tests;

/// <summary>
/// Painel, diagnóstico, plano e correção leem as respostas projetadas (sem enunciado) e os
/// catálogos em cache: os números têm de ser os mesmos de antes da projeção.
/// </summary>
public class AnalyticsProjectionTests
{
    private sealed class EmptyMaterials : IMaterialCatalog
    {
        public IReadOnlyList<MaterialSummaryDto> All => [];
        public MaterialDto? Find(string code) => null;
        public MaterialSummaryDto? Summary(string? code) => null;
    }

    private static AppDbContext NewDb() =>
        new(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options);

    private static MemoryCache NewCache() => new(new MemoryCacheOptions());

    /// <summary>Usuário, uma área com 4 questões (uma anulada) e a escala da TRI da edição.</summary>
    private static async Task SeedAsync(AppDbContext db)
    {
        db.AddRange(
            new User { Id = 1, Name = "Estudante", Email = "estudante@exemplo.com" },
            new Area { Id = 1, Code = "MT", Name = "Matemática", Order = 4 },
            new Subject { Id = 1, AreaId = 1, Name = "Matemática" },
            new Topic { Id = 1, SubjectId = 1, Name = "Porcentagem", Code = "MAT-POR", ThematicUnit = "Números" },
            new Skill { Id = 1, AreaId = 1, Code = 1, Competency = 1, Description = "Habilidade 1" },
            new FoundationalSkill
            {
                Id = 1, Code = "porcentagem", Name = "Porcentagem", Group = "matematica",
                Description = "Calcular porcentagens.", Order = 1,
            },
            new TriScale { Id = 1, AreaId = 1, Year = 2023, Intercept = 500, Slope = 100 });

        for (int number = 1; number <= 4; number++)
        {
            var question = new Question
            {
                Id = number, AreaId = 1, SubjectId = 1, TopicId = 1, SkillId = 1,
                Year = 2023, Number = number, Day = 2,
                Statement = $"Enunciado da questão {number}. " + new string('x', 300),
                // A questão 4 foi anulada pelo INEP: fora dos indicadores.
                CorrectOption = number == 4 ? null : 'A',
                TriA = 1.0, TriB = 0.0, TriC = 0.2,
                ClassificationMethod = "manual",
            };
            question.FoundationalSkills.Add(db.FoundationalSkills.Local.First());
            foreach (char letter in "ABCDE")
                question.Alternatives.Add(new Alternative { Letter = letter, Text = $"Alternativa {letter}" });
            db.Questions.Add(question);
        }
        await db.SaveChangesAsync();
    }

    /// <summary>Simulado focado enviado com 2 acertos e 1 erro (a questão anulada nem entra no sorteio).</summary>
    private static async Task<AttemptResultDto> SubmitAsync(AppDbContext db, IMemoryCache cache)
    {
        var exams = new ExamService(db, cache, TimeProvider.System);
        var started = await exams.StartAttemptAsync(1,
            new StartAttemptDto("foco", Count: 4, AreaCode: "MT", TopicId: null,
                ForeignLanguage: "ingles", Timed: false, Year: 2023));
        var answers = started.Questions.Select(q => new SubmitAnswerDto(
            q.Id, q.Number <= 2 ? 'A' : q.Number == 3 ? 'B' : null, 60)).ToList();
        return await exams.SubmitAttemptAsync(1, started.AttemptId, new SubmitAttemptDto(240, answers));
    }

    [Fact]
    public async Task CorrecaoEIndicadores_UsamAProjecaoSemEnunciado()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var cache = NewCache();

        var result = await SubmitAsync(db, cache);
        Assert.Equal(3, result.TotalQuestions);
        Assert.Equal(2, result.CorrectAnswers);
        Assert.Equal(3, result.Answers.Count);
        Assert.Equal("Porcentagem", Assert.Single(result.ByTopic).Topic);
        Assert.NotNull(result.TriAverage);

        var dashboard = await new DashboardService(db, cache, TimeProvider.System).GetSummaryAsync(1);
        Assert.Equal(1, dashboard.TotalAttempts);
        Assert.Equal(3, dashboard.TotalQuestions);
        Assert.Equal(2, dashboard.TotalCorrect);
        Assert.Equal("MT", Assert.Single(dashboard.ByArea).AreaCode);
        Assert.Equal("Porcentagem", Assert.Single(dashboard.ByTopic).Topic);
        Assert.Single(dashboard.History);

        var diagnosis = await new DiagnosisService(db, cache, new EmptyMaterials()).GetAsync(1);
        Assert.Equal(3, diagnosis.AnsweredQuestions);
        var skill = Assert.Single(diagnosis.Groups).Skills.Single();
        Assert.Equal("porcentagem", skill.Code);
        Assert.Equal(3, skill.Answered);
        Assert.Equal(2, skill.Correct);
        Assert.Equal("Números", Assert.Single(diagnosis.ByBnccUnit).Unit);

        var plan = await new StudyPlanService(db, cache, new EmptyMaterials(), TimeProvider.System).GetPlanAsync(1);
        Assert.Equal(1, plan.TotalTopics);
        Assert.Equal("Porcentagem", Assert.Single(plan.Items).Topic);
    }

    [Fact]
    public async Task Catalogos_VemDoCache_NasLeiturasSeguintes()
    {
        using var db = NewDb();
        await SeedAsync(db);
        var cache = NewCache();
        var diagnosis = new DiagnosisService(db, cache, new EmptyMaterials());

        Assert.Single((await diagnosis.GetAsync(1)).Groups);

        // Catálogo novo só entra com deploy (processo novo): a leitura repetida não volta ao banco.
        db.FoundationalSkills.Add(new FoundationalSkill
        {
            Id = 2, Code = "fracoes", Name = "Frações", Group = "matematica",
            Description = "Operar com frações.", Order = 2,
        });
        await db.SaveChangesAsync();

        var skills = (await diagnosis.GetAsync(1)).Groups.SelectMany(g => g.Skills).ToList();
        Assert.Equal("porcentagem", Assert.Single(skills).Code);
    }
}
