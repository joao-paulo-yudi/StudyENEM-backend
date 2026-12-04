using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Alternative"/> para a tabela <c>alternativa</c>.</summary>
internal sealed class AlternativeConfiguration : IEntityTypeConfiguration<Alternative>
{
    public void Configure(EntityTypeBuilder<Alternative> e)
    {
        e.ToTable("alternativa");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.QuestionId).HasColumnName("questao_id");
        e.Property(x => x.Letter).HasColumnName("letra");
        e.Property(x => x.Text).HasColumnName("texto");
        e.HasOne(x => x.Question).WithMany(q => q.Alternatives).HasForeignKey(x => x.QuestionId);
        e.HasIndex(x => new { x.QuestionId, x.Letter }).IsUnique();
    }
}
