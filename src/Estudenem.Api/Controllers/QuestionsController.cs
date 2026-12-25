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

    /// <summary>
    /// Banco de questões com gabarito e metadados do INEP. Sem take, retorna tudo que o filtro
    /// alcança (a tela de questões filtra no navegador); com skip/take, pagina no banco.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<List<QuestionBankItemDto>>> GetQuestions(
        [FromQuery] int? year, [FromQuery] string? area, [FromQuery] int? subjectId, [FromQuery] int? topicId,
        [FromQuery] int? skip, [FromQuery] int? take,
        CancellationToken ct) =>
        await service.GetBankAsync(year, area, subjectId, topicId, skip, take, ct);
}
