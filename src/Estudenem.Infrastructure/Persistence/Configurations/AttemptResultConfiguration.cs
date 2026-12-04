using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="AttemptResult"/> para a tabela <c>resultado</c>.</summary>
internal sealed class AttemptResultConfiguration : IEntityTypeConfiguration<AttemptResult>
{
    public void Configure(EntityTypeBuilder<AttemptResult> e)
    {
        e.ToTable("resultado");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.AttemptId).HasColumnName("simulado_id");
        e.Property(x => x.AreaId).HasColumnName("area_id");
        e.Property(x => x.TotalQuestions).HasColumnName("total_questoes");
        e.Property(x => x.TotalCorrect).HasColumnName("total_acertos");
        e.Property(x => x.Percentage).HasColumnName("percentual_acerto");
        e.Property(x => x.TriScore).HasColumnName("nota_tri");
        e.Property(x => x.TriStandardError).HasColumnName("erro_padrao_tri");
        e.Property(x => x.TriItems).HasColumnName("itens_tri");
        e.Property(x => x.AverageTimeSeconds).HasColumnName("tempo_medio_segundos");
        e.HasOne(x => x.Attempt).WithMany(a => a.Results).HasForeignKey(x => x.AttemptId);
        e.HasOne(x => x.Area).WithMany().HasForeignKey(x => x.AreaId).OnDelete(DeleteBehavior.Restrict);
    }
}
