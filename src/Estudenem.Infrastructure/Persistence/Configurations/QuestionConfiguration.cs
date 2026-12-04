using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Estudenem.Infrastructure.Persistence.Configurations;

/// <summary>Mapeamento de <see cref="Question"/> para a tabela <c>questao</c>.</summary>
internal sealed class QuestionConfiguration : IEntityTypeConfiguration<Question>
{
    public void Configure(EntityTypeBuilder<Question> e)
    {
        e.ToTable("questao");
        e.Property(x => x.Id).HasColumnName("id");
        e.Property(x => x.AreaId).HasColumnName("area_id");
        e.Property(x => x.SubjectId).HasColumnName("disciplina_id");
        e.Property(x => x.TopicId).HasColumnName("conteudo_id");
        e.Property(x => x.SkillId).HasColumnName("habilidade_id");
        e.Property(x => x.Year).HasColumnName("ano");
        e.Property(x => x.Number).HasColumnName("numero");
        e.Property(x => x.Day).HasColumnName("dia");
        e.Property(x => x.ForeignLanguage).HasColumnName("lingua_estrangeira");
        e.Property(x => x.InepItemCode).HasColumnName("codigo_item_inep");
        e.Property(x => x.Statement).HasColumnName("enunciado");
        e.Property(x => x.CorrectOption).HasColumnName("gabarito");
        e.Property(x => x.TriA).HasColumnName("tri_a");
        e.Property(x => x.TriB).HasColumnName("tri_b");
        e.Property(x => x.TriC).HasColumnName("tri_c");
        e.Property(x => x.TriExclusionReason).HasColumnName("motivo_exclusao_tri");
        e.Property(x => x.ClassificationMethod).HasColumnName("metodo_classificacao");
        e.HasOne(x => x.Area).WithMany().HasForeignKey(x => x.AreaId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne(x => x.Subject).WithMany().HasForeignKey(x => x.SubjectId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne(x => x.Topic).WithMany().HasForeignKey(x => x.TopicId).OnDelete(DeleteBehavior.Restrict);
        e.HasOne(x => x.Skill).WithMany().HasForeignKey(x => x.SkillId).OnDelete(DeleteBehavior.Restrict);
        // Uma questão por número, ano e língua estrangeira (NULLS NOT DISTINCT: PostgreSQL 15+).
        e.HasIndex(x => new { x.Year, x.Number, x.ForeignLanguage }).IsUnique().AreNullsDistinct(false);
    }
}
