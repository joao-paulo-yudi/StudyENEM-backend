using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Topic"/> para a tabela <c>conteudo</c>.</summary>
internal sealed class TopicConfiguration : IEntityTypeConfiguration<Topic>
{
    public void Configure(EntityTypeBuilder<Topic> e)
    {
        e.ToTable("conteudo");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.SubjectId).HasColumnName("disciplina_id");
        e.Property(x => x.Name).HasColumnName("nome");
        e.Property(x => x.Code).HasColumnName("codigo").HasMaxLength(20);
        e.Property(x => x.ThematicUnit).HasColumnName("unidade_tematica");
        e.Property(x => x.BnccSkills).HasColumnName("habilidades_bncc");
        e.Property(x => x.Summary).HasColumnName("resumo");
        e.HasOne(x => x.Subject).WithMany(s => s.Topics).HasForeignKey(x => x.SubjectId);
        e.HasIndex(x => new { x.SubjectId, x.Name }).IsUnique();
        e.HasIndex(x => x.Code).IsUnique();
    }
}
