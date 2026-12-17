using System.Text;
using System.Threading.RateLimiting;
using Estudenem.Infrastructure.Security;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;

namespace Estudenem.Api.Http;

/// <summary>Serviços da camada HTTP: controllers, erros, autenticação, Swagger, CORS e limites de acesso.</summary>
internal static class ApiServiceCollectionExtensions
{
    /// <summary>Política de limite aplicada aos endpoints de login e cadastro.</summary>
    public const string AuthRateLimit = "auth";

    private const string DevelopmentCors = "ng-serve";

    public static IServiceCollection AddApi(this IServiceCollection services, IConfiguration configuration, IHostEnvironment environment)
    {
        services.AddControllers().ConfigureApiBehaviorOptions(o =>
        {
            // Corpo malformado ou de tipo errado: 400 com uma mensagem legível, no mesmo formato dos demais erros.
            o.InvalidModelStateResponseFactory = context =>
            {
                var problem = new ValidationProblemDetails(context.ModelState)
                {
                    Title = "Dados inválidos",
                    Detail = "Os dados enviados estão incompletos ou em formato inválido.",
                    Status = StatusCodes.Status400BadRequest,
                };
                return new BadRequestObjectResult(problem);
            };
        });
        services.AddProblemDetails();
        services.AddExceptionHandler<ApiExceptionHandler>();

        services.AddJwtAuthentication();
        services.AddRateLimiting(configuration);
        services.AddSwagger();
        services.Configure<ForwardedHeadersOptions>(o => ForwardedHeadersSetup.Configure(o, configuration));
        services.AddSiteCompression();
        services.AddSingleton<SitePageRenderer>();
        services.AddOptions<AdsOptions>()
            .Bind(configuration.GetSection(AdsOptions.Section))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        // CORS só existe no desenvolvimento, quando o ng serve (porta 4200) chama a API na porta 8080.
        // No Docker e na avaliação o nginx serve o frontend e a API na mesma origem, sem CORS.
        if (environment.IsDevelopment())
        {
            services.AddCors(o => o.AddPolicy(DevelopmentCors, p => p
                .WithOrigins("http://localhost:4200", "http://127.0.0.1:4200")
                .AllowAnyHeader()
                .AllowAnyMethod()));
        }

        return services;
    }

    public static WebApplication UseApi(this WebApplication app)
    {
        // Primeiro do pipeline: esquema e IP do cliente vêm do proxy (X-Forwarded-Proto/For).
        app.UseForwardedHeaders();
        app.UseMiddleware<CanonicalHostMiddleware>(); // estudenem.com.br → https://www.estudenem.com.br
        app.UseResponseCompression();
        app.UseExceptionHandler();
        app.UseStatusCodePages();

        // Não há UseHttpsRedirection: o TLS termina antes do nginx, e a API só recebe HTTP dele.
        if (app.Environment.IsDevelopment())
        {
            app.UseCors(DevelopmentCors);
            app.UseSwagger();
            app.UseSwaggerUI();
        }

        app.UseSiteFiles(); // wwwroot: imagens das questões e, na imagem de produção, o Angular
        app.UseAuthentication();
        app.UseAuthorization();
        app.UseRateLimiter();
        app.MapHealthChecks("/health");
        app.MapControllers();
        app.MapSite();
        return app;
    }

    /// <summary>Autenticação por JWT (RNF03), com os mesmos parâmetros usados para emitir os tokens.</summary>
    private static void AddJwtAuthentication(this IServiceCollection services)
    {
        services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer();
        services.AddOptions<JwtBearerOptions>(JwtBearerDefaults.AuthenticationScheme)
            .Configure<IOptions<JwtOptions>>((bearer, jwtOptions) =>
            {
                var jwt = jwtOptions.Value;
                bearer.MapInboundClaims = false;
                bearer.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = jwt.Issuer,
                    ValidateAudience = true,
                    ValidAudience = jwt.Audience,
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.Key)),
                    ValidateLifetime = true,
                    ClockSkew = TimeSpan.FromMinutes(1),
                };
            });
        services.AddAuthorization();
    }

    /// <summary>
    /// Limita tentativas de login e cadastro por IP (proteção contra tentativa e erro de senhas).
    /// O limite é por minuto e configurável em RateLimit__AuthPermitPerMinute.
    /// </summary>
    private static void AddRateLimiting(this IServiceCollection services, IConfiguration configuration)
    {
        int permitPerMinute = configuration.GetValue("RateLimit:AuthPermitPerMinute", 20);
        services.AddRateLimiter(o =>
        {
            o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
            o.AddPolicy(AuthRateLimit, context => RateLimitPartition.GetFixedWindowLimiter(
                context.Connection.RemoteIpAddress?.ToString() ?? "desconhecido",
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = permitPerMinute,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }));
            o.OnRejected = async (context, ct) =>
            {
                var problems = context.HttpContext.RequestServices.GetRequiredService<IProblemDetailsService>();
                await problems.WriteAsync(new ProblemDetailsContext
                {
                    HttpContext = context.HttpContext,
                    ProblemDetails = new ProblemDetails
                    {
                        Status = StatusCodes.Status429TooManyRequests,
                        Title = "Muitas tentativas",
                        Detail = "Muitas tentativas em pouco tempo. Aguarde um minuto e tente de novo.",
                    },
                });
            };
        });
    }

    private static void AddSwagger(this IServiceCollection services)
    {
        services.AddEndpointsApiExplorer();
        services.AddSwaggerGen(c =>
        {
            c.SwaggerDoc("v1", new OpenApiInfo { Title = "EstudEnem API", Version = "v1" });
            var xml = Path.Combine(AppContext.BaseDirectory, "Estudenem.Api.xml");
            if (File.Exists(xml)) c.IncludeXmlComments(xml);
            var bearer = new OpenApiSecurityScheme
            {
                Name = "Authorization",
                Type = SecuritySchemeType.Http,
                Scheme = "bearer",
                BearerFormat = "JWT",
                In = ParameterLocation.Header,
                Description = "Token obtido em POST /api/auth/login",
                Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" },
            };
            c.AddSecurityDefinition("Bearer", bearer);
            c.AddSecurityRequirement(new OpenApiSecurityRequirement { [bearer] = [] });
        });
    }
}
