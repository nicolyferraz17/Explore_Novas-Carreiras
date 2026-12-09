using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using TrilhasCarreira.Application.Abstractions;
using TrilhasCarreira.Application.Common;
using TrilhasCarreira.Application.Dtos;
using TrilhasCarreira.Domain.Rules;

namespace TrilhasCarreira.Application.Services;

/// <summary>Casos de uso da tela "Explorar novas trilhas".</summary>
public interface IExplorarTrilhasService
{
    Task<IReadOnlyList<AreaResumoDto>> ListarAreasAsync(CancellationToken ct = default);

    /// <summary>Devolve null quando a área não existe ou está inativa.</summary>
    Task<IReadOnlyList<TrilhaResumoDto>?> ListarTrilhasDaAreaAsync(int areaId, CancellationToken ct = default);

    Task<TrilhaDetalheDto?> ObterTrilhaAsync(int trilhaId, CancellationToken ct = default);

    /// <summary>Ficha do cargo. Sem <paramref name="trilhaId"/>, usa a primeira trilha ativa do cargo.</summary>
    Task<CargoDetalheDto?> ObterCargoAsync(int cargoId, int? trilhaId, CancellationToken ct = default);

    Task<IReadOnlyList<BuscaCargoDto>> BuscarCargosAsync(string termo, int? areaId, CancellationToken ct = default);
}

public sealed class ExplorarTrilhasService(IApplicationDbContext db) : IExplorarTrilhasService
{
    public const int TamanhoMinimoBusca = 2;
    private const int LimiteBusca = 50;

    public async Task<IReadOnlyList<AreaResumoDto>> ListarAreasAsync(CancellationToken ct = default)
    {
        var areas = await db.Areas.AsNoTracking()
            .Where(a => a.Ativa)
            .Select(a => new
            {
                a.Id,
                a.Nome,
                a.Ordem,
                Trilhas = a.Trilhas.Count(t => t.Ativa && t.Etapas.Any(e => e.Cargo!.Ativo)),
                Cargos = a.Trilhas.Where(t => t.Ativa)
                    .SelectMany(t => t.Etapas)
                    .Where(e => e.Cargo!.Ativo)
                    .Select(e => e.CargoId)
                    .Distinct()
                    .Count()
            })
            .ToListAsync(ct);

        // RN01: área sem trilha com cargos não aparece no mapa.
        return areas
            .Where(a => a.Trilhas > 0)
            .OrderBy(a => a.Ordem)
            .ThenBy(a => a.Nome, StringComparer.CurrentCulture)
            .Select(a => new AreaResumoDto(a.Id, a.Nome, a.Trilhas, a.Cargos))
            .ToList();
    }

    public async Task<IReadOnlyList<TrilhaResumoDto>?> ListarTrilhasDaAreaAsync(int areaId, CancellationToken ct = default)
    {
        var areaExiste = await db.Areas.AsNoTracking().AnyAsync(a => a.Id == areaId && a.Ativa, ct);
        if (!areaExiste) return null;

        var trilhas = await db.Trilhas.AsNoTracking()
            .Where(t => t.AreaId == areaId && t.Ativa)
            .Select(t => new { t.Id, t.AreaId, t.Nome, Quantidade = t.Etapas.Count(e => e.Cargo!.Ativo) })
            .Where(t => t.Quantidade > 0)
            .ToListAsync(ct);

        return trilhas
            .OrderBy(t => t.Nome, StringComparer.CurrentCulture)
            .Select(t => new TrilhaResumoDto(t.Id, t.AreaId, t.Nome, t.Quantidade))
            .ToList();
    }

    public async Task<TrilhaDetalheDto?> ObterTrilhaAsync(int trilhaId, CancellationToken ct = default)
    {
        var trilha = await CarregarTrilhaAsync(trilhaId, ct);
        if (trilha is null || trilha.Etapas.Count == 0) return null;

        var salarios = trilha.Etapas.Select(e => e.SalarioBase).ToList();
        var etapas = trilha.Etapas
            .Select((e, i) =>
            {
                var proximo = RegraSalarial.ProximoPasso(salarios, i);
                return new EtapaTrilhaDto(e.Ordem, e.CargoId, e.Cargo, e.Lideranca,
                    proximo is null ? null : trilha.Etapas[proximo.Value].CargoId);
            })
            .ToList();

        return new TrilhaDetalheDto(trilha.Id, trilha.AreaId, trilha.Area, trilha.Nome, etapas);
    }

