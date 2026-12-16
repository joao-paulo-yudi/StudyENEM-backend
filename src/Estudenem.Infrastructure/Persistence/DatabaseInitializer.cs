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
/// <remarks>
/// Na nuvem várias réplicas da API podem subir ao mesmo tempo. Um <i>advisory lock</i> do PostgreSQL
/// garante que só uma por vez prepare o banco; as outras esperam e, quando chega a vez delas, não
/// encontram mais migrations pendentes.
/// </remarks>
public sealed class DatabaseInitializer(AppDbContext db, DemoSeeder demo, ILogger<DatabaseInitializer> logger)
{
    private const int MaxAttempts = 10;
    private static readonly TimeSpan RetryDelay = TimeSpan.FromSeconds(3);

    /// <summary>Chave do lock, comum a todas as réplicas (os bytes de "EstudNem").</summary>
    private const long StartupLockKey = 0x45737475644E656D;

    public async Task InitializeAsync(CancellationToken ct = default)
    {
        // O PostgreSQL pode levar alguns segundos para aceitar conexões na 1ª subida
        // (ou para acordar, num banco gerenciado que dorme sem uso).
        for (var attempt = 1; ; attempt++)
        {
            try
            {
                await AcquireStartupLockAsync(ct);
                break;
            }
            catch (Exception ex) when (attempt < MaxAttempts && !ct.IsCancellationRequested)
            {
                await db.Database.CloseConnectionAsync();
                logger.LogWarning("Banco indisponível (tentativa {Attempt}/{Max}): {Message}. Nova tentativa em {Delay}s...",
                    attempt, MaxAttempts, ex.Message, RetryDelay.TotalSeconds);
                await Task.Delay(RetryDelay, ct);
            }
        }

        try
        {
            await ApplyMigrationsAsync(ct);
            await demo.ApplyAsync(ct);
        }
        finally
        {
            await ReleaseStartupLockAsync();
        }
    }

    /// <summary>
    /// Fechar a conexão também libera o lock, mas ela volta ao pool do Npgsql: libera explicitamente.
    /// Uma falha aqui (conexão caída) não pode esconder o erro original da preparação.
    /// </summary>
    private async Task ReleaseStartupLockAsync()
    {
        try
        {
            await db.Database.ExecuteSqlAsync($"SELECT pg_advisory_unlock({StartupLockKey})", CancellationToken.None);
        }
        catch (Exception ex)
        {
            logger.LogWarning("Não foi possível liberar o lock de inicialização: {Message}", ex.Message);
        }
        await db.Database.CloseConnectionAsync();
    }

    /// <summary>
    /// Abre a conexão que fica com o contexto até o fim da preparação e espera o lock nela.
    /// Se o banco ainda não existe (PostgreSQL local recém-instalado), cria-o vazio antes.
    /// </summary>
    private async Task AcquireStartupLockAsync(CancellationToken ct)
    {
        var creator = db.GetService<IRelationalDatabaseCreator>();
        if (!await creator.ExistsAsync(ct))
            await creator.CreateAsync(ct);

        await db.Database.OpenConnectionAsync(ct);
        await db.Database.ExecuteSqlAsync($"SELECT pg_advisory_lock({StartupLockKey})", ct);
    }

    private async Task ApplyMigrationsAsync(CancellationToken ct)
    {
        await EnsureNotLegacySchemaAsync(ct);
        var pending = (await db.Database.GetPendingMigrationsAsync(ct)).ToList();
        if (pending.Count > 0)
            logger.LogInformation("Aplicando migrations: {Migrations}", string.Join(", ", pending));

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
