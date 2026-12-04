using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="User"/> para a tabela <c>usuario</c>.</summary>
internal sealed class UserConfiguration : IEntityTypeConfiguration<User>
{
    public void Configure(EntityTypeBuilder<User> e)
    {
        e.ToTable("usuario");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.Name).HasColumnName("nome");
        e.Property(x => x.Email).HasColumnName("email");
        e.Property(x => x.PasswordHash).HasColumnName("senha_hash");
        e.Property(x => x.PasswordSalt).HasColumnName("senha_salt");
        e.Property(x => x.GoogleId).HasColumnName("google_id");
        e.Property(x => x.CreatedAt).HasColumnName("data_cadastro");
        e.Property(x => x.TermsVersion).HasColumnName("versao_termos").HasMaxLength(20);
        e.Property(x => x.TermsAcceptedAt).HasColumnName("data_aceite_termos");
        e.Property(x => x.AgeGroup).HasColumnName("faixa_etaria").HasMaxLength(12);
        e.Property(x => x.GuardianConsent).HasColumnName("consentimento_responsavel");
        e.HasIndex(x => x.Email).IsUnique();
        // No PostgreSQL um índice único ignora os NULLs: contas sem Google não conflitam.
        e.HasIndex(x => x.GoogleId).IsUnique();
    }
}
