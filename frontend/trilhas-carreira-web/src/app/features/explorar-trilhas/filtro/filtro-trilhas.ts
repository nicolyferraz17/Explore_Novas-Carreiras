import { ChangeDetectionStrategy, Component, computed, input, output } from '@angular/core';
import { AreaResumo } from '../../../core/models/trilhas';

/** Barra de filtros: chips de área + campo de busca de cargo. */
@Component({
  selector: 'app-filtro-trilhas',
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <section class="filtro" aria-label="Filtros">
      <span class="filtro__rotulo" id="rotulo-area">Área</span>
      <div class="filtro__chips" role="group" aria-labelledby="rotulo-area">
        <button type="button" class="chip" [attr.aria-pressed]="filtroAreaId() === null" (click)="filtro.emit(null)">
          Todas <b>{{ totalCargos() }}</b>
        </button>
        @for (a of areas(); track a.id) {
          <button type="button" class="chip" [attr.aria-pressed]="filtroAreaId() === a.id" (click)="filtro.emit(a.id)">
            {{ a.nome }} <b>{{ a.quantidadeCargos }}</b>
          </button>
        }
      </div>
      <label class="filtro__busca">
        <span class="visualmente-oculto">Buscar cargo</span>
        <input type="search" placeholder="Buscar cargo…" autocomplete="off" [value]="termo()" (input)="termoMudou.emit($any($event.target).value)" />
      </label>
    </section>
  `,
  styleUrl: './filtro-trilhas.scss',
})
export class FiltroTrilhas {
  readonly areas = input.required<AreaResumo[]>();
  readonly filtroAreaId = input<number | null>(null);
  readonly termo = input('');

  readonly filtro = output<number | null>();
  readonly termoMudou = output<string>();

  protected readonly totalCargos = computed(() => this.areas().reduce((soma, a) => soma + a.quantidadeCargos, 0));
}
