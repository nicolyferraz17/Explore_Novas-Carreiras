import {
  ChangeDetectionStrategy,
  Component,
  DestroyRef,
  ElementRef,
  ViewEncapsulation,
  afterNextRender,
  afterRenderEffect,
  computed,
  inject,
  input,
  output,
  viewChild,
} from '@angular/core';
import { AreaResumo, TrilhaDetalhe } from '../../../core/models/trilhas';
import { Carro } from '../carro/carro';
import {
  Ancora,
  Ponto,
  Pose,
  Viagem,
  amostrarCurva,
  amostrarReta,
  caminhoSvgCurva,
  caminhoSvgReta,
  percorrer,
} from './geometria';
import { NoMapa } from './no-mapa';

/** Trilha exibida na 3ª coluna (vinda da área aberta ou da busca). */
export interface NoTrilha {
  id: number;
  areaId: number;
  nome: string;
  subtitulo: string;
  achados: number;
  /** Quando preenchido, mostra um rótulo de grupo antes da trilha (busca em várias áreas). */
  grupo?: string;
}

const aguardarRender = () =>
  new Promise<void>((r) => requestAnimationFrame(() => requestAnimationFrame(() => r())));

/**
 * Mapa mental: Mundo Glass → Áreas (Lojas e Unidades, Negócios) → Trilhas → Cargos.
 * Desenha os galhos (SVG) entre os nós e anima o carrinho pelo caminho
 * a cada clique. Não guarda estado de negócio: recebe tudo por inputs.
 */
@Component({
  selector: 'app-mapa-carreira',
  imports: [NoMapa, Carro],
  changeDetection: ChangeDetectionStrategy.OnPush,
  // Sem encapsulamento: os <path> do SVG são criados via código e precisam dos estilos.
  encapsulation: ViewEncapsulation.None,
  templateUrl: './mapa-carreira.html',
  styleUrl: './mapa-carreira.scss',
})
export class MapaCarreira {
  // ---------- entradas ----------
  readonly areas = input.required<AreaResumo[]>();
  readonly areaAtivaId = input<number | null>(null);
  readonly trilhas = input<NoTrilha[]>([]);
  readonly tituloTrilhas = input('Trilhas');
  /** Mensagem quando a coluna de trilhas fica vazia (ex.: busca sem resultado). Vazia = coluna some. */
  readonly mensagemTrilhas = input('');
  readonly trilhaAtivaId = input<number | null>(null);
  readonly trilhaAberta = input<TrilhaDetalhe | null>(null);
  readonly cargoSelecionadoId = input<number | null>(null);
  readonly cargosAchados = input<ReadonlySet<number>>(new Set());

  // ---------- saídas (cliques) ----------
  readonly inicio = output<void>();
  readonly area = output<number>();
  readonly trilha = output<number>();
  readonly cargo = output<number>();

  private readonly tela = viewChild.required<ElementRef<HTMLElement>>('tela');
  private readonly svg = viewChild.required<ElementRef<SVGSVGElement>>('linhas');
  private readonly carro = viewChild.required(Carro, { read: ElementRef });

  /** Índice do cargo escolhido dentro da trilha aberta. */
  protected readonly indiceSelecionado = computed(() => {
    const t = this.trilhaAberta();
    const id = this.cargoSelecionadoId();
    return t && id ? t.etapas.findIndex((e) => e.cargoId === id) : -1;
  });

  /** Próximo passo liberado pela RN06 para o cargo escolhido. */
  protected readonly proximoPassoId = computed(() => {
    const t = this.trilhaAberta();
    const i = this.indiceSelecionado();
    return t && i >= 0 ? t.etapas[i].proximoPassoCargoId : null;
  });

  /** Nó onde o carrinho deve estar com o estado atual. */
  private readonly alvo = computed(() => {
    if (this.cargoSelecionadoId()) return `c:${this.cargoSelecionadoId()}`;
    if (this.trilhaAtivaId()) return `t:${this.trilhaAtivaId()}`;
    if (this.areaAtivaId()) return `a:${this.areaAtivaId()}`;
    return 'r';
  });

