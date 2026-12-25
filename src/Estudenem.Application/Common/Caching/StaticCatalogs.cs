using Estudenem.Application.Common.Abstractions;
using Estudenem.Domain.Analytics;
using Estudenem.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace Estudenem.Application.Common.Caching;

/// <summary>
/// Catálogos pequenos que só mudam com deploy (carga via migration), lidos em cache:
/// antes, cada abertura do painel, do diagnóstico, do plano e cada simulado enviado
/// relia as tabelas inteiras do Neon. As listas são compartilhadas entre pedidos —
/// quem lê não pode alterá-las.
/// </summary>
internal static class StaticCatalogs
{
    public static Task<List<FoundationalSkill>> FoundationalSkillsAsync(
        this IMemoryCache cache, IApplicationDbContext db, CancellationToken ct) =>
        cache.GetOrFillAsync("catalogo:habilidades-fundamentais",
            token => db.FoundationalSkills.AsNoTracking().OrderBy(s => s.Order).ToListAsync(token), ct);

    public static Task<List<StudyResource>> StudyResourcesAsync(
        this IMemoryCache cache, IApplicationDbContext db, CancellationToken ct) =>
        cache.GetOrFillAsync("catalogo:recursos-estudo",
            token => db.StudyResources.AsNoTracking().ToListAsync(token), ct);

    /// <summary>Escalas da TRI por (área, ano), para estimar a nota a partir dos parâmetros do INEP.</summary>
    public static Task<IReadOnlyDictionary<(int AreaId, int Year), TriScale>> TriScaleLookupAsync(
        this IMemoryCache cache, IApplicationDbContext db, CancellationToken ct) =>
        cache.GetOrFillAsync("catalogo:escalas-tri",
            async token => PerformanceCalculator.ScaleLookup(
                await db.TriScales.AsNoTracking().ToListAsync(token)), ct);
}
