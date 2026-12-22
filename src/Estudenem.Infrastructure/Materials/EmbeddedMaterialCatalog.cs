using System.Reflection;
using System.Text;
using Estudenem.Application.Materials;

namespace Estudenem.Infrastructure.Materials;

/// <summary>
/// Catálogo dos materiais de estudo da plataforma: arquivos Markdown em Materials/Conteudo, embutidos no assembly.
/// Cada arquivo começa com um cabeçalho entre linhas <c>---</c>, no formato <c>chave: valor</c>:
/// <code>
/// ---
/// codigo: MAT-PRO
/// titulo: Razão, proporção e regra de três
/// tipo: conteudo            (ou habilidade)
/// area: MT
/// componente: Matemática
/// unidade: Números
/// bncc: EM13MAT314, EM13MAT103
/// tempo: 35
/// ordem: 13
/// resumo: Uma frase sobre o que se aprende.
/// ---
/// </code>
/// O código liga o material ao objeto de conhecimento (<c>conteudo.codigo</c>) ou à habilidade fundamental
/// (<c>componente.codigo</c>). Os arquivos são lidos uma vez, na primeira consulta.
/// </summary>
public sealed class EmbeddedMaterialCatalog : IMaterialCatalog
{
    private const string ResourceMarker = ".Materials.Conteudo.";
    private readonly Lazy<Dictionary<string, MaterialDto>> materials;

    public EmbeddedMaterialCatalog() : this(typeof(EmbeddedMaterialCatalog).Assembly) { }

    public EmbeddedMaterialCatalog(Assembly assembly) =>
        materials = new Lazy<Dictionary<string, MaterialDto>>(() => Load(assembly));

    public IReadOnlyList<MaterialSummaryDto> All => materials.Value.Values.Select(m => m.Info).ToList();

    public MaterialDto? Find(string code) => materials.Value.GetValueOrDefault(code.Trim().ToUpperInvariant());

    public MaterialSummaryDto? Summary(string? code) => code is null ? null : Find(code)?.Info;

    private static Dictionary<string, MaterialDto> Load(Assembly assembly)
    {
        var loaded = new List<(int Order, MaterialDto Material)>();
        foreach (var name in assembly.GetManifestResourceNames().Where(n => n.Contains(ResourceMarker) && n.EndsWith(".md")))
        {
            using var stream = assembly.GetManifestResourceStream(name)!;
            using var reader = new StreamReader(stream, Encoding.UTF8);
            loaded.Add(Parse(reader.ReadToEnd(), name));
        }
        return loaded
            .OrderBy(m => m.Order)
            .ThenBy(m => m.Material.Info.Code, StringComparer.Ordinal)
            .ToDictionary(m => m.Material.Info.Code, m => m.Material, StringComparer.OrdinalIgnoreCase);
    }

    /// <summary>Separa o cabeçalho do texto. Falha com o nome do arquivo se faltar um campo obrigatório.</summary>
    public static (int Order, MaterialDto Material) Parse(string text, string source)
    {
        text = text.Replace("\r\n", "\n").TrimStart('\uFEFF');
        if (!text.StartsWith("---\n"))
            throw new InvalidDataException($"Material sem cabeçalho: {source}");
        int end = text.IndexOf("\n---", 4, StringComparison.Ordinal);
        if (end < 0) throw new InvalidDataException($"Cabeçalho do material não fechado: {source}");

        var header = text[4..end].Split('\n')
            .Select(line => line.Split(':', 2))
            .Where(parts => parts.Length == 2)
            .ToDictionary(parts => parts[0].Trim(), parts => parts[1].Trim());
        string body = text[(end + 4)..].TrimStart('-').Trim('\n');

        string Required(string key) => header.TryGetValue(key, out var v) && v.Length > 0
            ? v : throw new InvalidDataException($"Material sem o campo '{key}': {source}");
        string? Optional(string key) => header.TryGetValue(key, out var v) && v.Length > 0 ? v : null;

        var info = new MaterialSummaryDto(
            Required("codigo").ToUpperInvariant(),
            Required("titulo"),
            Required("tipo"),
            Optional("area"),
            Optional("componente"),
            Optional("unidade"),
            Optional("bncc"),
            int.TryParse(Optional("tempo"), out int minutes) ? minutes : 30,
            Required("resumo"));
        int order = int.TryParse(Optional("ordem"), out int o) ? o : int.MaxValue;
        return (order, new MaterialDto(info, body));
    }
}
