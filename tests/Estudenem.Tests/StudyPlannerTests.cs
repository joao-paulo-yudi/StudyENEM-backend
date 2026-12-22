using Estudenem.Application.StudyPlans;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.StudyPlans;

namespace Estudenem.Tests;

public class StudyPlannerTests
{
    private static TopicPerformance Topic(int id, string name, string subject, string area, int total, int correct) =>
        new(id, name, 0, subject, area, total, correct,
            PerformanceCalculator.Percentage(correct, total),
            PerformanceCalculator.DifficultyIndex(correct, total),
            null);

    /// <summary>Oito conteúdos difíceis de quatro áreas, como chegam do cálculo de desempenho.</summary>
    private static List<TopicPerformance> Difficult() =>
        [
            Topic(1, "Estatística", "Matemática", "MT", 10, 0),
            Topic(2, "Funções", "Matemática", "MT", 10, 1),
            Topic(3, "Genética", "Biologia", "CN", 10, 2),
            Topic(4, "Citologia", "Biologia", "CN", 10, 3),
            Topic(5, "Brasil República", "História", "CH", 10, 4),
            Topic(6, "Brasil Colônia", "História", "CH", 10, 5),
            Topic(7, "Gêneros textuais", "Língua Portuguesa", "LC", 10, 6),
            Topic(8, "Variação linguística", "Língua Portuguesa", "LC", 10, 7),
        ];

    [Fact]
    public void ItensSeguemAOrdemRecebidaENumeramOsPassos()
    {
        var items = StudyPlanner.BuildItems(Difficult());

        Assert.Equal(Enumerable.Range(1, 8), items.Select(i => i.Step));
        Assert.Equal("Estatística", items[0].Topic);
    }

    [Fact]
    public void EsforcoCresceComOIndiceDeDificuldade()
    {
        var items = StudyPlanner.BuildItems(Difficult());

        Assert.True(items[0].EstimatedMinutes > items[^1].EstimatedMinutes);
        Assert.Equal(75, StudyPlanner.EstimatedMinutes(1.0));
        Assert.Equal(30, StudyPlanner.EstimatedMinutes(0.0));
        Assert.Equal(15, StudyPlanner.RecommendedQuestions(0.6));
        Assert.Equal(10, StudyPlanner.RecommendedQuestions(0.4));
        Assert.Equal(5, StudyPlanner.RecommendedQuestions(0.3));
    }

    [Fact]
    public void ItensDoResumoNaoTrazemFontesDeEstudo()
    {
        Assert.All(StudyPlanner.BuildItems(Difficult()), item => Assert.Empty(StudyPlanItemDto.From(item).Resources));
    }

    [Theory]
    [InlineData(1.0, "alta")]
    [InlineData(0.6, "alta")]
    [InlineData(0.5, "média")]
    [InlineData(0.4, "média")]
    [InlineData(0.39, "baixa")]
    public void PrioridadeSegueAsFaixasDoIndiceDeDificuldade(double index, string expected) =>
        Assert.Equal(expected, StudyPriorityExtensions.FromDifficulty(index).ToLabel());

    [Fact]
    public void TarefasDoCronogramaUsamOsRotulosDaApi()
    {
        var days = StudyPlanner.BuildSchedule(StudyPlanner.BuildItems(Difficult())).Select(StudyPlanDayDto.From).ToList();

        Assert.All(days.Where(d => d.Day != "Domingo").SelectMany(d => d.Tasks), t => Assert.Equal("treinar", t.Action));
        Assert.All(days.SelectMany(d => d.Tasks), t => Assert.Null(t.FoundationalSkillId));
        Assert.Equal(["simulado", "revisar"], days[^1].Tasks.Select(t => t.Action));
    }

    [Fact]
    public void CronogramaNaoRepeteAMesmaAreaNoMesmoDia()
    {
        var schedule = StudyPlanner.BuildSchedule(StudyPlanner.BuildItems(Difficult()));

        foreach (var day in schedule.Where(d => d.Day != "Domingo"))
        {
            var areas = day.Tasks.Select(t => t.AreaCode).ToList();
            Assert.Equal(areas.Count, areas.Distinct().Count());
        }
    }

    [Fact]
    public void CronogramaFechaComSimuladoERevisaoNoDomingo()
    {
        var schedule = StudyPlanner.BuildSchedule(StudyPlanner.BuildItems(Difficult()));

        var sunday = schedule[^1];
        Assert.Equal("Domingo", sunday.Day);
        Assert.All(sunday.Tasks, task => Assert.Null(task.TopicId));
        Assert.Equal(sunday.Tasks.Sum(t => t.Minutes), sunday.TotalMinutes);
    }

