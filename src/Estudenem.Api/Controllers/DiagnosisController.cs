using Estudenem.Api.Http;
using Estudenem.Application.Diagnosis;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/diagnosis")]
[Produces("application/json")]
public sealed class DiagnosisController(DiagnosisService service) : ControllerBase
{
    /// <summary>
    /// Diagnóstico das habilidades fundamentais do estudante autenticado (leitura de gráficos, cálculo,
    /// interpretação de texto…), eixos cognitivos, evolução e desempenho pelas unidades temáticas da BNCC.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<DiagnosisDto>> Get(CancellationToken ct) =>
        await service.GetAsync(User.GetUserId(), ct);
}
