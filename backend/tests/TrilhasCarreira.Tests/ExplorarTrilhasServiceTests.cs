using System.Reflection;
using Microsoft.EntityFrameworkCore;
using TrilhasCarreira.Application.Dtos;
using TrilhasCarreira.Application.Services;
using TrilhasCarreira.Domain.Entities;
using TrilhasCarreira.Infrastructure.Persistence;

namespace TrilhasCarreira.Tests;

public class ExplorarTrilhasServiceTests
{
    private static TrilhasDbContext CriarContexto()
    {
        var options = new DbContextOptionsBuilder<TrilhasDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options;
        var db = new TrilhasDbContext(options);

        var vendas = new Area { Id = 1, Nome = "Ceven", Ordem = 3 };
        var semTrilha = new Area { Id = 2, Nome = "Área sem trilha", Ordem = 1 };
        db.Areas.AddRange(vendas, semTrilha);

        db.Cargos.AddRange(
            new Cargo
            {
                Id = 1, AreaId = 1, Nome = "Agente de Televendas", SalarioBase = 1736m,
                Responsabilidades = "Realizar vendas ativas por telefone. Registrar os pedidos no sistema.",
                Requisitos = "• Ensino Médio completo;\n• Boa comunicação",
                Competencias = "• Empatia;\n• Foco em resultados.",
            },
            new Cargo { Id = 2, AreaId = 1, Nome = "Consultor Comercial", SalarioBase = 2217m },
            new Cargo { Id = 3, AreaId = 1, Nome = "Supervisor de Vendas", SalarioBase = 2000m, Lideranca = true },
            new Cargo { Id = 4, AreaId = 2, Nome = "Cargo solto", SalarioBase = 1000m });

        var trilha = new Trilha { Id = 10, AreaId = 1, Nome = "Vendas (Ceven)" };
        db.Trilhas.Add(trilha);
        db.TrilhaEtapas.AddRange(
            new TrilhaEtapa { TrilhaId = 10, CargoId = 1, Ordem = 1 },
            new TrilhaEtapa { TrilhaId = 10, CargoId = 2, Ordem = 2 },
            new TrilhaEtapa { TrilhaId = 10, CargoId = 3, Ordem = 3 });

        db.SaveChanges();
        return db;
    }

    [Fact]
    public async Task ListarAreas_mostra_so_areas_com_trilha_RN01()
    {
        await using var db = CriarContexto();
        var areas = await new ExplorarTrilhasService(db).ListarAreasAsync();

        var area = Assert.Single(areas);
        Assert.Equal("Ceven", area.Nome);
        Assert.Equal(1, area.QuantidadeTrilhas);
        Assert.Equal(3, area.QuantidadeCargos);
    }

    [Fact]
    public async Task ObterTrilha_calcula_proximo_passo_pela_RN06()
    {
        await using var db = CriarContexto();
        var trilha = await new ExplorarTrilhasService(db).ObterTrilhaAsync(10);

        Assert.NotNull(trilha);
        Assert.Equal(new[] { 1, 2, 3 }, trilha.Etapas.Select(e => e.CargoId));
        Assert.Equal(2, trilha.Etapas[0].ProximoPassoCargoId);   // 1736 → 2217: liberado
        Assert.Null(trilha.Etapas[1].ProximoPassoCargoId);       // 2217 → 2000: bloqueado
        Assert.Null(trilha.Etapas[2].ProximoPassoCargoId);       // topo da trilha
    }

    [Fact]
    public async Task ObterCargo_traz_posicao_e_as_quatro_secoes_da_ficha()
    {
        await using var db = CriarContexto();
        var cargo = await new ExplorarTrilhasService(db).ObterCargoAsync(1, null);

        Assert.NotNull(cargo);
        Assert.Equal(new[] { "Realizar vendas ativas por telefone", "Registrar os pedidos no sistema" }, cargo.Responsabilidades);
        Assert.Equal(new[] { "Ensino Médio completo", "Boa comunicação" }, cargo.Requisitos);
        Assert.Equal(new[] { "Empatia", "Foco em resultados" }, cargo.Competencias);
        Assert.NotNull(cargo.Posicao);
        Assert.Equal(1, cargo.Posicao.Etapa);
        Assert.Equal(3, cargo.Posicao.TotalEtapas);
        Assert.Null(cargo.Posicao.EtapaAnterior);
        Assert.Equal(2, cargo.Posicao.ProximoPasso?.Id);
    }

    [Fact]
    public async Task ObterCargo_fora_de_trilha_nao_aparece_RN01()
    {
        await using var db = CriarContexto();
        Assert.Null(await new ExplorarTrilhasService(db).ObterCargoAsync(4, null));
    }

    [Fact]
    public async Task Buscar_exige_termo_minimo()
    {
        await using var db = CriarContexto();
        var servico = new ExplorarTrilhasService(db);

        Assert.Empty(await servico.BuscarCargosAsync("a", null));
        var achados = await servico.BuscarCargosAsync("Supervisor", null);
        Assert.Equal("Supervisor de Vendas", Assert.Single(achados).Cargo);
    }

    [Theory]
    [InlineData("TrilhaEtapa", "trilha_etapa")]
    [InlineData("SalarioBase", "salario_base")]
    [InlineData("UQ_Cargo_Area_Nome", "uq_cargo_area_nome")]
    [InlineData("IX_TrilhaEtapa_CargoId", "ix_trilha_etapa_cargo_id")]
    public void Nomes_seguem_o_padrao_snake_case_do_PostgreSQL(string nome, string esperado) =>
        Assert.Equal(esperado, TrilhasDbContext.SnakeCase(nome));

    /// <summary>RN06 / RNF01: nenhum DTO enviado ao colaborador pode ter salário.</summary>
    [Fact]
    public void Dtos_nao_expoem_salario()
    {
        var propriedadesComSalario = typeof(AreaResumoDto).Assembly.GetTypes()
            .Where(t => t.Namespace == typeof(AreaResumoDto).Namespace)
            .SelectMany(t => t.GetProperties(BindingFlags.Public | BindingFlags.Instance))
            .Where(p => p.Name.Contains("Salario", StringComparison.OrdinalIgnoreCase))
            .Select(p => $"{p.DeclaringType?.Name}.{p.Name}");

        Assert.Empty(propriedadesComSalario);
    }
}
