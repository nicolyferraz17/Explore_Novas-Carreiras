import { HttpClient, HttpContext, HttpContextToken, HttpErrorResponse, HttpInterceptorFn, HttpResponse } from '@angular/common/http';
import { inject } from '@angular/core';
import { Observable, map, shareReplay } from 'rxjs';
import { environment } from '../../../environments/environment';
import { AreaResumo, BuscaCargo, CargoDetalhe, CargoResumo, TrilhaDetalhe, TrilhaResumo } from '../models/trilhas';

/**
 * Modo "dados de exemplo": responde as chamadas /api/* a partir de
 * public/dados-exemplo/trilhas.json, imitando a API .NET.
 * Serve para rodar e testar a tela sem backend/banco. Ligado em environment.usarDadosDeExemplo.
 */

interface BaseExemplo {
  areas: { id: number; nome: string; ordem: number }[];
  trilhas: TrilhaDetalhe[];
  cargos: Omit<CargoDetalhe, 'posicao'>[];
}

const IGNORAR = new HttpContextToken<boolean>(() => false);
let base$: Observable<BaseExemplo> | null = null;

const semAcento = (s: string) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
const porNome = <T extends { nome: string }>(a: T, b: T) => a.nome.localeCompare(b.nome, 'pt-BR');

export const dadosExemploInterceptor: HttpInterceptorFn = (req, next) => {
  if (req.context.get(IGNORAR) || !req.url.startsWith(environment.apiUrl)) return next(req);

  const http = inject(HttpClient);
  base$ ??= http
    .get<BaseExemplo>('dados-exemplo/trilhas.json', { context: new HttpContext().set(IGNORAR, true) })
    .pipe(shareReplay(1));

  const rota = req.url.slice(environment.apiUrl.length);
  return base$.pipe(
    map((db) => {
      const corpo = responder(db, rota, req.params.get('termo'), req.params.get('areaId'), req.params.get('trilhaId'));
      if (corpo === undefined) {
        throw new HttpErrorResponse({ status: 404, statusText: 'Not Found', url: req.url });
      }
      return new HttpResponse({ status: 200, body: corpo, url: req.url });
    }),
  );
};

function responder(db: BaseExemplo, rota: string, termo: string | null, areaId: string | null, trilhaId: string | null): unknown {
  let m: RegExpMatchArray | null;

  if (rota === '/areas') {
    return db.areas
      .slice()
      .sort((a, b) => a.ordem - b.ordem || porNome(a, b))
      .map((a): AreaResumo => {
        const ts = db.trilhas.filter((t) => t.areaId === a.id && t.etapas.length);
        return { id: a.id, nome: a.nome, quantidadeTrilhas: ts.length, quantidadeCargos: new Set(ts.flatMap((t) => t.etapas.map((e) => e.cargoId))).size };
      })
      .filter((a) => a.quantidadeTrilhas > 0);
  }
  if ((m = rota.match(/^\/areas\/(\d+)\/trilhas$/))) {
    const id = +m[1];
    if (!db.areas.some((a) => a.id === id)) return undefined;
    return db.trilhas
      .filter((t) => t.areaId === id && t.etapas.length)
      .map((t): TrilhaResumo => ({ id: t.id, areaId: t.areaId, nome: t.nome, quantidadeCargos: t.etapas.length }))
      .sort(porNome);
  }
  if ((m = rota.match(/^\/trilhas\/(\d+)$/))) {
    return db.trilhas.find((t) => t.id === +m![1]);
  }
  if (rota === '/cargos/busca') {
    const q = semAcento((termo ?? '').trim());
    if (q.length < 2) return [];
    return db.trilhas
      .filter((t) => !areaId || t.areaId === +areaId)
      .flatMap((t) =>
        t.etapas
          .filter((e) => semAcento(e.cargo).includes(q))
          .map((e): BuscaCargo => ({ cargoId: e.cargoId, cargo: e.cargo, areaId: t.areaId, area: t.area, trilhaId: t.id, trilha: t.nome, ordem: e.ordem })),
      )
      .sort((a, b) => a.cargo.localeCompare(b.cargo, 'pt-BR'));
  }
  if ((m = rota.match(/^\/cargos\/(\d+)$/))) {
    const id = +m[1];
    const cargo = db.cargos.find((c) => c.id === id);
    const trilha = db.trilhas.find((t) => (trilhaId ? t.id === +trilhaId : true) && t.etapas.some((e) => e.cargoId === id));
    if (!cargo || !trilha) return undefined;
    const i = trilha.etapas.findIndex((e) => e.cargoId === id);
    const resumo = (k: number): CargoResumo | null => {
      const e = trilha.etapas[k];
      return e ? { id: e.cargoId, nome: e.cargo, lideranca: e.lideranca } : null;
    };
    const proximo = trilha.etapas[i].proximoPassoCargoId;
    return {
      ...cargo,
      posicao: {
        trilhaId: trilha.id,
        trilha: trilha.nome,
        etapa: i + 1,
        totalEtapas: trilha.etapas.length,
        etapaAnterior: resumo(i - 1),
        etapaSeguinte: resumo(i + 1),
        proximoPasso: proximo ? resumo(i + 1) : null,
      },
    } satisfies CargoDetalhe;
  }
  return undefined;
}
