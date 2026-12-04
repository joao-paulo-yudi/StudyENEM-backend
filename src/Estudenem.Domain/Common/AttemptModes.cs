namespace Estudenem.Domain.Common;

/// <summary>Tipos de simulado, gravados na coluna <c>simulado.tipo</c>.</summary>
public static class AttemptModes
{
    /// <summary>Todas as áreas, na ordem do caderno do ENEM.</summary>
    public const string General = "geral";

    /// <summary>Uma área ou um conteúdo específico.</summary>
    public const string Focused = "foco";

    public static string Normalize(string? mode) => mode == Focused ? Focused : General;
}