  private ancoras = new Map<string, Ancora>();
  private carAnc: string[] = ['r'];
  private viagem: Viagem | null = null;
  private viagemEmCurso: Promise<unknown> = Promise.resolve();
  private virado = false;

  constructor() {
    // Redesenha os galhos sempre que o conteúdo do mapa muda.
    afterRenderEffect(() => {
      this.areas();
      this.trilhas();
      this.trilhaAberta();
      this.cargoSelecionadoId();
      this.areaAtivaId();
      this.trilhaAtivaId();
      this.redesenhar();
    });

    // E também quando o tamanho muda (janela, fonte carregada etc.).
    const destroyRef = inject(DestroyRef);
    afterNextRender(() => {
      const observador = new ResizeObserver(() => this.redesenhar());
      observador.observe(this.tela().nativeElement);
      destroyRef.onDestroy(() => observador.disconnect());
      document.fonts?.ready.then(() => this.redesenhar());
    });
  }

  /**
   * Leva o carrinho até `alvo`. Primeiro volta pelos galhos até o ponto em comum,
   * aplica a mudança de estado (que pode abrir novas colunas), espera a tela
   * renderizar e então segue até o destino.
   * @returns true se chegou; false se outra viagem começou no meio do caminho.
   */
  async dirigirPara(alvo: string, mudanca: () => unknown): Promise<boolean> {
    if (this.viagem) {
      this.viagem.cancelada = true;
      await this.viagemEmCurso;
    }
    const destino = this.ancestrais(alvo);
    let comum = 0;
    while (comum < this.carAnc.length && comum < destino.length && this.carAnc[comum] === destino[comum]) comum++;
    comum = Math.max(comum, 1);

    const viagem: Viagem = { cancelada: false };
    this.viagem = viagem;

    const execucao = (async () => {
      const subida: Ponto[] = [];
      for (let i = this.carAnc.length - 1; i >= comum; i--) {
        subida.push(...this.trecho(this.carAnc[i - 1], this.carAnc[i]).reverse());
      }
      await percorrer(subida, viagem, (p) => this.posicionar(p));

      await mudanca();
      this.carAnc = destino.slice(0, comum);
      await aguardarRender();
      this.medir();

      const descida: Ponto[] = [];
      for (let i = comum; i < destino.length; i++) descida.push(...this.trecho(destino[i - 1], destino[i]));
      await percorrer(descida, viagem, (p) => this.posicionar(p));

      this.carAnc = destino;
      if (this.viagem === viagem) this.viagem = null;
      this.redesenhar();
      if (!viagem.cancelada) {
        this.tela()
          .nativeElement.querySelector(`[data-k="${CSS.escape(alvo)}"]`)
          ?.scrollIntoView({ behavior: 'smooth', block: 'nearest', inline: 'nearest' });
      }
      return !viagem.cancelada;
    })();

    this.viagemEmCurso = execucao;
    return execucao;
  }

  // ---------- árvore ----------

  /** Caminho do Início até o nó `k`, usando o que está na tela agora. */
  private ancestrais(k: string): string[] {
    if (k === 'r') return ['r'];
    const [tipo, valor] = [k[0], Number(k.slice(2))];
    if (tipo === 'a') return ['r', k];
    if (tipo === 't') {
      const areaId = this.trilhas().find((t) => t.id === valor)?.areaId ?? this.trilhaAberta()?.areaId;
      return areaId ? ['r', `a:${areaId}`, k] : ['r'];
    }
    const t = this.trilhaAberta();
    const i = t?.etapas.findIndex((e) => e.cargoId === valor) ?? -1;
    if (!t || i < 0) return ['r'];
    return ['r', `a:${t.areaId}`, `t:${t.id}`, ...t.etapas.slice(0, i + 1).map((e) => `c:${e.cargoId}`)];
  }

