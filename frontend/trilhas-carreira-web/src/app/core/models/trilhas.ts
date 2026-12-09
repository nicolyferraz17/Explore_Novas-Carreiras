// Contratos da API REST (JSON em camelCase), espelhando os DTOs do backend.
// Nenhum contrato tem salário: a regra salarial (RN06) roda só no backend.

export interface AreaResumo {
  id: number;
  nome: string;
  quantidadeTrilhas: number;
  quantidadeCargos: number;
}

export interface TrilhaResumo {
  id: number;
  areaId: number;
  nome: string;
  quantidadeCargos: number;
}

export interface CargoResumo {
  id: number;
  nome: string;
  lideranca: boolean;
}

export interface EtapaTrilha {
  ordem: number;
  cargoId: number;
  cargo: string;
  lideranca: boolean;
  /** Próximo passo já validado pela RN06; null quando não há conexão liberada. */
  proximoPassoCargoId: number | null;
}

export interface TrilhaDetalhe {
  id: number;
  areaId: number;
  area: string;
  nome: string;
  etapas: EtapaTrilha[];
}

export interface PosicaoNaTrilha {
  trilhaId: number;
  trilha: string;
  etapa: number;
  totalEtapas: number;
  etapaAnterior: CargoResumo | null;
  etapaSeguinte: CargoResumo | null;
  proximoPasso: CargoResumo | null;
}

export interface CargoDetalhe {
  id: number;
  nome: string;
  areaId: number;
  area: string;
  setor: string | null;
  lideranca: boolean;
  responsabilidades: string[];
  requisitos: string[];
  competencias: string[];
  indicadores: string[];
  posicao: PosicaoNaTrilha | null;
}

export interface BuscaCargo {
  cargoId: number;
  cargo: string;
  areaId: number;
  area: string;
  trilhaId: number;
  trilha: string;
  ordem: number;
}
