namespace Estudenem.Domain.Entities;

/// <summary>Componente curricular da BNCC dentro de uma área (tabela <c>disciplina</c>): Física, Língua Portuguesa…</summary>
public class Subject
{
    public int Id { get; set; }
    public int AreaId { get; set; }
    public Area Area { get; set; } = null!;
    public string Name { get; set; } = string.Empty;
    public ICollection<Topic> Topics { get; set; } = new List<Topic>();
}
