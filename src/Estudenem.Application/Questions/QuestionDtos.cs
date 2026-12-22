namespace Estudenem.Application.Questions;

// ── Catálogo (filtros do banco de questões e do simulado) ──────────────────
public sealed record TopicDto(int Id, string Name, int QuestionCount);
public sealed record SubjectDto(int Id, string Name, List<TopicDto> Topics);
public sealed record AreaCatalogDto(int Id, string Code, string Name, int QuestionCount, List<SubjectDto> Subjects);
/// <summary>Edição do ENEM no banco e as línguas estrangeiras (questões 1 a 5) que ela tem.</summary>
public sealed record EditionDto(int Year, List<string> ForeignLanguages);
public sealed record QuestionCatalogDto(List<int> Years, List<EditionDto> Editions, List<AreaCatalogDto> Areas);

public sealed record AlternativeDto(char Letter, string Text);

/// <summary>Questão do banco de questões, com gabarito e metadados do INEP.</summary>
public sealed record QuestionBankItemDto(
    int Id,
    int Year,
    int Number,
    int Day,
    string AreaCode,
    string AreaName,
    int SubjectId,
    string Subject,
    int TopicId,
    string Topic,
    string? ForeignLanguage,
    int Skill,
    string SkillDescription,
    string Statement,
    List<AlternativeDto> Alternatives,
    char? CorrectOption,
    /// <summary>Parâmetro b convertido para a escala do ENEM (dificuldade do item).</summary>
    double? TriDifficulty,
    string? TriExclusionReason,
    /// <summary>Código do objeto de conhecimento na BNCC (ex.: MAT-PRO), que também é o endereço da aula.</summary>
    string? TopicCode = null
);

// ── Páginas públicas (sem login), indexáveis por buscadores ────────────────

/// <summary>Item da lista pública de questões de uma prova.</summary>
public sealed record PublicQuestionSummaryDto(
    string Slug,
    int Year,
    int Number,
    string? ForeignLanguage,
    string AreaCode,
    string AreaName,
    string Subject,
    string Topic,
    /// <summary>Começo do enunciado em texto simples.</summary>
    string Excerpt
);

/// <summary>Questão da página pública, com os endereços da anterior e da próxima na ordem do caderno.</summary>
public sealed record PublicQuestionDto(
    string Slug,
    QuestionBankItemDto Question,
    string? PreviousSlug,
    string? NextSlug
);
