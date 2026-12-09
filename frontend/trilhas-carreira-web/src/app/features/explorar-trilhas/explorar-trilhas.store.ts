import { DestroyRef, Injectable, computed, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { Subject, catchError, debounceTime, distinctUntilChanged, firstValueFrom, of, switchMap } from 'rxjs';
import { TrilhasApi } from '../../core/api/trilhas-api';
import { AreaResumo, BuscaCargo, CargoDetalhe, TrilhaDetalhe, TrilhaResumo } from '../../core/models/trilhas';
import { NoTrilha } from './mapa/mapa-carreira';

const TAMANHO_MINIMO_BUSCA = 2;
const CHAVE_FILTRO = 'trilhas.filtroArea';

/**
 * Estado da tela "Explorar novas trilhas" (signals).
 * Fornecido no componente da página: cada visita começa limpa.
 */
@Injectable()
export class ExplorarTrilhasStore {
  private readonly api = inject(TrilhasApi);

  // ---------- estado ----------
  readonly areas = signal<AreaResumo[]>([]);
  readonly carregando = signal(true);
  readonly erro = signal<string | null>(null);

  readonly filtroAreaId = signal<number | null>(lerFiltroSalvo());
  readonly areaAtivaId = signal<number | null>(null);
  readonly trilhasDaArea = signal<TrilhaResumo[]>([]);
  readonly trilhaAberta = signal<TrilhaDetalhe | null>(null);
  readonly cargoSelecionadoId = signal<number | null>(null);
  readonly ficha = signal<CargoDetalhe | null>(null);

  readonly termo = signal('');
  /** null = sem busca ativa. */
  readonly resultadosBusca = signal<BuscaCargo[] | null>(null);

  private readonly cacheTrilhasDaArea = new Map<number, TrilhaResumo[]>();
  private readonly cacheTrilha = new Map<number, TrilhaDetalhe>();
  private readonly consulta$ = new Subject<{ termo: string; areaId: number | null }>();

  // ---------- derivados ----------
  readonly areasVisiveis = computed(() => {
    const filtro = this.filtroAreaId();
    return filtro ? this.areas().filter((a) => a.id === filtro) : this.areas();
  });

  readonly cargosAchados = computed<ReadonlySet<number>>(
    () => new Set((this.resultadosBusca() ?? []).map((r) => r.cargoId)),
  );

  /** O que aparece na coluna de trilhas: resultado da busca ou trilhas da área aberta. */
  readonly nosTrilhas = computed<NoTrilha[]>(() => {
    const resultados = this.resultadosBusca();
    if (resultados) {
      const areasVisiveis = this.areasVisiveis();
      const variasAreas = areasVisiveis.length > 1;
      const nos: NoTrilha[] = [];
      for (const area of areasVisiveis) {
        const porTrilha = new Map<number, BuscaCargo[]>();
        for (const r of resultados.filter((x) => x.areaId === area.id)) {
          porTrilha.set(r.trilhaId, [...(porTrilha.get(r.trilhaId) ?? []), r]);
        }
        [...porTrilha.values()]
          .sort((a, b) => a[0].trilha.localeCompare(b[0].trilha, 'pt-BR'))
          .forEach((itens, i) =>
            nos.push({
              id: itens[0].trilhaId,
              areaId: area.id,
              nome: itens[0].trilha,
              subtitulo: '',
              achados: itens.length,
              grupo: variasAreas && i === 0 ? area.nome : undefined,
            }),
          );
      }
      return nos;
    }
    return this.trilhasDaArea().map((t) => ({
      id: t.id,
      areaId: t.areaId,
      nome: t.nome,
      subtitulo: `${t.quantidadeCargos} ${t.quantidadeCargos === 1 ? 'cargo' : 'cargos'}`,
      achados: 0,
    }));
  });

  readonly tituloTrilhas = computed(() => {
    if (this.resultadosBusca()) return 'Trilhas com o cargo buscado';
    const area = this.areas().find((a) => a.id === this.areaAtivaId());
    return area ? `Trilhas de ${area.nome}` : 'Trilhas';
  });

  /** Só há mensagem quando uma busca não encontra nada; sem área aberta a coluna fica vazia. */
  readonly mensagemTrilhas = computed(() =>
    this.resultadosBusca()?.length === 0 ? 'Nenhum cargo encontrado com esse nome.' : '',
  );

  constructor() {
    this.consulta$
      .pipe(
        debounceTime(300),
        distinctUntilChanged((a, b) => a.termo === b.termo && a.areaId === b.areaId),
        switchMap(({ termo, areaId }) =>
          termo.length < TAMANHO_MINIMO_BUSCA
            ? of(null)
            : this.api.buscarCargos(termo, areaId).pipe(catchError(() => of([] as BuscaCargo[]))),
        ),
        takeUntilDestroyed(inject(DestroyRef)),
      )
      .subscribe((resultados) => this.aplicarBusca(resultados));
  }

  // ---------- ações ----------

  async carregarAreas(): Promise<void> {
    this.carregando.set(true);
    this.erro.set(null);
    try {
      this.areas.set(await firstValueFrom(this.api.listarAreas()));
      const filtro = this.filtroAreaId();
      if (filtro && !this.areas().some((a) => a.id === filtro)) this.definirFiltro(null);
    } catch {
      this.erro.set('Não foi possível carregar as áreas. Verifique sua conexão e tente de novo.');
    } finally {
      this.carregando.set(false);
    }
  }

  definirFiltro(areaId: number | null): void {
    this.filtroAreaId.set(areaId);
    try {
      if (areaId) localStorage.setItem(CHAVE_FILTRO, String(areaId));
      else localStorage.removeItem(CHAVE_FILTRO);
    } catch {
      /* armazenamento indisponível: segue sem lembrar o filtro */
    }
    this.consulta$.next({ termo: this.termo().trim(), areaId });
  }

  irParaInicio(): void {
    if (!this.filtroAreaId()) {
      this.areaAtivaId.set(null);
      this.trilhasDaArea.set([]);
    }
    this.trilhaAberta.set(null);
    this.cargoSelecionadoId.set(null);
  }

  async abrirArea(areaId: number): Promise<void> {
    this.areaAtivaId.set(areaId);
    this.trilhaAberta.set(null);
    this.cargoSelecionadoId.set(null);
    await this.carregarTrilhasDaArea(areaId);
  }

  async abrirTrilha(trilhaId: number): Promise<void> {
    const trilha = await this.obterTrilha(trilhaId);
    if (!trilha) return;
    if (this.areaAtivaId() !== trilha.areaId) {
      this.areaAtivaId.set(trilha.areaId);
      await this.carregarTrilhasDaArea(trilha.areaId);
    }
    this.trilhaAberta.set(trilha);
    this.cargoSelecionadoId.set(null);
  }

  escolherCargo(cargoId: number): void {
    this.cargoSelecionadoId.set(cargoId);
  }

  async carregarFicha(cargoId: number): Promise<CargoDetalhe | null> {
    try {
      return await firstValueFrom(this.api.obterCargo(cargoId, this.trilhaAberta()?.id));
    } catch {
      this.erro.set('Não foi possível abrir a ficha do cargo. Tente de novo.');
      return null;
    }
  }

  buscar(termo: string): void {
    this.termo.set(termo);
    this.consulta$.next({ termo: termo.trim(), areaId: this.filtroAreaId() });
  }

  // ---------- apoio ----------

  private aplicarBusca(resultados: BuscaCargo[] | null): void {
    this.resultadosBusca.set(resultados);
    // Se a trilha aberta não tem o cargo buscado, ela fecha para não ficar solta no mapa.
    const aberta = this.trilhaAberta();
    if (resultados && aberta && !resultados.some((r) => r.trilhaId === aberta.id)) {
      this.trilhaAberta.set(null);
      this.cargoSelecionadoId.set(null);
    }
  }

  private async carregarTrilhasDaArea(areaId: number): Promise<void> {
    let trilhas = this.cacheTrilhasDaArea.get(areaId);
    if (!trilhas) {
      try {
        trilhas = await firstValueFrom(this.api.listarTrilhas(areaId));
        this.cacheTrilhasDaArea.set(areaId, trilhas);
      } catch {
        this.erro.set('Não foi possível carregar as trilhas desta área.');
        trilhas = [];
      }
    }
    if (this.areaAtivaId() === areaId) this.trilhasDaArea.set(trilhas);
  }

  private async obterTrilha(trilhaId: number): Promise<TrilhaDetalhe | null> {
    const emCache = this.cacheTrilha.get(trilhaId);
    if (emCache) return emCache;
    try {
      const trilha = await firstValueFrom(this.api.obterTrilha(trilhaId));
      this.cacheTrilha.set(trilhaId, trilha);
      return trilha;
    } catch {
      this.erro.set('Não foi possível carregar esta trilha.');
      return null;
    }
  }
}

function lerFiltroSalvo(): number | null {
  try {
    const valor = Number(localStorage.getItem(CHAVE_FILTRO));
    return Number.isInteger(valor) && valor > 0 ? valor : null;
  } catch {
    return null;
  }
}
