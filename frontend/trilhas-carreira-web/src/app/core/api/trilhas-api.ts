import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AreaResumo, BuscaCargo, CargoDetalhe, TrilhaDetalhe, TrilhaResumo } from '../models/trilhas';

/** Cliente da API REST de Trilhas de Carreira (.NET). */
@Injectable({ providedIn: 'root' })
export class TrilhasApi {
  private readonly http = inject(HttpClient);
  private readonly base = environment.apiUrl;

  listarAreas(): Observable<AreaResumo[]> {
    return this.http.get<AreaResumo[]>(`${this.base}/areas`);
  }

  listarTrilhas(areaId: number): Observable<TrilhaResumo[]> {
    return this.http.get<TrilhaResumo[]>(`${this.base}/areas/${areaId}/trilhas`);
  }

  obterTrilha(trilhaId: number): Observable<TrilhaDetalhe> {
    return this.http.get<TrilhaDetalhe>(`${this.base}/trilhas/${trilhaId}`);
  }

  obterCargo(cargoId: number, trilhaId?: number): Observable<CargoDetalhe> {
    const params = trilhaId ? new HttpParams().set('trilhaId', trilhaId) : undefined;
    return this.http.get<CargoDetalhe>(`${this.base}/cargos/${cargoId}`, { params });
  }

  buscarCargos(termo: string, areaId?: number | null): Observable<BuscaCargo[]> {
    let params = new HttpParams().set('termo', termo);
    if (areaId) params = params.set('areaId', areaId);
    return this.http.get<BuscaCargo[]>(`${this.base}/cargos/busca`, { params });
  }
}
