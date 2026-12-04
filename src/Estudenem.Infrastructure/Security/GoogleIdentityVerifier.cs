using Estudenem.Application.Common.Abstractions;
using Google.Apis.Auth;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Estudenem.Infrastructure.Security;

public sealed class GoogleAuthOptions
{
    public const string Section = "Google";

    /// <summary>
    /// ID do cliente OAuth 2.0 criado no Google Cloud Console. Configure por Google__ClientId;
    /// vazio desabilita o login com Google.
    /// </summary>
    public string ClientId { get; set; } = string.Empty;
}

/// <summary>
/// Valida o ID token (JWT) emitido pelo Google Identity Services no navegador. A biblioteca
/// oficial confere assinatura, emissor, validade e o ID do cliente (audience).
/// </summary>
public sealed class GoogleIdentityVerifier(IOptions<GoogleAuthOptions> options, ILogger<GoogleIdentityVerifier> logger)
    : IGoogleIdentityVerifier
{
    public string? ClientId
    {
        get
        {
            var id = options.Value.ClientId?.Trim();
            return string.IsNullOrEmpty(id) ? null : id;
        }
    }

    public async Task<GoogleIdentity?> VerifyAsync(string? credential, CancellationToken cancellationToken = default)
    {
        var clientId = ClientId;
        if (clientId is null || string.IsNullOrWhiteSpace(credential)) return null;

        try
        {
            var payload = await GoogleJsonWebSignature.ValidateAsync(credential, new GoogleJsonWebSignature.ValidationSettings
            {
                Audience = [clientId],
            });
            return string.IsNullOrWhiteSpace(payload.Subject)
                ? null
                : new GoogleIdentity(payload.Subject, payload.Email, payload.EmailVerified, payload.Name);
        }
        catch (InvalidJwtException ex)
        {
            logger.LogWarning("ID token do Google recusado: {Message}", ex.Message);
            return null;
        }
    }
}
