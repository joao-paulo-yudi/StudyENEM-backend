using Estudenem.Api.Http;
using Estudenem.Application.Auth;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Estudenem.Api.Controllers;

/// <summary>Cadastro e login (RF01).</summary>
[ApiController]
[Route("api/auth")]
[Produces("application/json")]
public sealed class AuthController(AuthService auth) : ControllerBase
{
    /// <summary>Provedores de login habilitados; a tela de login exibe só os botões listados.</summary>
    [HttpGet("config")]
    public ActionResult<AuthConfigDto> Config() => auth.GetConfig();

    /// <summary>Login por e-mail e senha.</summary>
    [HttpPost("login")]
    [EnableRateLimiting(ApiServiceCollectionExtensions.AuthRateLimit)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AuthResponseDto>> Login(LoginDto dto, CancellationToken ct) =>
        await auth.LoginAsync(dto, ct);

    /// <summary>Cadastro por e-mail e senha, com o aceite dos termos.</summary>
    [HttpPost("register")]
    [EnableRateLimiting(ApiServiceCollectionExtensions.AuthRateLimit)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AuthResponseDto>> Register(RegisterDto dto, CancellationToken ct) =>
        await auth.RegisterAsync(dto, ct);

    /// <summary>
    /// Login com a conta Google: recebe o ID token do Google Identity Services. Na primeira vez, sem o
    /// aceite dos termos, responde 409 com <c>code = "consent_required"</c>.
    /// </summary>
    [HttpPost("google")]
    [EnableRateLimiting(ApiServiceCollectionExtensions.AuthRateLimit)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    [ProducesResponseType(StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<AuthResponseDto>> LoginWithGoogle(GoogleLoginDto dto, CancellationToken ct) =>
        await auth.LoginWithGoogleAsync(dto, ct);
}
