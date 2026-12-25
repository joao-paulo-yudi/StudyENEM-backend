using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Common.Exceptions;
using Estudenem.Domain.Entities;
using Estudenem.Domain.Legal;
using Microsoft.EntityFrameworkCore;

namespace Estudenem.Application.Auth;

/// <summary>Cadastro e login por e-mail e senha ou pela conta Google (RF01).</summary>
public sealed class AuthService(
    IApplicationDbContext db,
    IAccessTokenIssuer tokens,
    IPasswordHasher passwords,
    IGoogleIdentityVerifier google,
    TimeProvider clock)
{
    /// <summary>
    /// Código do 409 de <see cref="LoginWithGoogleAsync"/> quando a conta ainda não existe e o aceite dos
    /// termos não veio: a tela pede o aceite antes de reenviar o token.
    /// </summary>
    public const string ConsentRequired = "consent_required";

    private const string InvalidCredentials = "E-mail ou senha inválidos.";

    public AuthConfigDto GetConfig() =>
        new(google.Enabled ? ["google"] : [], google.ClientId);

    public async Task<AuthResponseDto> LoginAsync(LoginDto dto, CancellationToken ct = default)
    {
        var email = Normalize(dto.Identifier);
        if (email.Length == 0 || string.IsNullOrEmpty(dto.Password))
            throw new AuthenticationFailedException(InvalidCredentials);

        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == email, ct);
        if (user is null || !passwords.Verify(dto.Password, user.PasswordHash, user.PasswordSalt))
            throw new AuthenticationFailedException(InvalidCredentials);

        return CreateResponse(user);
    }

    public async Task<AuthResponseDto> RegisterAsync(RegisterDto dto, CancellationToken ct = default)
    {
        var name = (dto.Name ?? string.Empty).Trim();
        var email = Normalize(dto.Email);

        if (name.Length == 0 || email.Length == 0 || string.IsNullOrWhiteSpace(dto.Password))
            throw new InvalidRequestException("Nome, e-mail e senha são obrigatórios.");
        if (!email.Contains('@'))
            throw new InvalidRequestException("Informe um e-mail válido.");

        var consent = dto.Consent?.ToDomain();
        if (LegalTerms.Validate(consent) is { } consentError)
            throw new InvalidRequestException(consentError);

        var existing = await db.Users.FirstOrDefaultAsync(u => u.Email == email, ct);
        if (existing is not null)
        {
            throw new ConflictException(existing.PasswordHash is null
                ? "Este e-mail já está vinculado a uma conta Google. Use \"Continuar com Google\"."
                : "Já existe uma conta com este e-mail.");
        }

        var (hash, salt) = passwords.Hash(dto.Password);
        var user = new User
        {
            Name = name,
            Email = email,
            PasswordHash = hash,
            PasswordSalt = salt,
            CreatedAt = clock.GetUtcNow().UtcDateTime,
        };
        LegalTerms.Apply(user, consent!, clock.GetUtcNow().UtcDateTime);
        db.Users.Add(user);
        await db.SaveChangesAsync(ct);

        return CreateResponse(user);
    }

    /// <summary>
    /// Login com Google: valida o ID token, reaproveita a conta com o mesmo e-mail (vinculando-a
    /// ao Google) e, na primeira vez, cria o cadastro do estudante sem senha local.
    /// </summary>
    public async Task<AuthResponseDto> LoginWithGoogleAsync(GoogleLoginDto dto, CancellationToken ct = default)
    {
        if (!google.Enabled)
            throw new FeatureUnavailableException("O login com Google não está configurado neste servidor.");

        var identity = await google.VerifyAsync(dto.Credential, ct)
            ?? throw new AuthenticationFailedException("Não foi possível validar sua conta Google. Tente novamente.");

        if (string.IsNullOrWhiteSpace(identity.Email) || !identity.EmailVerified)
            throw new AuthenticationFailedException("A conta Google precisa ter um e-mail verificado.");

        var email = Normalize(identity.Email);
        var user = await db.Users.FirstOrDefaultAsync(u => u.GoogleId == identity.Subject, ct)
                   ?? await db.Users.FirstOrDefaultAsync(u => u.Email == email, ct);

        if (user is null)
        {
            // Primeiro acesso: a conta só é criada com o aceite dos termos e a faixa etária.
            if (dto.Consent is null)
                throw new ConflictException(
                    "Para criar sua conta, aceite os Termos de Uso e a Política de Privacidade.", ConsentRequired);

            var consent = dto.Consent.ToDomain();
            if (LegalTerms.Validate(consent) is { } consentError)
                throw new InvalidRequestException(consentError);

            // O Google nem sempre devolve o nome; nesse caso usa-se a parte local do e-mail.
            var name = identity.Name?.Trim();
            if (string.IsNullOrEmpty(name)) name = email.Split('@')[0];

            // Só nome, e-mail e o identificador do Google: foto, idioma e demais dados do perfil não são guardados.
            user = new User { Name = name, Email = email, GoogleId = identity.Subject, CreatedAt = clock.GetUtcNow().UtcDateTime };
            LegalTerms.Apply(user, consent, clock.GetUtcNow().UtcDateTime);
            db.Users.Add(user);
        }
        else if (user.GoogleId is null)
        {
            // Conta criada por e-mail e senha: o Google confirmou a posse do e-mail, então vincula.
            user.GoogleId = identity.Subject;
        }
        else if (user.GoogleId != identity.Subject)
        {
            throw new ConflictException("Este e-mail já está vinculado a outra conta Google.");
        }

        await db.SaveChangesAsync(ct);
        return CreateResponse(user);
    }

    private AuthResponseDto CreateResponse(User user)
    {
        var token = tokens.Issue(user);
        return new AuthResponseDto(token.Token, token.ExpiresAt, ToDto(user));
    }

    public static AuthUserDto ToDto(User user) =>
        new(user.Id, user.Name, user.Email, LegalTerms.IsConsentRequired(user));

    /// <summary>
    /// E-mail sempre gravado normalizado (minúsculas, sem espaços): as buscas comparam direto
    /// com a coluna e usam o índice único, sem função sobre ela.
    /// </summary>
    private static string Normalize(string? email) => (email ?? string.Empty).Trim().ToLowerInvariant();
}
