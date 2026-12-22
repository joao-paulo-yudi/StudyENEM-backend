namespace Estudenem.Domain.Entities;

/// <summary>
/// Objeto de conhecimento de um componente curricular (tabela <c>conteudo</c>), na taxonomia da BNCC
/// (Base Nacional Comum Curricular, etapa do Ensino Médio).
/// </summary>
public class Topic
{
    public int Id { get; set; }
    public int SubjectId { get; set; }
    public Subject Subject { get; set; } = null!;
    public string Name { get; set; } = string.Empty;

    /// <summary>Código estável do objeto (ex.: MAT-PRO), que liga o conteúdo ao material de estudo da plataforma.</summary>
    public string? Code { get; set; }

    /// <summary>
    /// Agrupamento da BNCC: unidade temática (Matemática e Ciências da Natureza), campo de atuação social
    /// (Língua Portuguesa) ou categoria (Ciências Humanas e Sociais Aplicadas).
    /// </summary>
    public string? ThematicUnit { get; set; }

    /// <summary>Códigos das habilidades da BNCC mobilizadas pelo objeto, separados por vírgula (ex.: "EM13MAT314, EM13MAT103").</summary>
    public string? BnccSkills { get; set; }

    /// <summary>O que o estudante precisa saber fazer nesse objeto, em uma frase.</summary>
    public string? Summary { get; set; }
}
