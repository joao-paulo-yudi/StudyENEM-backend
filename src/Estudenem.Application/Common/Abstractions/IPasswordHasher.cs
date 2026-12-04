namespace Estudenem.Application.Common.Abstractions;

/// <summary>Hash das senhas locais. Hash e sal são guardados em colunas separadas.</summary>
public interface IPasswordHasher
{
    (string Hash, string Salt) Hash(string password);

    /// <summary>Falso quando a conta não tem senha local (login apenas pelo Google).</summary>
    bool Verify(string password, string? hash, string? salt);
}
