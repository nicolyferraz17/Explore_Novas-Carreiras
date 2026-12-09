using Microsoft.EntityFrameworkCore;
using TrilhasCarreira.Domain.Entities;

namespace TrilhasCarreira.Application.Abstractions;

/// <summary>
/// Contrato de acesso a dados usado pela camada de aplicação.
/// Implementado pela Infrastructure (TrilhasDbContext), o que mantém a
/// aplicação independente do provedor (PostgreSQL em produção, InMemory nos testes).
/// </summary>
public interface IApplicationDbContext
{
    DbSet<Area> Areas { get; }
    DbSet<Cargo> Cargos { get; }
    DbSet<Trilha> Trilhas { get; }
    DbSet<TrilhaEtapa> TrilhaEtapas { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);

    /// <summary>
    /// Filtra as etapas pelo nome do cargo, sem diferenciar acento nem maiúscula.
    /// Fica na Infrastructure porque depende do banco (no PostgreSQL: unaccent + ILIKE).
    /// </summary>
    IQueryable<TrilhaEtapa> FiltrarPorNomeDoCargo(IQueryable<TrilhaEtapa> etapas, string termo);
}
