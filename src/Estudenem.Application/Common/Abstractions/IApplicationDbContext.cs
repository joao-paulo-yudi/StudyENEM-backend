using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.Common.Abstractions;

/// <summary>
/// Acesso aos dados usado pelos casos de uso. A implementação (EF Core + PostgreSQL) fica em
/// Estudenem.Infrastructure; a aplicação conhece só os conjuntos de entidades e a gravação.
/// </summary>
public interface IApplicationDbContext
{
    DbSet<User> Users { get; }
    DbSet<Area> Areas { get; }
    DbSet<Subject> Subjects { get; }
    DbSet<Topic> Topics { get; }
    DbSet<Skill> Skills { get; }
    DbSet<Question> Questions { get; }
    DbSet<Alternative> Alternatives { get; }
    DbSet<Attempt> Attempts { get; }
    DbSet<AttemptAnswer> AttemptAnswers { get; }
    DbSet<AttemptResult> AttemptResults { get; }
    DbSet<TriScale> TriScales { get; }
    DbSet<StudyResource> StudyResources { get; }
    DbSet<FoundationalSkill> FoundationalSkills { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
}
