using Estudenem.Application.Questions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/questions")]
[Produces("application/json")]
public sealed class QuestionsController(QuestionService service) : ControllerBase
{
    /// <summary>Anos, áreas, disciplinas e conteúdos disponíveis, com contagem de questões.</summary>
    [HttpGet("catalog")]
    public async Task<ActionResult<QuestionCatalogDto>> GetCatalog(CancellationToken ct) =>
        await service.GetCatalogAsync(ct);

    /// <summary>Banco de questões com gabarito e metadados do INEP.</summary>
    [HttpGet]
    public async Task<ActionResult<List<QuestionBankItemDto>>> GetQuestions(
        [FromQuery] int? year, [FromQuery] string? area, [FromQuery] int? subjectId, [FromQuery] int? topicId,
        CancellationToken ct) =>
        await service.GetBankAsync(year, area, subjectId, topicId, ct);
}
