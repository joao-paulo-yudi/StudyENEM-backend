using Estudenem.Application.Common.Exceptions;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;

namespace Estudenem.Api.Http;

/// <summary>
/// Converte as exceções em respostas ProblemDetails (RFC 9457). Falhas esperadas dos casos de uso
/// (<see cref="AppException"/>) viram 400/401/404/409/503 com a mensagem para o usuário em
/// <c>detail</c>; qualquer outra vira 500 sem expor detalhes internos.
/// </summary>
internal sealed class ApiExceptionHandler(IProblemDetailsService problemDetails, ILogger<ApiExceptionHandler> logger)
    : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext context, Exception exception, CancellationToken cancellationToken)
    {
        var (status, title) = exception switch
        {
            NotFoundException => (StatusCodes.Status404NotFound, "Não encontrado"),
            InvalidRequestException => (StatusCodes.Status400BadRequest, "Dados inválidos"),
            ConflictException => (StatusCodes.Status409Conflict, "Conflito"),
            AuthenticationFailedException => (StatusCodes.Status401Unauthorized, "Não autenticado"),
            FeatureUnavailableException => (StatusCodes.Status503ServiceUnavailable, "Indisponível"),
            OperationCanceledException when context.RequestAborted.IsCancellationRequested => (499, "Requisição cancelada"),
            _ => (StatusCodes.Status500InternalServerError, "Erro interno"),
        };

        if (status == StatusCodes.Status500InternalServerError)
            logger.LogError(exception, "Erro não tratado em {Method} {Path}", context.Request.Method, context.Request.Path);

        var problem = new ProblemDetails
        {
            Status = status,
            Title = title,
            Detail = exception is AppException
                ? exception.Message
                : status == 499 ? null : "Ocorreu um erro inesperado. Tente novamente em instantes.",
        };
        if (exception is AppException { Code: { } code })
            problem.Extensions["code"] = code;

        context.Response.StatusCode = status;
        return await problemDetails.TryWriteAsync(new ProblemDetailsContext
        {
            HttpContext = context,
            ProblemDetails = problem,
            Exception = exception,
        });
    }
}
