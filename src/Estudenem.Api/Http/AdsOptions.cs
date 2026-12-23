using System.ComponentModel.DataAnnotations;
using System.Text.RegularExpressions;

namespace Estudenem.Api.Http;

/// <summary>
/// Anúncios do Google AdSense (opcionais, seção "Ads"). Sem <c>Ads__PublisherId</c> nenhum anúncio é
/// exibido e <c>/ads.txt</c> responde 404: o ambiente acadêmico e o de desenvolvimento ficam sem anúncios.
/// </summary>
/// <remarks>
/// Cada bloco de anúncio criado no painel do AdSense tem um ID numérico, configurado por tela em
/// <c>Ads__Slots__&lt;tela&gt;</c> (inicio, questoes, questao, materiais, material, home, resultado, desempenho,
/// plano) ou, para todas as telas, em <c>Ads__Slots__padrao</c>. Sem nenhum ID, nenhum anúncio aparece.
/// </remarks>
public sealed partial class AdsOptions : IValidatableObject
{
    public const string Section = "Ads";

    /// <summary>ID de editor do AdSense, com ou sem o prefixo "ca-" (ex.: ca-pub-1234567890123456).</summary>
    public string PublisherId { get; set; } = string.Empty;

    /// <summary>ID do bloco de anúncio de cada tela.</summary>
    public Dictionary<string, string> Slots { get; set; } = new(StringComparer.OrdinalIgnoreCase);

    public bool Enabled => !string.IsNullOrWhiteSpace(PublisherId);

    /// <summary>Conta do editor como aparece no ads.txt: "pub-…".</summary>
    public string PublisherAccount
    {
        get
        {
            var id = PublisherId.Trim();
            return id.StartsWith("ca-", StringComparison.OrdinalIgnoreCase) ? id[3..] : id;
        }
    }

    /// <summary>Cliente de anúncios como o script do AdSense espera: "ca-pub-…".</summary>
    public string AdClient => "ca-" + PublisherAccount;

    /// <summary>Linha do ads.txt que autoriza o Google a vender os espaços (o último campo é o ID fixo do Google).</summary>
    public string AdsTxt => $"google.com, {PublisherAccount}, DIRECT, f08c47fec0942fa0\n";

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (!Enabled) yield break;
        if (!PublisherPattern().IsMatch(PublisherAccount))
            yield return new ValidationResult(
                "Ads:PublisherId precisa ter o formato ca-pub-0000000000000000 (veja Conta > Informações da conta no AdSense).",
                [nameof(PublisherId)]);
        foreach (var (screen, slot) in Slots)
        {
            if (!SlotPattern().IsMatch(slot))
                yield return new ValidationResult($"Ads:Slots:{screen} precisa ser o ID numérico do bloco de anúncio.", [nameof(Slots)]);
        }
    }

    [GeneratedRegex(@"^pub-\d{10,20}$")]
    private static partial Regex PublisherPattern();

    [GeneratedRegex(@"^\d{5,20}$")]
    private static partial Regex SlotPattern();
}
