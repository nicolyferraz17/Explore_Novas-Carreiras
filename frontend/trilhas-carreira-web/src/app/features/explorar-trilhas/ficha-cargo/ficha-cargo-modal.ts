import { NgTemplateOutlet } from '@angular/common';
import { ChangeDetectionStrategy, Component, ElementRef, effect, input, output, viewChild } from '@angular/core';
import { CargoDetalhe } from '../../../core/models/trilhas';

/**
 * Ficha do cargo em pop-up (<dialog> nativo: foco preso, Esc fecha, acessível).
 * Seções: Responsabilidades do cargo, Requisitos, Competências e Indicadores de resultado.
 * Abre quando recebe um cargo e fecha quando recebe null.
 */
@Component({
  selector: 'app-ficha-cargo-modal',
  imports: [NgTemplateOutlet],
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './ficha-cargo-modal.html',
  styleUrl: './ficha-cargo-modal.scss',
})
export class FichaCargoModal {
  readonly cargo = input<CargoDetalhe | null>(null);
  readonly fechar = output<void>();
  readonly irPara = output<number>();

  private readonly dialogo = viewChild.required<ElementRef<HTMLDialogElement>>('dialogo');

  constructor() {
    effect(() => {
      const el = this.dialogo().nativeElement;
      if (this.cargo() && !el.open) el.showModal();
      if (!this.cargo() && el.open) el.close();
    });
  }

  /** Clique fora da caixa (no fundo escurecido) fecha o pop-up. */
  protected cliqueNoFundo(evento: MouseEvent): void {
    if (evento.target === this.dialogo().nativeElement) this.dialogo().nativeElement.close();
  }

  protected navegar(cargoId: number): void {
    this.dialogo().nativeElement.close();
    this.irPara.emit(cargoId);
  }
}
