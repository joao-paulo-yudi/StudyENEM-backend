using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>
/// Mapeamento de <see cref="FoundationalSkill"/> para a tabela <c>componente</c> e da matriz Q
/// (questão × habilidade fundamental) para a tabela de associação <c>questao_componente</c>.
/// </summary>
internal sealed class FoundationalSkillConfiguration : IEntityTypeConfiguration<FoundationalSkill>
{
    public void Configure(EntityTypeBuilder<FoundationalSkill> e)
    {
        e.ToTable("componente");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.Code).HasColumnName("codigo").HasMaxLength(20);
        e.Property(x => x.Name).HasColumnName("nome");
        e.Property(x => x.Group).HasColumnName("grupo").HasMaxLength(20);
        e.Property(x => x.Description).HasColumnName("descricao");
        e.Property(x => x.Order).HasColumnName("ordem");
        e.HasIndex(x => x.Code).IsUnique();

        e.HasMany(x => x.Questions).WithMany(q => q.FoundationalSkills).UsingEntity<Dictionary<string, object>>(
            "questao_componente",
            r => r.HasOne<Question>().WithMany().HasForeignKey("questao_id").OnDelete(DeleteBehavior.Cascade),
            l => l.HasOne<FoundationalSkill>().WithMany().HasForeignKey("componente_id").OnDelete(DeleteBehavior.Cascade),
            j =>
            {
                j.ToTable("questao_componente");
                j.HasKey("questao_id", "componente_id");
                j.HasIndex("componente_id");
            });
    }
}
