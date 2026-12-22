namespace Estudenem.Domain.Entities;

/// <summary>
/// Habilidade fundamental (tabela <c>componente</c>): um componente cognitivo que a questão exige além do
/// conteúdo, como ler um gráfico, interpretar um texto extenso ou fazer contas com proporção. As questões se
/// ligam às habilidades pela tabela <c>questao_componente</c>, que é a matriz Q (Tatsuoka, 1983) do diagnóstico.
/// Os eixos cognitivos da Matriz de Referência do ENEM entram aqui como um grupo próprio.
/// </summary>
public class FoundationalSkill
{
    public int Id { get; set; }
    /// <summary>Código estável (ex.: GRAFICO, EIXO-SP), que liga a habilidade ao material de estudo.</summary>
    public string Code { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    /// <summary>Grupo: "leitura", "matematica", "raciocinio" ou "eixo" (ver <see cref="Common.FoundationalSkillGroups"/>).</summary>
    public string Group { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }

    public ICollection<Question> Questions { get; set; } = new List<Question>();
}
