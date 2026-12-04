namespace Estudenem.Domain.Common;

/// <summary>Línguas estrangeiras do ENEM: as questões 1 a 5 de Linguagens são da língua escolhida.</summary>
public static class ForeignLanguages
{
    public const string English = "ingles";
    public const string Spanish = "espanhol";

    public static readonly IReadOnlyList<string> All = [English, Spanish];

    /// <summary>A língua informada, ou inglês quando ela não existe.</summary>
    public static string Normalize(string? language) =>
        language is not null && All.Contains(language) ? language : English;
}
