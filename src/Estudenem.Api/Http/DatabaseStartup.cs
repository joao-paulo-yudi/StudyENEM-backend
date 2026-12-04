using Estudenem.Infrastructure;
using Estudenem.Infrastructure.Persistence;
using Estudenem.Infrastructure.Persistence.Seed;

namespace Estudenem.Api.Http;

internal static class DatabaseStartup
{
    /// <summary>
    /// Aplica as migrations (esquema + banco de questões), cria os dados de demonstração e, no
    /// comando <c>demo reset</c>, volta as contas de demonstração ao estado inicial.
    /// </summary>
    public static async Task PrepareDatabaseAsync(this WebApplication app, string? demoCommand)
    {
        await using var scope = app.Services.CreateAsyncScope();
        var services = scope.ServiceProvider;
        services.LogConfigurationWarnings(services.GetRequiredService<ILogger<Program>>());

        await services.GetRequiredService<DatabaseInitializer>().InitializeAsync();
        if (demoCommand == "reset")
            await services.GetRequiredService<DemoSeeder>().ResetAsync();
    }
}
