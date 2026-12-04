namespace Estudenem.Application.Common.Abstractions;

/// <summary>Dados da conta Google extraídos de um ID token válido.</summary>
public sealed record GoogleIdentity(string Subject, string? Email, bool EmailVerified, string? Name);

/// <summary>Valida o ID token emitido pelo Google Identity Services no navegador.</summary>
public interface IGoogleIdentityVerifier
{
    /// <summary>ID do cliente OAuth configurado, ou nulo quando o login com Google está desligado.</summary>
    string? ClientId { get; }

    bool Enabled => ClientId is not null;

    /// <summary>A identidade do token, ou nulo quando ele é inválido.</summary>
    Task<GoogleIdentity?> VerifyAsync(string? credential, CancellationToken cancellationToken = default);
}
