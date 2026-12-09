using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using TrilhasCarreira.Application.Abstractions;
using TrilhasCarreira.Infrastructure.Persistence;

namespace TrilhasCarreira.Infrastructure;

public static class DependencyInjection
{
    public const string NomeConnectionString = "TrilhasCarreira";

    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString(NomeConnectionString)
            ?? throw new InvalidOperationException(
                $"Connection string '{NomeConnectionString}' não configurada (appsettings ou variável de ambiente ConnectionStrings__{NomeConnectionString}).");

        services.AddDbContext<TrilhasDbContext>(options =>
            options.UseNpgsql(connectionString, npgsql =>
            {
                npgsql.EnableRetryOnFailure(maxRetryCount: 3);
                npgsql.MigrationsHistoryTable("__ef_migrations_history", TrilhasDbContext.Schema);
            }));

        services.AddScoped<IApplicationDbContext>(sp => sp.GetRequiredService<TrilhasDbContext>());
        return services;
    }
}
