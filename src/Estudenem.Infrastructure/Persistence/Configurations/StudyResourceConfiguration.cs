using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="StudyResource"/> para a tabela <c>recurso</c>.</summary>
internal sealed class StudyResourceConfiguration : IEntityTypeConfiguration<StudyResource>
{
    public void Configure(EntityTypeBuilder<StudyResource> e)
    {
        e.ToTable("recurso");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.SubjectId).HasColumnName("disciplina_id");
        e.Property(x => x.TopicId).HasColumnName("conteudo_id");
        e.Property(x => x.Kind).HasColumnName("tipo").HasMaxLength(20);
        e.Property(x => x.Title).HasColumnName("titulo");
        e.Property(x => x.Provider).HasColumnName("fonte");
        e.Property(x => x.UrlTemplate).HasColumnName("url_modelo");
        e.Property(x => x.Description).HasColumnName("descricao");
        e.Property(x => x.Order).HasColumnName("ordem");
        e.HasOne(x => x.Subject).WithMany().HasForeignKey(x => x.SubjectId).OnDelete(DeleteBehavior.Cascade);
        e.HasOne(x => x.Topic).WithMany().HasForeignKey(x => x.TopicId).OnDelete(DeleteBehavior.Cascade);
        e.HasIndex(x => new { x.SubjectId, x.TopicId, x.Kind });
        // A mesma fonte não se repete para a mesma disciplina/conteúdo.
        e.HasIndex(x => new { x.SubjectId, x.TopicId, x.UrlTemplate }).IsUnique().AreNullsDistinct(false);
    }
}
