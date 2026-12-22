namespace Estudenem.Application.Materials;

/// <summary>
/// Materiais de estudo próprios da plataforma: uma aula por objeto de conhecimento da BNCC e por habilidade
/// fundamental. A implementação lê arquivos Markdown versionados no repositório (Estudenem.Infrastructure/Materials).
/// </summary>
public interface IMaterialCatalog
{
    IReadOnlyList<MaterialSummaryDto> All { get; }
    MaterialDto? Find(string code);
    MaterialSummaryDto? Summary(string? code);
}
