using Estudenem.Application.Common.Abstractions;
using Estudenem.Application.Materials;
using Estudenem.Infrastructure.Materials;
using Estudenem.Infrastructure.Persistence;
using Estudenem.Infrastructure.Persistence.Seed;
using Estudenem.Infrastructure.Security;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Estudenem.Infrastructure;

public static class DependencyInjection
{
    /// <summary>Banco de dados, segurança (JWT, senhas, Google), dados de demonstração e materiais de estudo.</summary>
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        // A string de conexão padrão aponta para localhost (uso local); no Docker é
        // sobrescrita por ConnectionStrings__Default apontando para o serviço "postgres".
        var connectionString = configuration.GetConnectionString("Default") ?? AppDbContextFactory.DefaultConnectionString;
        services.AddDbContext<AppDbContext>(o => o.UseNpgsql(connectionString));
        services.AddScoped<IApplicationDbContext>(sp => sp.GetRequiredService<AppDbContext>());
        services.AddScoped<DatabaseInitializer>();
        services.AddHealthChecks().AddCheck<DatabaseHealthCheck>("database");

        // Sem Jwt:Key, vale a chave de desenvolvimento (com aviso na subida). Uma chave curta
        // derruba a inicialização em vez de falhar só no primeiro login.
        services.AddOptions<JwtOptions>()
            .Bind(configuration.GetSection(JwtOptions.Section))
            .PostConfigure(o => { if (string.IsNullOrWhiteSpace(o.Key)) o.Key = JwtOptions.DevelopmentKey; })
            .ValidateDataAnnotations()
            .ValidateOnStart();
        services.AddSingleton<IAccessTokenIssuer, JwtAccessTokenIssuer>();
        services.AddSingleton<IPasswordHasher, Pbkdf2PasswordHasher>();

        // Login com Google (opcional): defina Google__ClientId com o ID do cliente OAuth 2.0 do
        // Google Cloud Console. Sem ele, a API responde apenas ao login por e-mail e senha.
        services.Configure<GoogleAuthOptions>(configuration.GetSection(GoogleAuthOptions.Section));
        services.AddSingleton<IGoogleIdentityVerifier, GoogleIdentityVerifier>();

        // Contas de demonstração: demo01..demoNN no ambiente de avaliação (Demo__Accounts e Demo__Password);
        // sem configuração, só a conta joao@studyenem.com do desenvolvimento.
        services.Configure<DemoOptions>(configuration.GetSection(DemoOptions.Section));
        services.AddSingleton<DemoAccountRegistry>();
        services.AddSingleton<IDemoAccountRegistry>(sp => sp.GetRequiredService<DemoAccountRegistry>());
        services.AddScoped<DemoSeeder>();

        // Materiais de estudo da plataforma (Markdown embutido no assembly).
        services.AddSingleton<IMaterialCatalog, EmbeddedMaterialCatalog>();

        return services;
    }

    /// <summary>Avisos de configuração exibidos uma vez na subida.</summary>
    public static void LogConfigurationWarnings(this IServiceProvider services, ILogger logger)
    {
        if (services.GetRequiredService<IOptions<JwtOptions>>().Value.UsesDevelopmentKey)
            logger.LogWarning("Jwt:Key não configurada: usando a chave de desenvolvimento. Defina Jwt__Key em produção.");
        if (!services.GetRequiredService<IGoogleIdentityVerifier>().Enabled)
            logger.LogInformation("Google:ClientId não configurada: o login com Google fica indisponível na tela de login.");
    }
}
