using Estudenem.Api.Http;
using Estudenem.Application;
using Estudenem.Infrastructure;

// Comandos de manutenção dos dados de demonstração, que rodam e encerram sem subir o servidor HTTP.
// No ambiente de avaliação: docker compose ... exec backend dotnet Estudenem.Api.dll demo reset
//   demo seed   aplica as migrations e cria as contas e os históricos que faltam (idempotente)
//   demo reset  volta ao estado inicial da avaliação (só com Demo__Accounts > 0)
string? demoCommand = args is ["demo", var command, ..] ? command : null;
if (demoCommand is not null and not ("seed" or "reset"))
{
    Console.Error.WriteLine("Uso: dotnet Estudenem.Api.dll demo seed|reset");
    Environment.ExitCode = 2;
    return;
}

var builder = WebApplication.CreateBuilder(demoCommand is null ? args : args[2..]);

// O script de carga das questões tem centenas de KB: o texto dos comandos SQL executados
// não é registrado no log.
builder.Logging.AddFilter("Microsoft.EntityFrameworkCore.Database.Command", LogLevel.Warning);

builder.Services
    .AddApplication()
    .AddInfrastructure(builder.Configuration)
    .AddApi(builder.Configuration, builder.Environment);

var app = builder.Build();

await app.PrepareDatabaseAsync(demoCommand);
if (demoCommand is not null) return;

app.UseApi();
await app.RunAsync();

/// <summary>Ponto de entrada; público para testes de integração (WebApplicationFactory).</summary>
public partial class Program;
