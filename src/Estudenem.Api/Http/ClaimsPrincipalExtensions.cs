using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Estudenem.Application.Common.Exceptions;

namespace Estudenem.Api.Http;

public static class ClaimsPrincipalExtensions
{
    /// <summary>Id do usuário autenticado (claim "sub" do token JWT).</summary>
    public static int GetUserId(this ClaimsPrincipal user) =>
        int.TryParse(user.FindFirstValue(JwtRegisteredClaimNames.Sub), out var id)
            ? id
            : throw new AuthenticationFailedException("Token sem identificação do usuário.");
}
