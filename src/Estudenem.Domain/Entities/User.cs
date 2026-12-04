namespace Estudenem.Domain.Entities;

/// <summary>Estudante cadastrado (tabela <c>usuario</c>).</summary>
public class User
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;

    /// <summary>Nulos nas contas criadas pelo login com Google, que não definem senha local.</summary>
    public string? PasswordHash { get; set; }
    public string? PasswordSalt { get; set; }

    /// <summary>Identificador do usuário no Google (claim <c>sub</c>), quando a conta está vinculada.</summary>
    public string? GoogleId { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // ── Consentimento (LGPD) ────────────────────────────────────────────────
    /// <summary>Versão dos Termos de Uso e da Política de Privacidade aceita; nula se nunca aceitou.</summary>
    public string? TermsVersion { get; set; }
    public DateTime? TermsAcceptedAt { get; set; }

    /// <summary>
    /// Faixa etária declarada: "adulto" (18+) ou "adolescente" (13 a 17). A data de nascimento não é
    /// guardada: a faixa basta para aplicar o art. 14 da LGPD (minimização de dados).
    /// </summary>
    public string? AgeGroup { get; set; }

    /// <summary>Declaração de que o responsável legal autorizou o cadastro (obrigatória para adolescentes).</summary>
    public bool GuardianConsent { get; set; }

    public ICollection<Attempt> Attempts { get; set; } = new List<Attempt>();
}
