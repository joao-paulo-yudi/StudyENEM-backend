using Estudenem.Application.Common.Abstractions;
using Microsoft.Extensions.Options;

namespace Estudenem.Infrastructure.Persistence.Seed;

public sealed record DemoAccount(string Name, string Email, string Password);

/// <summary>Lista das contas de demonstração configuradas (<see cref="DemoOptions"/>).</summary>
public sealed class DemoAccountRegistry(IOptions<DemoOptions> options) : IDemoAccountRegistry
{
    public const int MaxAccounts = 99;

    private static readonly DemoAccount DevelopmentAccount = new("João Teste", "joao@studyenem.com", "1234");

    public DemoOptions Options => options.Value;

    /// <summary>Conta de demonstração configurada: compartilhada entre avaliadores, não pode ser excluída.</summary>
    public bool IsDemoAccount(string email) =>
        Accounts().Any(a => string.Equals(a.Email, email, StringComparison.OrdinalIgnoreCase));

    public IReadOnlyList<DemoAccount> Accounts()
    {
        var o = options.Value;
        if (!o.Enabled) return [];
        List<DemoAccount> accounts = o.Accounts > 0
            ? Enumerable.Range(1, o.Accounts)
                .Select(i => new DemoAccount($"Estudante Demo {i:00}", $"demo{i:00}@studyenem.com", o.Password))
                .ToList()
            : [DevelopmentAccount];
        accounts.AddRange(ExtraAccounts(o));
        return accounts;
    }

    public void Validate()
    {
        var o = options.Value;
        if (o.Accounts is < 0 or > MaxAccounts)
            throw new InvalidOperationException($"Demo:Accounts precisa estar entre 0 e {MaxAccounts}.");
        if (o.Accounts > 0 && string.IsNullOrWhiteSpace(o.Password))
            throw new InvalidOperationException("Defina Demo:Password, a senha das contas demoNN.");
        var duplicate = Accounts().GroupBy(a => a.Email).FirstOrDefault(g => g.Count() > 1);
        if (duplicate is not null)
            throw new InvalidOperationException($"Conta de demonstração repetida: {duplicate.Key}.");
    }

    // A mensagem de erro cita só a posição da entrada, para a senha não ir parar no log.
    private static IEnumerable<DemoAccount> ExtraAccounts(DemoOptions options) =>
        (options.ExtraAccounts ?? string.Empty)
            .Split(';', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Select((entry, index) =>
            {
                var parts = entry.Split('|', StringSplitOptions.TrimEntries);
                if (parts.Length < 2 || !parts[0].Contains('@') || parts[1].Length == 0)
                    throw new InvalidOperationException($"Demo:ExtraAccounts: a entrada {index + 1} precisa estar no formato email|senha|nome.");
                var email = parts[0].ToLowerInvariant();
                var name = parts.Length >= 3 && parts[2].Length > 0 ? parts[2] : email.Split('@')[0];
                return new DemoAccount(name, email, parts[1]);
            });
}
