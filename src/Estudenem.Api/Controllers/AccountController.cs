using System.Text.Json;
using Estudenem.Api.Http;
using Estudenem.Application.Account;
using Estudenem.Application.Auth;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Controllers;

/// <summary>Conta e privacidade do estudante autenticado (LGPD, art. 18).</summary>
[ApiController]
[Authorize]
[Route("api/account")]
[Produces("application/json")]
public sealed class AccountController(AccountService service, TimeProvider clock) : ControllerBase
{
    private static readonly JsonSerializerOptions ExportJson = new(JsonSerializerDefaults.Web) { WriteIndented = true };

    [HttpGet]
    public async Task<ActionResult<AccountDto>> Get(CancellationToken ct) =>
        await service.GetAsync(User.GetUserId(), ct);

    /// <summary>Aceita a versão vigente dos Termos de Uso e da Política de Privacidade.</summary>
    [HttpPost("consent")]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<AuthUserDto>> AcceptTerms(ConsentDto dto, CancellationToken ct) =>
        await service.AcceptTermsAsync(User.GetUserId(), dto, ct);

    /// <summary>Baixa todos os dados pessoais guardados, em JSON.</summary>
    [HttpGet("export")]
    [Produces("application/json")]
    public async Task<IActionResult> Export(CancellationToken ct)
    {
        var data = await service.ExportAsync(User.GetUserId(), ct);
        var bytes = JsonSerializer.SerializeToUtf8Bytes(data, ExportJson);
        Response.Headers.CacheControl = "no-store";
        return File(bytes, "application/json", $"estudenem-meus-dados-{clock.GetUtcNow():yyyy-MM-dd}.json");
    }

    /// <summary>Exclui a conta e todo o histórico, de forma imediata e definitiva.</summary>
    [HttpDelete]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Delete([FromBody] DeleteAccountDto dto, CancellationToken ct)
    {
        await service.DeleteAsync(User.GetUserId(), dto, ct);
        return NoContent();
    }
}
