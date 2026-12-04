using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using StudyENEM.API.DTOs;
using StudyENEM.API.Infrastructure;
using StudyENEM.API.Services;

namespace StudyENEM.API.Controllers;

/// <summary>Conta e privacidade do estudante autenticado.</summary>
[ApiController]
[Authorize]
[Route("api/[controller]")]
public class AccountController(AccountService service) : ControllerBase
{
    private static readonly JsonSerializerOptions ExportJson = new(JsonSerializerDefaults.Web) { WriteIndented = true };

    [HttpGet]
    public async Task<IActionResult> Get() => Ok(await service.GetAsync(User.GetUserId()));

    /// <summary>Aceita a versão vigente dos Termos de Uso e da Política de Privacidade.</summary>
    [HttpPost("consent")]
    public async Task<IActionResult> AcceptTerms([FromBody] ConsentDto dto) =>
        Ok(await service.AcceptTermsAsync(User.GetUserId(), dto));

    /// <summary>Baixa todos os dados pessoais guardados, em JSON.</summary>
    [HttpGet("export")]
    public async Task<IActionResult> Export()
    {
        var data = await service.ExportAsync(User.GetUserId());
        var bytes = JsonSerializer.SerializeToUtf8Bytes(data, ExportJson);
        Response.Headers.CacheControl = "no-store";
        return File(bytes, "application/json", $"studyenem-meus-dados-{DateTime.UtcNow:yyyy-MM-dd}.json");
    }

    /// <summary>Exclui a conta e todo o histórico, de forma imediata e definitiva.</summary>
    [HttpDelete]
    public async Task<IActionResult> Delete([FromBody] DeleteAccountDto dto)
    {
        await service.DeleteAsync(User.GetUserId(), dto);
        return NoContent();
    }
}
