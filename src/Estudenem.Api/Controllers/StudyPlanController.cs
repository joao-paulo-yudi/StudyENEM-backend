using Estudenem.Api.Http;
using Estudenem.Application.StudyPlans;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/studyplan")]
[Produces("application/json")]
public sealed class StudyPlanController(StudyPlanService service) : ControllerBase
{
    /// <summary>
    /// Plano de estudos do estudante autenticado: conteúdos priorizados, esforço sugerido,
    /// fontes de estudo recomendadas e cronograma semanal.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<StudyPlanDto>> GetPlan(CancellationToken ct) =>
        await service.GetPlanAsync(User.GetUserId(), ct);
}
