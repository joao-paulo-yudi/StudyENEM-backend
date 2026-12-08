using Estudenem.Domain.Entities;

namespace Estudenem.Domain.Legal;

/// <summary>
/// Aceite dos Termos de Uso e da Política de Privacidade, com a faixa etária declarada.
/// <see cref="AgeGroup"/>: <see cref="LegalTerms.Adult"/> (18 anos ou mais) ou <see cref="LegalTerms.Teen"/>
/// (13 a 17 anos, exige <see cref="GuardianConsent"/>). Menores de 13 anos não podem se cadastrar.
/// </summary>
public sealed record Consent(bool AcceptedTerms, string? AgeGroup, bool GuardianConsent = false);

/// <summary>
/// Versão vigente dos Termos de Uso e da Política de Privacidade e validação do aceite.
/// Ao alterar os documentos de forma relevante, atualize <see cref="CurrentVersion"/> aqui e
/// <c>LEGAL.version</c> no frontend (core/legal/legal.ts): as contas que aceitaram a versão anterior
/// passam a ver o aviso para revisar e aceitar de novo.
/// </summary>
public static class LegalTerms
{
    public const string CurrentVersion = "2026-12-04";

    public const string Adult = "adulto";
    public const string Teen = "adolescente";

    /// <summary>Mensagem de erro para um aceite inválido, ou nulo quando o aceite é válido.</summary>
    public static string? Validate(Consent? consent)
    {
        if (consent is null || !consent.AcceptedTerms)
            return "É preciso aceitar os Termos de Uso e a Política de Privacidade.";

        return consent.AgeGroup switch
        {
            Adult => null,
            Teen when consent.GuardianConsent => null,
            Teen => "Para menores de 18 anos, é preciso confirmar que o responsável legal autorizou o cadastro.",
            _ => "Informe sua faixa etária. O EstudEnem não é destinado a menores de 13 anos.",
        };
    }

    /// <summary>Registra um aceite já validado por <see cref="Validate"/>.</summary>
    public static void Apply(User user, Consent consent, DateTime now)
    {
        user.TermsVersion = CurrentVersion;
        user.TermsAcceptedAt = now;
        user.AgeGroup = consent.AgeGroup;
        // A autorização do responsável só tem sentido para adolescentes.
        user.GuardianConsent = consent.AgeGroup == Teen && consent.GuardianConsent;
    }

    public static bool IsConsentRequired(User user) => user.TermsVersion != CurrentVersion;
}
