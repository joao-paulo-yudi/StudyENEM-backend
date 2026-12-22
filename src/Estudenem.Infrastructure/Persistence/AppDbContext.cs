using Estudenem.Application.Common.Abstractions;
using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Infrastructure.Persistence;

/// <summary>
/// Contexto do banco. As classes seguem a nomenclatura em inglês do código, mas as
/// tabelas e colunas são mapeadas com os nomes do Diagrama Entidade-Relacionamento
/// do relatório (usuario, simulado, resposta, questao, alternativa, resultado,
/// area, disciplina, conteudo), acrescido de habilidade, escala_tri, recurso e da matriz Q (componente e questao_componente).
/// O mapeamento de cada entidade está em Persistence/Configurations; o esquema e o banco
/// de questões são criados pelas migrations em Persistence/Migrations.
/// </summary>
public sealed class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options), IApplicationDbContext
{
    public DbSet<User> Users => Set<User>();
    public DbSet<Area> Areas => Set<Area>();
    public DbSet<Subject> Subjects => Set<Subject>();
    public DbSet<Topic> Topics => Set<Topic>();
    public DbSet<Skill> Skills => Set<Skill>();
    public DbSet<Question> Questions => Set<Question>();
    public DbSet<Alternative> Alternatives => Set<Alternative>();
    public DbSet<Attempt> Attempts => Set<Attempt>();
    public DbSet<AttemptAnswer> AttemptAnswers => Set<AttemptAnswer>();
    public DbSet<AttemptResult> AttemptResults => Set<AttemptResult>();
    public DbSet<TriScale> TriScales => Set<TriScale>();
    public DbSet<StudyResource> StudyResources => Set<StudyResource>();
    public DbSet<FoundationalSkill> FoundationalSkills => Set<FoundationalSkill>();

    protected override void OnModelCreating(ModelBuilder modelBuilder) =>
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(AppDbContext).Assembly);
}
