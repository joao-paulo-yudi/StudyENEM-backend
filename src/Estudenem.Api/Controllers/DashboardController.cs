using Estudenem.Api.Http;
using Estudenem.Application.Dashboard;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/dashboard")]
[Produces("application/json")]
public sealed class DashboardController(DashboardService service) : ControllerBase
{
    /// <summary>Indicadores de desempenho, histórico e plano de estudos do estudante autenticado.</summary>
    [HttpGet]
    public async Task<ActionResult<PerformanceSummaryDto>> GetPerformance(CancellationToken ct) =>
        await service.GetSummaryAsync(User.GetUserId(), ct);
}
