using TrilhasCarreira.Application.Services;
using TrilhasCarreira.Infrastructure;
using TrilhasCarreira.Infrastructure.Persistence;

var builder = WebApplication.CreateBuilder(args);

// ---------- Serviços ----------
builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);

builder.Services.AddControllers();
builder.Services.AddProblemDetails();          // erros no padrão RFC 9457 (application/problem+json)
builder.Services.AddOpenApi();                 // documento em /openapi/v1.json
builder.Services.AddOutputCache(o =>
    o.AddPolicy(PoliticasCache.Catalogo, p => p.Expire(TimeSpan.FromMinutes(5))));
builder.Services.AddHealthChecks().AddDbContextCheck<TrilhasDbContext>("postgresql");

const string PoliticaCors = "Frontend";
var origens = builder.Configuration.GetSection("Cors:Origens").Get<string[]>() ?? [];
builder.Services.AddCors(o => o.AddPolicy(PoliticaCors, p =>
    p.WithOrigins(origens).WithMethods("GET").AllowAnyHeader()));

// Autenticação (RNF01 - SSO corporativo / Azure AD):
// incluir aqui AddAuthentication().AddMicrosoftIdentityWebApi(...) quando a TI
// liberar o registro do aplicativo, e trocar [AllowAnonymous] por [Authorize] nos controllers.

var app = builder.Build();

// ---------- Pipeline ----------
app.UseExceptionHandler();
app.UseStatusCodePages();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}
else
{
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseCors(PoliticaCors);
app.UseOutputCache();

app.MapControllers();
app.MapHealthChecks("/health");

app.Run();

/// <summary>Nomes das políticas de cache de saída.</summary>
public static class PoliticasCache
{
    public const string Catalogo = "catalogo";
}

// Permite testes de integração com WebApplicationFactory<Program>.
public partial class Program;
