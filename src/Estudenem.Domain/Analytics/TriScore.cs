namespace Estudenem.Domain.Analytics;

/// <summary>Nota estimada pela TRI na escala do ENEM, com o erro-padrão e o número de itens usados.</summary>
public sealed record TriScore(double Score, double StandardError, int Items);
