namespace Estudenem.Domain.Common;

/// <summary>Tipos de fonte de estudo, gravados na coluna <c>recurso.tipo</c>.</summary>
public static class ResourceKinds
{
    public const string Video = "video";
    public const string Exercise = "exercicio";
    public const string Material = "material";

    /// <summary>Ordem em que os tipos aparecem na tela.</summary>
    public static readonly IReadOnlyList<string> DisplayOrder = [Video, Exercise, Material];
}
