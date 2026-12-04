using Estudenem.Api.Http;
using Estudenem.Application.Exams;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

/// <summary>Simulados do estudante autenticado.</summary>
[ApiController]
[Authorize]
[Route("api/attempts")]
[Produces("application/json")]
public sealed class AttemptsController(ExamService service) : ControllerBase
{
    /// <summary>Monta um simulado e retorna as questões (sem gabarito).</summary>
    [HttpPost]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<StartAttemptResponseDto>> Start(StartAttemptDto dto, CancellationToken ct) =>
        await service.StartAttemptAsync(User.GetUserId(), dto, ct);

    /// <summary>Registra as respostas, corrige e calcula o desempenho por área (inclusive TRI).</summary>
    [HttpPost("{id:int}/submit")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AttemptResultDto>> Submit(int id, SubmitAttemptDto dto, CancellationToken ct) =>
        await service.SubmitAttemptAsync(User.GetUserId(), id, dto, ct);

    /// <summary>Resultado detalhado de um simulado finalizado.</summary>
    [HttpGet("{id:int}")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<AttemptResultDto>> GetResult(int id, CancellationToken ct) =>
        await service.GetAttemptResultAsync(User.GetUserId(), id, ct);

    /// <summary>Histórico completo de simulados do estudante.</summary>
    [HttpGet]
    public async Task<ActionResult<List<AttemptSummaryDto>>> GetHistory(CancellationToken ct) =>
        await service.GetHistoryAsync(User.GetUserId(), ct);
}
