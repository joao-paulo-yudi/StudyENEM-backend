using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Area"/> para a tabela <c>area</c>.</summary>
internal sealed class AreaConfiguration : IEntityTypeConfiguration<Area>
{
    public void Configure(EntityTypeBuilder<Area> e)
    {
        e.ToTable("area");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.Code).HasColumnName("sigla").HasMaxLength(2);
        e.Property(x => x.Name).HasColumnName("nome");
        e.Property(x => x.Order).HasColumnName("ordem");
        e.HasIndex(x => x.Code).IsUnique();
    }
}
