using Estudenem.Application.Materials;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

/// <summary>
/// Materiais de estudo da plataforma, abertos sem login: uma aula por objeto de conhecimento da BNCC e por
/// habilidade fundamental. São conteúdo próprio e público, sem nenhum dado do usuário.
/// </summary>
[ApiController]
[AllowAnonymous]
[Route("api/materials")]
[Produces("application/json")]
public sealed class MaterialsController(MaterialService service) : ControllerBase
{
    /// <summary>Os materiais só mudam com um deploy: navegador e CDN podem guardar por 1 hora.</summary>
    private const string CacheControl = "public, max-age=3600";

    /// <summary>Índice dos materiais (sem o texto).</summary>
    [HttpGet]
    public ActionResult<IReadOnlyList<MaterialSummaryDto>> List()
    {
        Response.Headers.CacheControl = CacheControl;
        return Ok(service.List());
    }

    /// <summary>Um material completo, em Markdown.</summary>
    /// <param name="code">Código do conteúdo (ex.: MAT-PRO) ou da habilidade fundamental (ex.: GRAFICO).</param>
    [HttpGet("{code}")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public ActionResult<MaterialDto> Get(string code)
    {
        var material = service.Get(code);
        Response.Headers.CacheControl = CacheControl;
        return material;
    }
}
