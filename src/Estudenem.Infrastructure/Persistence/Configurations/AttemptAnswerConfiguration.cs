using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="AttemptAnswer"/> para a tabela <c>resposta</c>.</summary>
internal sealed class AttemptAnswerConfiguration : IEntityTypeConfiguration<AttemptAnswer>
{
    public void Configure(EntityTypeBuilder<AttemptAnswer> e)
    {
        e.ToTable("resposta");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.AttemptId).HasColumnName("simulado_id");
        e.Property(x => x.QuestionId).HasColumnName("questao_id");
        e.Property(x => x.Order).HasColumnName("ordem");
        e.Property(x => x.SelectedOption).HasColumnName("alternativa_selecionada");
        e.Property(x => x.IsCorrect).HasColumnName("correta");
        e.Property(x => x.TimeSpentSeconds).HasColumnName("tempo_resposta_segundos");
        e.HasOne(x => x.Attempt).WithMany(a => a.Answers).HasForeignKey(x => x.AttemptId);
        e.HasOne(x => x.Question).WithMany(q => q.Answers).HasForeignKey(x => x.QuestionId).OnDelete(DeleteBehavior.Restrict);
    }
}