  private ehCadeia(pai: string, filho: string): boolean {
    return pai.startsWith('c:') && filho.startsWith('c:');
  }

  // ---------- desenho ----------

  private medir(): void {
    this.ancoras.clear();
    const base = this.tela().nativeElement.getBoundingClientRect();
    this.tela()
      .nativeElement.querySelectorAll<HTMLElement>('[data-k]')
      .forEach((el) => {
        const r = el.getBoundingClientRect();
        const d = el.querySelector('.no__dot')?.getBoundingClientRect() ?? r;
        this.ancoras.set(el.dataset['k']!, {
          dotX: d.left - base.left + d.width / 2,
          dotY: d.top - base.top + d.height / 2,
          direitaX: r.right - base.left,
          direitaY: r.top - base.top + r.height / 2,
        });
      });
  }

  /** Pontos do galho pai → filho (para a animação). */
  private trecho(pai: string, filho: string): Ponto[] {
    const a = this.ancoras.get(pai);
    const b = this.ancoras.get(filho);
    if (!a || !b) return [];
    if (this.ehCadeia(pai, filho)) return amostrarReta([a.dotX, a.dotY], [b.dotX, b.dotY]);
    return [
      ...amostrarReta([a.dotX, a.dotY], [a.direitaX, a.direitaY]),
      ...amostrarCurva([a.direitaX, a.direitaY], [b.dotX, b.dotY]),
    ];
  }

  private redesenhar(): void {
    this.medir();
    const rota = new Set(this.ancestrais(this.alvo()));
    const indice = this.indiceSelecionado();
    const etapas = this.trilhaAberta()?.etapas ?? [];
    let galhos = '';
    let estrada = '';

    for (const k of this.ancoras.keys()) {
      if (k === 'r') continue;
      const cadeia = this.ancestrais(k);
      const pai = cadeia[cadeia.length - 2];
      const a = this.ancoras.get(pai);
      const b = this.ancoras.get(k)!;
      if (!a) continue;
      const naRota = rota.has(k) && rota.has(pai);

      if (this.ehCadeia(pai, k)) {
        const d = caminhoSvgReta([a.dotX, a.dotY], [b.dotX, b.dotY]);
        const posicao = etapas.findIndex((e) => `c:${e.cargoId}` === k);
        galhos += `<path class="mapa__cadeia${posicao <= indice ? ' is-feito' : ''}" d="${d}"/>`;
        if (naRota) estrada += `<path class="mapa__estrada" d="${d}"/><path class="mapa__faixa" d="${d}"/>`;
        continue;
      }
      const d = caminhoSvgCurva([a.direitaX, a.direitaY], [b.dotX, b.dotY]);
      if (naRota) estrada += `<path class="mapa__estrada" d="${d}"/><path class="mapa__faixa" d="${d}"/>`;
      else galhos += `<path class="mapa__galho" d="${d}"/>`;
    }
    this.svg().nativeElement.innerHTML = galhos + estrada;

    if (!this.viagem) {
      // Se o nó onde o carro estava sumiu (ex.: busca), ele volta para o alvo atual.
      if (!this.ancoras.has(this.carAnc[this.carAnc.length - 1])) this.carAnc = this.ancestrais(this.alvo());
      this.estacionar();
    }
  }

  private estacionar(): void {
    const ancora = this.ancoras.get(this.carAnc[this.carAnc.length - 1]) ?? this.ancoras.get('r');
    if (ancora) this.posicionar({ x: ancora.dotX, y: ancora.dotY, angulo: 0, virado: this.virado });
  }

  private posicionar(p: Pose): void {
    this.virado = p.virado;
    this.carro().nativeElement.style.transform =
      `translate(${p.x - 22}px, ${p.y - 14}px) rotate(${p.angulo}deg) scaleX(${p.virado ? -1 : 1})`;
  }
}
