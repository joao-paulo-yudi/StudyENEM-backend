namespace StudyENEM.API.DTOs;

/// <summary>Dados da conta exibidos em "Conta e privacidade".</summary>
public record AccountDto(
    string Name,
    string Email,
    DateTime CreatedAt,
    bool HasPassword,
    bool HasGoogle,
    string? TermsVersion,
    DateTime? TermsAcceptedAt,
    string CurrentTermsVersion,
    bool ConsentRequired,
    string? AgeGroup,
    bool GuardianConsent,
    int AttemptCount,
    bool IsDemo);

/// <summary>
/// Pedido de exclusão da conta. <see cref="Confirmation"/> precisa ser a palavra EXCLUIR; contas com
/// senha também confirmam a senha atual.
/// </summary>
public record DeleteAccountDto(string? Confirmation, string? Password);