    [Fact]
    public void ConteudosMaisCriticosEntramPrimeiroNoCronograma()
    {
        // Doze conteúdos de uma área só não cabem na semana: a distribuição para na carga diária.
        var many = Enumerable.Range(1, 12)
            .Select(i => Topic(i, $"Conteúdo {i}", "Matemática", "MT", 10, i - 1))
            .ToList();

        var scheduled = StudyPlanner.BuildSchedule(StudyPlanner.BuildItems(many))
            .SelectMany(d => d.Tasks)
            .Where(t => t.TopicId is not null)
            .Select(t => t.TopicId)
            .ToList();

        Assert.NotEmpty(scheduled);
        Assert.All(scheduled, id => Assert.True(id <= scheduled.Count));
    }

    [Fact]
    public void SemHistoricoOCronogramaFicaVazio()
    {
        Assert.Empty(StudyPlanner.BuildSchedule([]));
    }

    [Fact]
    public void ComDominioEstimadoAOrdemSegueANecessidade()
    {
        var topics = Difficult();
        // O domínio estimado inverte a ordem do índice: o conteúdo 8 é o de menor domínio.
        var mastery = topics.ToDictionary(t => t.TopicId, t => new MasteryEstimate(t.TopicId / 10.0, 10, null));

        var items = StudyPlanner.BuildItems(topics, mastery);

        Assert.Equal(1, items[0].TopicId);
        Assert.Equal(10, items[0].EstimatedMastery);
        Assert.Equal("alta", items[0].Priority.ToLabel());
        Assert.Equal("média", items.Single(i => i.TopicId == 5).Priority.ToLabel());
        Assert.Contains("domínio estimado 10%", items[0].Reason);
    }

    [Theory]
    [InlineData(0.1, "alta")]
    [InlineData(0.39, "alta")]
    [InlineData(0.4, "média")]
    [InlineData(0.69, "média")]
    [InlineData(0.7, "baixa")]
    public void PrioridadeSegueAsFaixasDoDominio(double mastery, string expected) =>
        Assert.Equal(expected, StudyPriorityExtensions.FromMastery(mastery).ToLabel());

    [Fact]
    public void PoucasRespostasSaoSinalizadas()
    {
        var items = StudyPlanner.BuildItems([Topic(1, "X", "Física", "CN", 1, 0)],
            new Dictionary<int, MasteryEstimate> { [1] = new(0.2, 1, null) });

        Assert.True(items[0].InsufficientEvidence);
        Assert.Contains("poucas respostas", items[0].Reason);
    }

    [Fact]
    public void PoucasRespostasNaoChegamAPrioridadeAlta()
    {
        // 1 erro em 1 questão (domínio 22%, poucas respostas) e 12 erros em 12 (domínio 11%).
        var topics = new List<TopicPerformance> { Topic(1, "Um erro", "Física", "CN", 1, 0), Topic(2, "Doze erros", "Física", "CN", 12, 0) };
        var mastery = new Dictionary<int, MasteryEstimate> { [1] = new(0.22, 1, null), [2] = new(0.11, 12, null) };

        var items = StudyPlanner.BuildItems(topics, mastery);

        Assert.Equal([2, 1], items.Select(i => i.TopicId));
        Assert.Equal("alta", items[0].Priority.ToLabel());
        Assert.Equal("média", items[1].Priority.ToLabel());
    }

    [Fact]
    public void AltaPrioridadeVemAntesMesmoComMenosNecessidade()
    {
        // Domínio 35% com evidência suficiente (alta) vem antes de 20% com poucas respostas (média).
        var topics = new List<TopicPerformance> { Topic(1, "Pouca evidência", "Física", "CN", 2, 0), Topic(2, "Muita evidência", "Física", "CN", 10, 3) };
        var mastery = new Dictionary<int, MasteryEstimate> { [1] = new(0.2, 2, null), [2] = new(0.35, 10, null) };

        var items = StudyPlanner.BuildItems(topics, mastery);

        Assert.Equal([2, 1], items.Select(i => i.TopicId));
    }

    [Fact]
    public void HabilidadesFundamentaisEntramNoCronogramaEmDiasSeparados()
    {
        List<SkillFocus> skills = [new(1, "GRAFICO", "Leitura de gráficos"), new(2, "CALCULO", "Cálculos"), new(3, "MAPA", "Mapas")];

        var schedule = StudyPlanner.BuildSchedule(StudyPlanner.BuildItems(Difficult()), skills);
        var practice = schedule.SelectMany(d => d.Tasks.Where(t => t.Action == StudyTaskAction.Practice).Select(t => (d.Day, t))).ToList();

        Assert.Equal(StudyPlanner.MaxSkillsPerWeek, practice.Count);
        Assert.Equal(["Segunda", "Quinta"], practice.Select(p => p.Day));
        Assert.Equal("GRAFICO", practice[0].t.MaterialCode);
        Assert.Equal("praticar", StudyPlanDayDto.From(schedule[0]).Tasks.First(t => t.FoundationalSkillId == 1).Action);
    }

    [Fact]
    public void SemConteudosAsHabilidadesNaoMontamCronograma()
    {
        Assert.Empty(StudyPlanner.BuildSchedule([], [new(1, "GRAFICO", "Leitura de gráficos")]));
    }
}
