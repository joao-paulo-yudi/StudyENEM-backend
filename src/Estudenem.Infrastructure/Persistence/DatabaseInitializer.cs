using Estudenem.Infrastructure.Persistence.Seed;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Storage;
using Microsoft.Extensions.Logging;

namespace Estudenem.Infrastructure.Persistence;

/// <summary>
/// Prepara o banco na subida da API: aplica as migrations pendentes (esquema e carga do
/// banco de questões) e cria os dados de demonstração.
/// </summary>
public sealed class DatabaseInitializer(AppDbContext db, DemoSeeder demo, ILogger<DatabaseInitializer> logger)
{
    private const int MaxAttempts = 10;
    private static readonly TimeSpan RetryDelay = TimeSpan.FromSeconds(3);

    public async Task InitializeAsync(CancellationToken ct = default)
    {
        // O PostgreSQL pode levar alguns segundos para aceitar conexões na 1ª subida.
        for (var attempt = 1; ; attempt++)
        {
            try
            {
                await ApplyMigrationsAsync(ct);
                break;
            }
            catch (IncompatibleDatabaseException)
            {
                throw;
            }
            catch (Exception ex) when (attempt < MaxAttempts && !ct.IsCancellationRequested)
            {
                logger.LogWarning("Banco indisponível (tentativa {Attempt}/{Max}): {Message}. Nova tentativa em {Delay}s...",
                    attempt, MaxAttempts, ex.Message, RetryDelay.TotalSeconds);
                await Task.Delay(RetryDelay, ct);
            }
        }

        await demo.ApplyAsync(ct);
    }

    private async Task ApplyMigrationsAsync(CancellationToken ct)
    {
        // Se o banco ainda não existe, MigrateAsync o cria.
        if (await db.GetService<IRelationalDatabaseCreator>().ExistsAsync(ct))
        {
            await EnsureNotLegacySchemaAsync(ct);
            var pending = (await db.Database.GetPendingMigrationsAsync(ct)).ToList();
            if (pending.Count > 0)
                logger.LogInformation("Aplicando migrations: {Migrations}", string.Join(", ", pending));
        }

        await db.Database.MigrateAsync(ct);
    }

    /// <summary>
    /// Um banco com tabelas mas sem o histórico de migrations foi criado por uma versão anterior
    /// do sistema (EnsureCreated) e não pode ser atualizado automaticamente.
    /// </summary>
    private async Task EnsureNotLegacySchemaAsync(CancellationToken ct)
    {
        int tables = await db.Database.SqlQuery<int>($"""
            SELECT COUNT(*)::int AS "Value" FROM information_schema.tables
            WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
            """).SingleAsync(ct);
        int migrationHistory = await db.Database.SqlQuery<int>($"""
            SELECT COUNT(*)::int AS "Value" FROM information_schema.tables
            WHERE table_schema = 'public' AND table_name = '__EFMigrationsHistory'
            """).SingleAsync(ct);

        if (tables > 0 && migrationHistory == 0)
        {
            throw new IncompatibleDatabaseException(
                "O banco de dados foi criado por uma versão anterior do sistema, sem migrations. " +
                "Recrie o volume do PostgreSQL: docker compose down -v && docker compose up --build");
        }
    }
}

public sealed class IncompatibleDatabaseException(string message) : Exception(message);
