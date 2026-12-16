namespace Estudenem.Infrastructure.Persistence.Seed;

/// <summary>Contas de demonstração. Configure por Demo__Accounts, Demo__Password e Demo__ExtraAccounts.</summary>
public sealed class DemoOptions
{
    public const string Section = "Demo";

    /// <summary>
    /// Falso em produção aberta ao público (Demo__Enabled=false): nenhuma conta de demonstração é criada,
    /// nem a joao@studyenem.com de senha conhecida. Contas criadas antes continuam no banco.
    /// </summary>
    public bool Enabled { get; set; } = true;

    /// <summary>
    /// Quantidade de contas demo01..demoNN, todas com o mesmo histórico (ambiente de avaliação).
    /// Zero, o padrão, cria só a conta joao@studyenem.com do desenvolvimento.
    /// </summary>
    public int Accounts { get; set; }

    /// <summary>Senha comum às contas demoNN.</summary>
    public string Password { get; set; } = string.Empty;

    /// <summary>
    /// Contas de demonstração adicionais, com e-mail, senha e nome próprios e o mesmo histórico das demais
    /// (por exemplo, para uma apresentação). Formato "email|senha|nome", separadas por ";"; o nome é
    /// opcional. São recriadas pelo reset como as demoNN.
    /// </summary>
    public string ExtraAccounts { get; set; } = string.Empty;
}
