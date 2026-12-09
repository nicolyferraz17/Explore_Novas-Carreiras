namespace TrilhasCarreira.Application.Dtos;

// DTOs da tela "Explorar novas trilhas" (perfil Colaborador).
// IMPORTANTE (RN06 / RNF01): nenhum DTO deste arquivo pode ter salário.
// O teste DtosNaoExpoemSalarioTests garante isso.

/// <summary>Área com a quantidade de trilhas e cargos visíveis (RN01).</summary>
public sealed record AreaResumoDto(int Id, string Nome, int QuantidadeTrilhas, int QuantidadeCargos);

/// <summary>Trilha listada dentro de uma área.</summary>
public sealed record TrilhaResumoDto(int Id, int AreaId, string Nome, int QuantidadeCargos);

/// <summary>Cargo em forma resumida (nós do mapa e links de navegação).</summary>
public sealed record CargoResumoDto(int Id, string Nome, bool Lideranca);

/// <summary>Uma etapa da trilha. ProximoPassoCargoId já vem validado pela RN06.</summary>
public sealed record EtapaTrilhaDto(int Ordem, int CargoId, string Cargo, bool Lideranca, int? ProximoPassoCargoId);

/// <summary>Trilha completa, do cargo de entrada ao topo.</summary>
public sealed record TrilhaDetalheDto(int Id, int AreaId, string Area, string Nome, IReadOnlyList<EtapaTrilhaDto> Etapas);

/// <summary>Onde o cargo está na trilha e quais são os vizinhos.</summary>
public sealed record PosicaoNaTrilhaDto(
    int TrilhaId,
    string Trilha,
    int Etapa,
    int TotalEtapas,
    CargoResumoDto? EtapaAnterior,
    CargoResumoDto? EtapaSeguinte,
    CargoResumoDto? ProximoPasso);

/// <summary>
/// Ficha do cargo aberta no pop-up: Responsabilidades, Requisitos,
/// Competências e Indicadores de resultado.
/// </summary>
public sealed record CargoDetalheDto(
    int Id,
    string Nome,
    int AreaId,
    string Area,
    string? Setor,
    bool Lideranca,
    IReadOnlyList<string> Responsabilidades,
    IReadOnlyList<string> Requisitos,
    IReadOnlyList<string> Competencias,
    IReadOnlyList<string> Indicadores,
    PosicaoNaTrilhaDto? Posicao);

/// <summary>Resultado da busca de cargos.</summary>
public sealed record BuscaCargoDto(int CargoId, string Cargo, int AreaId, string Area, int TrilhaId, string Trilha, int Ordem);
