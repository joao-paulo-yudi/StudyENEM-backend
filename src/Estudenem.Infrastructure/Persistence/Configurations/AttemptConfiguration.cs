using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Attempt"/> para a tabela <c>simulado</c>.</summary>
internal sealed class AttemptConfiguration : IEntityTypeConfiguration<Attempt>
{
    public void Configure(EntityTypeBuilder<Attempt> e)
    {
        e.ToTable("simulado");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.UserId).HasColumnName("usuario_id");
        e.Property(x => x.Mode).HasColumnName("tipo");
        e.Property(x => x.AreaId).HasColumnName("area_id");
        e.Property(x => x.TopicId).HasColumnName("conteudo_id");
        e.Property(x => x.FoundationalSkillId).HasColumnName("componente_id");
        e.Property(x => x.ForeignLanguage).HasColumnName("lingua_estrangeira");
        e.Property(x => x.StartedAt).HasColumnName("data_inicio");
        e.Property(x => x.FinishedAt).HasColumnName("data_fim");
        e.Property(x => x.TimeLimitSeconds).HasColumnName("tempo_limite_segundos");
        e.Property(x => x.TimeTakenSeconds).HasColumnName("tempo_total_segundos");
        e.HasOne(x => x.User).WithMany(u => u.Attempts).HasForeignKey(x => x.UserId);
        e.HasOne(x => x.Area).WithMany().HasForeignKey(x => x.AreaId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne(x => x.Topic).WithMany().HasForeignKey(x => x.TopicId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne(x => x.FoundationalSkill).WithMany().HasForeignKey(x => x.FoundationalSkillId).OnDelete(DeleteBehavior.Restrict);
    }
}
