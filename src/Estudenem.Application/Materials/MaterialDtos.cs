namespace Estudenem.Application.Materials;

/// <summary>Tipos de material de estudo da plataforma.</summary>
public static class MaterialKinds
{
    /// <summary>Aula de um objeto de conhecimento da BNCC (o código é o do conteúdo, ex.: MAT-PRO).</summary>
    public const string Topic = "conteudo";
    /// <summary>Aula de uma habilidade fundamental (o código é o da habilidade, ex.: GRAFICO).</summary>
    public const string Skill = "habilidade";
}

/// <summary>Ficha de um material de estudo, sem o texto.</summary>
/// <param name="Minutes">Tempo estimado de leitura e prática.</param>
public sealed record MaterialSummaryDto(
    string Code,
    string Title,
    string Kind,
    string? AreaCode,
    string? Subject,
    string? Unit,
    string? Bncc,
    int Minutes,
    string Summary);

/// <summary>Material completo, com o texto em Markdown.</summary>
public sealed record MaterialDto(MaterialSummaryDto Info, string Markdown);

/// <summary>Atalho para o material de um conteúdo ou de uma habilidade, usado no plano de estudos.</summary>
public sealed record MaterialLinkDto(string Code, string Title, int Minutes)
{
    public static MaterialLinkDto? From(MaterialSummaryDto? m) => m is null ? null : new(m.Code, m.Title, m.Minutes);
}
