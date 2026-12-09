namespace TrilhasCarreira.Domain.Entities;

/// <summary>Área do mapa (ex.: Lojas e Unidades, Negócios, Ceven).</summary>
public class Area
{
    public int Id { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string? Descricao { get; set; }
    /// <summary>Ordem de exibição no mapa (Lojas e Unidades, Negócios, Ceven).</summary>
    public int Ordem { get; set; }
    public bool Ativa { get; set; } = true;
    public DateTime CriadoEm { get; set; }
    public DateTime? AtualizadoEm { get; set; }

    public ICollection<Trilha> Trilhas { get; set; } = new List<Trilha>();
    public ICollection<Cargo> Cargos { get; set; } = new List<Cargo>();
}

/// <summary>Cargo do catálogo do RH.</summary>
public class Cargo
{
    public int Id { get; set; }
    public int AreaId { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string? Setor { get; set; }
    public bool Lideranca { get; set; }
    public string? CodigoCbo { get; set; }

    /// <summary>
    /// Campo RESTRITO (RH Admin). Usado só no backend para a regra salarial (RN06).
    /// Nunca deve ser mapeado para DTOs do colaborador.
    /// </summary>
    public decimal? SalarioBase { get; set; }

    public string? Missao { get; set; }
    /// <summary>"Atividade e Responsabilidade" da Planilha Mor (frases separadas por ponto).</summary>
    public string? Responsabilidades { get; set; }
    /// <summary>Um requisito por linha.</summary>
    public string? Requisitos { get; set; }
    /// <summary>Uma competência por linha.</summary>
    public string? Competencias { get; set; }
    /// <summary>Indicadores separados por ponto.</summary>
    public string? Indicadores { get; set; }
    public bool Ativo { get; set; } = true;
    public DateTime CriadoEm { get; set; }
    public DateTime? AtualizadoEm { get; set; }

    public Area? Area { get; set; }
    public ICollection<TrilhaEtapa> Etapas { get; set; } = new List<TrilhaEtapa>();
}

/// <summary>Trilha de carreira: sequência ordenada de cargos dentro de uma área.</summary>
public class Trilha
{
    public int Id { get; set; }
    public int AreaId { get; set; }
    public string Nome { get; set; } = string.Empty;
    public string? Descricao { get; set; }
    public bool Ativa { get; set; } = true;
    public DateTime CriadoEm { get; set; }
    public DateTime? AtualizadoEm { get; set; }

    public Area? Area { get; set; }
    public ICollection<TrilhaEtapa> Etapas { get; set; } = new List<TrilhaEtapa>();
}

/// <summary>Posição de um cargo dentro de uma trilha (1 = porta de entrada).</summary>
public class TrilhaEtapa
{
    public int Id { get; set; }
    public int TrilhaId { get; set; }
    public int CargoId { get; set; }
    public int Ordem { get; set; }

    public Trilha? Trilha { get; set; }
    public Cargo? Cargo { get; set; }
}
