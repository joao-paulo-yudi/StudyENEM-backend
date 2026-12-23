using Estudenem.Api.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace Estudenem.Api.Controllers;

/// <summary>Configuração pública do site lida pelo frontend na abertura (hoje, só os anúncios).</summary>
[ApiController]
[Route("api/config")]
[Produces("application/json")]
public sealed class SiteConfigController(IOptions<AdsOptions> ads) : ControllerBase
{
    /// <summary>Anúncios habilitados e o ID do bloco de cada tela; <c>ads</c> é nulo quando não há anúncios.</summary>
    [HttpGet]
    public ActionResult<SiteConfigDto> Get()
    {
        var o = ads.Value;
        return new SiteConfigDto(o.Enabled ? new AdsConfigDto(o.AdClient, o.Slots) : null);
    }
}

public sealed record SiteConfigDto(AdsConfigDto? Ads);

/// <param name="Client">Cliente de anúncios do AdSense ("ca-pub-…").</param>
/// <param name="Slots">ID do bloco de anúncio por tela, ou "padrao" para todas; vazio, nenhum anúncio aparece.</param>
public sealed record AdsConfigDto(string Client, IReadOnlyDictionary<string, string> Slots);
