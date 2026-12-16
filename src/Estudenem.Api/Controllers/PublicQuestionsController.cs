using Estudenem.Application.Questions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

/// <summary>
/// Questões oficiais do ENEM abertas sem login, para as páginas públicas (/enem/...): conteúdo que
/// buscadores e o Google AdSense conseguem ler. São só dados públicos do INEP, nada do usuário.
/// </summary>
[ApiController]
[AllowAnonymous]
[Route("api/public/questions")]
[Produces("application/json")]
public sealed class PublicQuestionsController(QuestionService service) : ControllerBase
{
    /// <summary>O banco de questões só muda com um deploy: navegador e CDN podem guardar por 1 hora.</summary>
    private const string CacheControl = "public, max-age=3600";

    /// <summary>Anos com questões, do mais recente ao mais antigo.</summary>
    [HttpGet]
    public async Task<ActionResult<List<int>>> GetYears(CancellationToken ct)
    {
        Response.Headers.CacheControl = CacheControl;
        return await service.GetYearsAsync(ct);
    }

    /// <summary>Questões de uma prova, na ordem do caderno, com o começo do enunciado.</summary>
    [HttpGet("{year:int}")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<List<PublicQuestionSummaryDto>>> GetIndex(int year, CancellationToken ct)
    {
        var questions = await service.GetPublicIndexAsync(year, ct);
        if (questions.Count == 0) return NotFound();
        Response.Headers.CacheControl = CacheControl;
        return questions;
    }

    /// <summary>Uma questão completa, com gabarito, classificação e as vizinhas no caderno.</summary>
    /// <param name="year">Ano da prova.</param>
    /// <param name="slug">Número no caderno; nas questões de língua estrangeira, com a língua ("3-ingles").</param>
    /// <param name="ct">Cancelamento do pedido.</param>
    [HttpGet("{year:int}/{slug}")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<PublicQuestionDto>> GetQuestion(int year, string slug, CancellationToken ct)
    {
        var question = await service.GetPublicQuestionAsync(year, slug, ct);
        if (question is null) return NotFound();
        Response.Headers.CacheControl = CacheControl;
        return question;
    }
}
