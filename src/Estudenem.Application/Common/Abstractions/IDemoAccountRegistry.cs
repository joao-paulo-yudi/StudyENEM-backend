namespace Estudenem.Application.Common.Abstractions;

/// <summary>Contas de demonstração configuradas: são compartilhadas e não podem ser excluídas.</summary>
public interface IDemoAccountRegistry
{
    bool IsDemoAccount(string email);
}
