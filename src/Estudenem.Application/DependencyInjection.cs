using Estudenem.Application.Account;
using Estudenem.Application.Auth;
using Estudenem.Application.Dashboard;
using Estudenem.Application.Diagnosis;
using Estudenem.Application.Exams;
using Estudenem.Application.Materials;
using Estudenem.Application.Questions;
using Estudenem.Application.StudyPlans;
using Microsoft.Extensions.DependencyInjection;

namespace Estudenem.Application;

public static class DependencyInjection
{
    /// <summary>Registra os casos de uso. As portas (interfaces) são implementadas pela infraestrutura.</summary>
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddSingleton(TimeProvider.System);
        // O banco de questões só muda com deploy: fica em memória até o processo reiniciar.
        services.AddMemoryCache();
        services.AddScoped<AuthService>();
        services.AddScoped<AccountService>();
        services.AddScoped<QuestionService>();
        services.AddScoped<ExamService>();
        services.AddScoped<DashboardService>();
        services.AddScoped<StudyPlanService>();
        services.AddScoped<DiagnosisService>();
        services.AddScoped<MaterialService>();
        return services;
    }
}
