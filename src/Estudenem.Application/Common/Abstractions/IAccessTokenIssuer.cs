using Estudenem.Domain.Entities;

namespace Estudenem.Application.Common.Abstractions;

/// <summary>Token de acesso (Bearer) e o instante em que ele expira.</summary>
public sealed record AccessToken(string Token, DateTime ExpiresAt);

/// <summary>Emite os tokens de acesso usados na autenticação (RNF03).</summary>
public interface IAccessTokenIssuer
{
    AccessToken Issue(User user);
}
