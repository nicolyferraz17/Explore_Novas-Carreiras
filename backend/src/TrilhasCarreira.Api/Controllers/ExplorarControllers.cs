using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.OutputCaching;
using TrilhasCarreira.Application.Dtos;
using TrilhasCarreira.Application.Services;

namespace TrilhasCarreira.Api.Controllers;

/// <summary>Áreas e as trilhas de cada área.</summary>
[ApiController]
[Route("api/areas")]
[AllowAnonymous] // trocar por [Authorize] quando o SSO estiver configurado (RNF01)
[Produces("application/json")]
public sealed class AreasController(IExplorarTrilhasService servico) : ControllerBase
{
    /// <summary>Lista as áreas que têm pelo menos uma trilha com cargos (RN01).</summary>
    [HttpGet]
    [OutputCache(PolicyName = PoliticasCache.Catalogo)]
    [ProducesResponseType<IReadOnlyList<AreaResumoDto>>(StatusCodes.Status200OK)]
    public async Task<IActionResult> Listar(CancellationToken ct) =>
        Ok(await servico.ListarAreasAsync(ct));

    /// <summary>Lista as trilhas de uma área.</summary>
    [HttpGet("{areaId:int}/trilhas")]
    [OutputCache(PolicyName = PoliticasCache.Catalogo)]
    [ProducesResponseType<IReadOnlyList<TrilhaResumoDto>>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> ListarTrilhas(int areaId, CancellationToken ct)
    {
        var trilhas = await servico.ListarTrilhasDaAreaAsync(areaId, ct);
        return trilhas is null ? NotFound() : Ok(trilhas);
    }
}

/// <summary>Detalhe de uma trilha (cargos em ordem).</summary>
[ApiController]
[Route("api/trilhas")]
[AllowAnonymous]
[Produces("application/json")]
public sealed class TrilhasController(IExplorarTrilhasService servico) : ControllerBase
{
    [HttpGet("{trilhaId:int}")]
    [OutputCache(PolicyName = PoliticasCache.Catalogo)]
    [ProducesResponseType<TrilhaDetalheDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Obter(int trilhaId, CancellationToken ct)
    {
        var trilha = await servico.ObterTrilhaAsync(trilhaId, ct);
        return trilha is null ? NotFound() : Ok(trilha);
    }
}

/// <summary>Ficha do cargo e busca.</summary>
[ApiController]
[Route("api/cargos")]
[AllowAnonymous]
[Produces("application/json")]
public sealed class CargosController(IExplorarTrilhasService servico) : ControllerBase
{
    /// <summary>Ficha do cargo, com a posição dele na trilha.</summary>
    [HttpGet("{cargoId:int}")]
    [OutputCache(PolicyName = PoliticasCache.Catalogo, VaryByQueryKeys = new[] { "trilhaId" })]
    [ProducesResponseType<CargoDetalheDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Obter(int cargoId, [FromQuery] int? trilhaId, CancellationToken ct)
    {
        var cargo = await servico.ObterCargoAsync(cargoId, trilhaId, ct);
        return cargo is null ? NotFound() : Ok(cargo);
    }

    /// <summary>Busca cargos pelo nome (sem diferenciar acento e maiúscula).</summary>
    [HttpGet("busca")]
    [ProducesResponseType<IReadOnlyList<BuscaCargoDto>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Buscar([FromQuery] string? termo, [FromQuery] int? areaId, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(termo) || termo.Trim().Length < ExplorarTrilhasService.TamanhoMinimoBusca)
        {
            ModelState.AddModelError(nameof(termo),
                $"Digite pelo menos {ExplorarTrilhasService.TamanhoMinimoBusca} letras para buscar.");
            return ValidationProblem(ModelState);
        }

        return Ok(await servico.BuscarCargosAsync(termo, areaId, ct));
    }
}
