using Estudenem.Application.Common.Exceptions;

namespace Estudenem.Application.Materials;

/// <summary>Consulta dos materiais de estudo da plataforma (públicos, sem login).</summary>
public sealed class MaterialService(IMaterialCatalog catalog)
{
    private static readonly string[] AreaOrder = ["LC", "CH", "CN", "MT"];

    /// <summary>Índice: primeiro as habilidades fundamentais, depois os conteúdos na ordem das áreas do ENEM.</summary>
    public IReadOnlyList<MaterialSummaryDto> List() =>
        catalog.All
            .OrderBy(m => m.Kind == MaterialKinds.Skill ? 0 : 1)
            .ThenBy(m => m.AreaCode is null ? -1 : Array.IndexOf(AreaOrder, m.AreaCode))
            .ToList();

    public MaterialDto Get(string code) =>
        catalog.Find(code) ?? throw new NotFoundException("Material não encontrado.");
}
