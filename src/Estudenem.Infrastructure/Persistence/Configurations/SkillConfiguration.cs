using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Skill"/> para a tabela <c>habilidade</c>.</summary>
internal sealed class SkillConfiguration : IEntityTypeConfiguration<Skill>
{
    public void Configure(EntityTypeBuilder<Skill> e)
    {
        e.ToTable("habilidade");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.AreaId).HasColumnName("area_id");
        e.Property(x => x.Code).HasColumnName("codigo");
        e.Property(x => x.Competency).HasColumnName("competencia");
        e.Property(x => x.Description).HasColumnName("descricao");
        e.HasOne(x => x.Area).WithMany().HasForeignKey(x => x.AreaId);
        e.HasIndex(x => new { x.AreaId, x.Code }).IsUnique();
    }
}
