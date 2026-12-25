using System.Collections.Concurrent;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Application.Common.Caching;

/// <summary>
/// Preenchimento único do cache em memória para conteúdo que só muda com deploy
/// (banco de questões e catálogos): sem expiração, porque o deploy reinicia o processo.
/// </summary>
internal static class CacheFill
{
    /// <summary>
    /// Um cadeado por chave: evita que uma rajada de pedidos simultâneos (crawler) preencha
    /// o mesmo cache várias vezes, sem travar preenchimentos que dependem de outra chave
    /// (o catálogo usa os anos; o banco usa as escalas da TRI).
    /// </summary>
    private static readonly ConcurrentDictionary<string, SemaphoreSlim> FillLocks = new();

    private static readonly MemoryCacheEntryOptions NeverExpires = new() { Priority = CacheItemPriority.NeverRemove };

    /// <summary>Lê do cache ou preenche uma única vez, mesmo sob pedidos simultâneos.</summary>
    public static async Task<T> GetOrFillAsync<T>(
        this IMemoryCache cache, string key, Func<CancellationToken, Task<T>> load, CancellationToken ct)
    {
        if (cache.TryGetValue(key, out T? cached)) return cached!;

        var fillLock = FillLocks.GetOrAdd(key, static _ => new SemaphoreSlim(1, 1));
        await fillLock.WaitAsync(ct);
        try
        {
            if (cache.TryGetValue(key, out cached)) return cached!;
            var value = await load(ct);
            cache.Set(key, value, NeverExpires);
            return value;
        }
        finally
        {
            fillLock.Release();
        }
    }

    /// <summary>Guarda um valor já calculado com a mesma política (sem expiração).</summary>
    public static void SetNeverExpires<T>(this IMemoryCache cache, string key, T value) =>
        cache.Set(key, value, NeverExpires);
}
