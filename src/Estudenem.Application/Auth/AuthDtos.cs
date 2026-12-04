using Estudenem.Domain.Legal;

namespace Estudenem.Application.Auth;

public sealed record LoginDto(string? Identifier, string? Password);

public sealed record RegisterDto(string? Name, string? Email, string? Password, ConsentDto? Consent = null);

/// <summary>ID token devolvido pelo Google Identity Services no navegador.</summary>
/// <remarks>
/// <see cref="Consent"/> só é exigido no primeiro acesso, quando a conta ainda não existe: sem ele a API
/// responde 409 com <c>code = "consent_required"</c>, e a tela pede o aceite e reenvia o mesmo token.
/// </remarks>
public sealed record GoogleLoginDto(string? Credential, ConsentDto? Consent = null);

/// <summary>
/// Aceite dos Termos de Uso e da Política de Privacidade, com a faixa etária declarada.
/// <see cref="AgeGroup"/>: "adulto" (18 anos ou mais) ou "adolescente" (13 a 17 anos, exige
/// <see cref="GuardianConsent"/>). Menores de 13 anos não podem se cadastrar.
/// </summary>
public sealed record ConsentDto(bool AcceptedTerms, string? AgeGroup, bool GuardianConsent = false)
{
    public Consent ToDomain() => new(AcceptedTerms, AgeGroup, GuardianConsent);
}

/// <summary>
/// Provedores de login social habilitados no servidor, consultados pela tela de login: cada
/// provedor só aparece em <see cref="Providers"/> quando tem configuração própria (o Google,
/// com Google__ClientId). Hoje o único provedor integrado é o Google.
/// </summary>
public sealed record AuthConfigDto(IReadOnlyList<string> Providers, string? GoogleClientId);

/// <param name="ConsentRequired">Verdadeiro quando a conta não aceitou a versão atual dos termos.</param>
public sealed record AuthUserDto(int Id, string Name, string Email, bool ConsentRequired = false);

/// <summary>Resposta de login/cadastro: token JWT (Bearer) e dados do usuário.</summary>
public sealed record AuthResponseDto(string Token, DateTime ExpiresAt, AuthUserDto User);
