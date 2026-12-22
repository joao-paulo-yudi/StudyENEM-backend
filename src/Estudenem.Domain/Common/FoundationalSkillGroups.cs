namespace Estudenem.Domain.Common;

/// <summary>Grupos de habilidades fundamentais, gravados na coluna <c>componente.grupo</c>.</summary>
public static class FoundationalSkillGroups
{
    public const string Reading = "leitura";
    public const string Math = "matematica";
    public const string Reasoning = "raciocinio";
    /// <summary>Eixos cognitivos comuns às quatro áreas na Matriz de Referência do ENEM.</summary>
    public const string CognitiveAxis = "eixo";

    public static readonly IReadOnlyList<string> DisplayOrder = [Reading, Math, Reasoning, CognitiveAxis];

    public static string Label(string group) => group switch
    {
        Reading => "Leitura e representações",
        Math => "Matemática básica",
        Reasoning => "Raciocínio e argumentação",
        CognitiveAxis => "Eixos cognitivos do ENEM",
        _ => group,
    };
}
