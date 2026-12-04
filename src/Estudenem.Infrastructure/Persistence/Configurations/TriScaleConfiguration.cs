using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="TriScale"/> para a tabela <c>escala_tri</c>.</summary>
internal sealed class TriScaleConfiguration : IEntityTypeConfiguration<TriScale>
{
    public void Configure(EntityTypeBuilder<TriScale> e)
    {
        e.ToTable("escala_tri");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.AreaId).HasColumnName("area_id");
        e.Property(x => x.Year).HasColumnName("ano");
        e.Property(x => x.Intercept).HasColumnName("intercepto");
        e.Property(x => x.Slope).HasColumnName("inclinacao");
        e.Property(x => x.CalibrationSampleSize).HasColumnName("calibracao_participantes");
        e.Property(x => x.CalibrationRmse).HasColumnName("calibracao_rmse");
        e.Property(x => x.CalibrationMaxError).HasColumnName("calibracao_erro_maximo");
        e.HasOne(x => x.Area).WithMany().HasForeignKey(x => x.AreaId);
        e.HasIndex(x => new { x.AreaId, x.Year }).IsUnique();
    }
}
