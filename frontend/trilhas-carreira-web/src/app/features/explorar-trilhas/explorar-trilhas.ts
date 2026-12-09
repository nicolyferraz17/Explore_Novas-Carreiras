import { ChangeDetectionStrategy, Component, OnInit, inject, viewChild } from '@angular/core';
import { ExplorarTrilhasStore } from './explorar-trilhas.store';
import { FichaCargoModal } from './ficha-cargo/ficha-cargo-modal';
import { FiltroTrilhas } from './filtro/filtro-trilhas';
import { MapaCarreira } from './mapa/mapa-carreira';

/**
 * Página "Explorar novas trilhas".
 * Orquestra: estado (store) ↔ mapa (galhos + carrinho) ↔ pop-up do cargo.
 */
@Component({
  selector: 'app-explorar-trilhas',
  imports: [FiltroTrilhas, MapaCarreira, FichaCargoModal],
  providers: [ExplorarTrilhasStore],
  changeDetection: ChangeDetectionStrategy.OnPush,
  templateUrl: './explorar-trilhas.html',
  styleUrl: './explorar-trilhas.scss',
})
export class ExplorarTrilhas implements OnInit {
  protected readonly store = inject(ExplorarTrilhasStore);
  private readonly mapa = viewChild.required(MapaCarreira);

  async ngOnInit(): Promise<void> {
    await this.store.carregarAreas();
    const filtro = this.store.filtroAreaId();
    if (filtro) await this.irArea(filtro);
  }

  protected irInicio(): Promise<boolean> {
    return this.mapa().dirigirPara('r', () => this.store.irParaInicio());
  }

  protected irArea(areaId: number): Promise<boolean> {
    return this.mapa().dirigirPara(`a:${areaId}`, () => this.store.abrirArea(areaId));
  }

  protected irTrilha(trilhaId: number): Promise<boolean> {
    return this.mapa().dirigirPara(`t:${trilhaId}`, () => this.store.abrirTrilha(trilhaId));
  }

  /** O carro vai até o cargo e, ao chegar, a ficha abre em pop-up. */
  protected async irCargo(cargoId: number): Promise<void> {
    this.store.ficha.set(null);
    const ficha = this.store.carregarFicha(cargoId); // carrega enquanto o carro anda
    const chegou = await this.mapa().dirigirPara(`c:${cargoId}`, () => this.store.escolherCargo(cargoId));
    const dados = await ficha;
    if (chegou && dados && this.store.cargoSelecionadoId() === cargoId) this.store.ficha.set(dados);
  }

  protected async filtrar(areaId: number | null): Promise<void> {
    this.store.definirFiltro(areaId);
    if (areaId) await this.irArea(areaId);
    else await this.irInicio();
  }
}
