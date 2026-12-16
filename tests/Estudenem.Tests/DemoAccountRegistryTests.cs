using Estudenem.Infrastructure.Persistence.Seed;
using Microsoft.Extensions.Options;

namespace Estudenem.Tests;

/// <summary>Contas de demonstração: em produção aberta ao público nenhuma pode ser criada.</summary>
public class DemoAccountRegistryTests
{
    private static DemoAccountRegistry Registry(DemoOptions options) => new(Options.Create(options));

    [Fact]
    public void Accounts_SemConfiguracao_CriaSoAContaDoDesenvolvimento()
    {
        var accounts = Registry(new DemoOptions()).Accounts();

        Assert.Equal("joao@studyenem.com", Assert.Single(accounts).Email);
    }

    [Fact]
    public void Accounts_DemonstracaoDesligada_NenhumaConta()
    {
        var registry = Registry(new DemoOptions
        {
            Enabled = false,
            Accounts = 3,
            Password = "segredo",
            ExtraAccounts = "banca@exemplo.com|senha|Banca",
        });

        Assert.Empty(registry.Accounts());
        Assert.False(registry.IsDemoAccount("joao@studyenem.com"));
    }
}