    public async Task<CargoDetalheDto?> ObterCargoAsync(int cargoId, int? trilhaId, CancellationToken ct = default)
    {
        var cargo = await db.Cargos.AsNoTracking()
            .Where(c => c.Id == cargoId && c.Ativo)
            .Select(c => new
            {
                c.Id, c.Nome, c.AreaId, Area = c.Area!.Nome, c.Setor, c.Lideranca,
                c.Responsabilidades, c.Requisitos, c.Competencias, c.Indicadores
            })
            .FirstOrDefaultAsync(ct);
        if (cargo is null) return null;

        var idTrilha = trilhaId ?? await db.TrilhaEtapas.AsNoTracking()
            .Where(e => e.CargoId == cargoId && e.Trilha!.Ativa)
            .OrderBy(e => e.TrilhaId)
            .Select(e => (int?)e.TrilhaId)
            .FirstOrDefaultAsync(ct);

        // RN01: cargo fora de trilha não aparece para o colaborador.
        if (idTrilha is null) return null;

        var trilha = await CarregarTrilhaAsync(idTrilha.Value, ct);
        var indice = trilha?.Etapas.FindIndex(e => e.CargoId == cargoId) ?? -1;
        if (trilha is null || indice < 0) return null;

        var etapas = trilha.Etapas;
        var proximo = RegraSalarial.ProximoPasso(etapas.Select(e => e.SalarioBase).ToList(), indice);
        var posicao = new PosicaoNaTrilhaDto(
            trilha.Id,
            trilha.Nome,
            Etapa: indice + 1,
            TotalEtapas: etapas.Count,
            EtapaAnterior: indice > 0 ? Resumo(etapas[indice - 1]) : null,
            EtapaSeguinte: indice < etapas.Count - 1 ? Resumo(etapas[indice + 1]) : null,
            ProximoPasso: proximo is null ? null : Resumo(etapas[proximo.Value]));

        return new CargoDetalheDto(
            cargo.Id, cargo.Nome, cargo.AreaId, cargo.Area, cargo.Setor, cargo.Lideranca,
            TextoCargo.Responsabilidades(cargo.Responsabilidades),
            TextoCargo.Requisitos(cargo.Requisitos),
            TextoCargo.Competencias(cargo.Competencias),
            TextoCargo.Indicadores(cargo.Indicadores),
            posicao);
    }

    public async Task<IReadOnlyList<BuscaCargoDto>> BuscarCargosAsync(string termo, int? areaId, CancellationToken ct = default)
    {
        termo = (termo ?? string.Empty).Trim();
        if (termo.Length < TamanhoMinimoBusca) return [];

        // "lider" encontra "Líder": a comparação sem acento fica a cargo do banco.
        var consulta = db.FiltrarPorNomeDoCargo(
            db.TrilhaEtapas.AsNoTracking().Where(e => e.Cargo!.Ativo && e.Trilha!.Ativa && e.Trilha.Area!.Ativa),
            termo);

        if (areaId.HasValue)
            consulta = consulta.Where(e => e.Trilha!.AreaId == areaId.Value);

        return await consulta
            .OrderBy(e => e.Cargo!.Nome)
            .Take(LimiteBusca)
            .Select(e => new BuscaCargoDto(e.CargoId, e.Cargo!.Nome, e.Trilha!.AreaId, e.Trilha.Area!.Nome, e.TrilhaId, e.Trilha.Nome, e.Ordem))
            .ToListAsync(ct);
    }

    // ---------- apoio ----------

    private sealed record EtapaInterna(int Ordem, int CargoId, string Cargo, bool Lideranca, decimal? SalarioBase);

    private sealed record TrilhaCarregada(int Id, int AreaId, string Area, string Nome, List<EtapaInterna> Etapas);

    /// <summary>Carrega a trilha com as etapas em ordem. O salário fica só aqui dentro.</summary>
    private Task<TrilhaCarregada?> CarregarTrilhaAsync(int trilhaId, CancellationToken ct) =>
        db.Trilhas.AsNoTracking()
            .Where(t => t.Id == trilhaId && t.Ativa && t.Area!.Ativa)
            .Select(t => new TrilhaCarregada(
                t.Id,
                t.AreaId,
                t.Area!.Nome,
                t.Nome,
                t.Etapas
                    .Where(e => e.Cargo!.Ativo)
                    .OrderBy(e => e.Ordem)
                    .Select(e => new EtapaInterna(e.Ordem, e.CargoId, e.Cargo!.Nome, e.Cargo.Lideranca, e.Cargo.SalarioBase))
                    .ToList()))
            .FirstOrDefaultAsync(ct);

    private static CargoResumoDto Resumo(EtapaInterna e) => new(e.CargoId, e.Cargo, e.Lideranca);
}

public static class ApplicationServiceCollectionExtensions
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<IExplorarTrilhasService, ExplorarTrilhasService>();
        return services;
    }
}
