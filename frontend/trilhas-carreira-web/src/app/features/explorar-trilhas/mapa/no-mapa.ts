import { ChangeDetectionStrategy, Component, input } from '@angular/core';

export type VarianteNo = 'raiz' | 'area' | 'trilha' | 'cargo';

/**
 * Nó clicável do mapa mental (Início, Área, Trilha ou Cargo).
 * É um <button> de verdade: navegável por teclado e lido por leitores de tela (RNF04).
 * A bolinha à esquerda é o ponto onde o galho chega e onde o carrinho estaciona.
 */
@Component({
  selector: 'button[appNoMapa]',
  changeDetection: ChangeDetectionStrategy.OnPush,
  host: {
    type: 'button',
    class: 'no',
    '[attr.data-k]': 'chave()',
    '[attr.aria-current]': 'atual() ? "step" : null',
    '[class.no--raiz]': 'variante() === "raiz"',
    '[class.no--area]': 'variante() === "area"',
    '[class.no--trilha]': 'variante() === "trilha"',
    '[class.is-rota]': 'rota()',
    '[class.is-feito]': 'feito()',
    '[class.is-atual]': 'atual()',
    '[class.is-achado]': 'achado()',
  },
  template: `
    <span class="no__dot" aria-hidden="true"></span>
    <span class="no__titulo">{{ titulo() }}</span>
    @if (subtitulo()) {
      <span class="no__sub">{{ subtitulo() }}</span>
    }
    <span class="no__tags"><ng-content /></span>
  `,
  styleUrl: './no-mapa.scss',
})
export class NoMapa {
  /** Chave única do nó no mapa: r | a:{id} | t:{id} | c:{id}. */
  readonly chave = input.required<string>();
  readonly titulo = input.required<string>();
  readonly subtitulo = input<string | null>(null);
  readonly variante = input<VarianteNo>('cargo');
  readonly rota = input(false);
  readonly feito = input(false);
  readonly atual = input(false);
  readonly achado = input(false);
}
