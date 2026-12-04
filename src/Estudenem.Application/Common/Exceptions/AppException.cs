namespace Estudenem.Application.Common.Exceptions;

/// <summary>
/// Falha esperada de um caso de uso, com mensagem pronta para o usuário. A API converte cada tipo
/// num status HTTP e num corpo ProblemDetails (RFC 9457); <see cref="Code"/> vai junto quando a tela
/// precisa reagir a um caso específico.
/// </summary>
public abstract class AppException(string message, string? code = null) : Exception(message)
{
    public string? Code { get; } = code;
}

/// <summary>O recurso não existe ou não pertence ao usuário (404).</summary>
public sealed class NotFoundException(string message) : AppException(message);

/// <summary>Os dados enviados não atendem às regras (400).</summary>
public sealed class InvalidRequestException(string message) : AppException(message);

/// <summary>O pedido conflita com o estado atual (409).</summary>
public sealed class ConflictException(string message, string? code = null) : AppException(message, code);

/// <summary>Credenciais ausentes ou inválidas (401).</summary>
public sealed class AuthenticationFailedException(string message) : AppException(message);

/// <summary>Recurso desligado na configuração deste servidor (503).</summary>
public sealed class FeatureUnavailableException(string message) : AppException(message);
