using System.ComponentModel.DataAnnotations;
using System.Text;

namespace Estudenem.Infrastructure.Security;

/// <summary>Configuração dos tokens JWT (seção "Jwt"). Em produção, defina Jwt__Key.</summary>
public sealed class JwtOptions : IValidatableObject
{
    public const string Section = "Jwt";

    /// <summary>Usada só quando nenhuma chave é configurada, com aviso no log.</summary>
    public const string DevelopmentKey = "studyenem-chave-de-desenvolvimento-nao-usar-em-producao";

    /// <summary>Chave HMAC-SHA256 (mínimo de 32 bytes). Configure por Jwt__Key.</summary>
    public string Key { get; set; } = string.Empty;
    public string Issuer { get; set; } = "StudyENEM";
    public string Audience { get; set; } = "StudyENEM";

    [Range(1, 24 * 30)]
    public int ExpirationHours { get; set; } = 8;

    public bool UsesDevelopmentKey => Key == DevelopmentKey;

    // HMAC-SHA256 exige chave de 256 bits: uma chave curta só falharia no primeiro login (erro 500).
    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (Encoding.UTF8.GetByteCount(Key) < 32)
            yield return new ValidationResult(
                "Jwt:Key precisa ter ao menos 32 caracteres. Gere uma com: openssl rand -hex 32", [nameof(Key)]);
    }
}
