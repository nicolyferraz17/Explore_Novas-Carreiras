using System.Text;
using Microsoft.EntityFrameworkCore;
using TrilhasCarreira.Application.Abstractions;
using TrilhasCarreira.Domain.Entities;

namespace TrilhasCarreira.Infrastructure.Persistence;

public sealed class TrilhasDbContext(DbContextOptions<TrilhasDbContext> options)
    : DbContext(options), IApplicationDbContext
{
    public const string Schema = "trilhas";

    public DbSet<Area> Areas => Set<Area>();
    public DbSet<Cargo> Cargos => Set<Cargo>();
    public DbSet<Trilha> Trilhas => Set<Trilha>();
    public DbSet<TrilhaEtapa> TrilhaEtapas => Set<TrilhaEtapa>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasDefaultSchema(Schema);
        modelBuilder.HasPostgresExtension("unaccent");
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(TrilhasDbContext).Assembly);
        AplicarSnakeCase(modelBuilder);
    }

    /// <inheritdoc />
    public IQueryable<TrilhaEtapa> FiltrarPorNomeDoCargo(IQueryable<TrilhaEtapa> etapas, string termo)
    {
        if (Database.IsNpgsql())
        {
            // unaccent(nome) ILIKE unaccent('%termo%'): sem acento e sem diferenciar maiúscula.
            var padrao = $"%{EscaparLike(termo)}%";
            return etapas.Where(e => EF.Functions.ILike(EF.Functions.Unaccent(e.Cargo!.Nome), EF.Functions.Unaccent(padrao)));
        }

        // Outros provedores (ex.: InMemory nos testes).
        return etapas.Where(e => e.Cargo!.Nome.Contains(termo));
    }

    /// <summary>Evita que % e _ digitados pelo usuário virem curingas do LIKE.</summary>
    private static string EscaparLike(string texto) =>
        texto.Replace(@"\", @"\\").Replace("%", @"\%").Replace("_", @"\_");

    /// <summary>
    /// Padrão PostgreSQL: tabelas, colunas e restrições em snake_case
    /// (ex.: TrilhaEtapa.CargoId → trilha_etapa.cargo_id), igual ao database/01_schema.sql.
    /// </summary>
    private static void AplicarSnakeCase(ModelBuilder modelBuilder)
    {
        foreach (var entidade in modelBuilder.Model.GetEntityTypes())
        {
            entidade.SetTableName(SnakeCase(entidade.GetTableName()!));

            foreach (var propriedade in entidade.GetProperties())
                propriedade.SetColumnName(SnakeCase(propriedade.GetColumnName()));

            foreach (var chave in entidade.GetKeys())
                chave.SetName(SnakeCase(chave.GetName()!));

            foreach (var fk in entidade.GetForeignKeys())
                fk.SetConstraintName(SnakeCase(fk.GetConstraintName()!));

            foreach (var indice in entidade.GetIndexes())
                indice.SetDatabaseName(SnakeCase(indice.GetDatabaseName()!));
        }
    }

    internal static string SnakeCase(string nome)
    {
        var sb = new StringBuilder(nome.Length + 8);
        for (var i = 0; i < nome.Length; i++)
        {
            var c = nome[i];
            if (char.IsUpper(c))
            {
                if (i > 0 && (char.IsLower(nome[i - 1]) || char.IsDigit(nome[i - 1]))) sb.Append('_');
                sb.Append(char.ToLowerInvariant(c));
            }
            else
            {
                sb.Append(c);
            }
        }
        return sb.ToString();
    }
}
