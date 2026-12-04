using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Subject"/> para a tabela <c>disciplina</c>.</summary>
internal sealed class SubjectConfiguration : IEntityTypeConfiguration<Subject>
{
    public void Configure(EntityTypeBuilder<Subject> e)
    {
        e.ToTable("disciplina");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.AreaId).HasColumnName("area_id");
        e.Property(x => x.Name).HasColumnName("nome");
        e.HasOne(x => x.Area).WithMany(a => a.Subjects).HasForeignKey(x => x.AreaId);
        e.HasIndex(x => new { x.AreaId, x.Name }).IsUnique();
    }
}
