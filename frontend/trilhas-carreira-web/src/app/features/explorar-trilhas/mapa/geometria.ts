// Geometria dos galhos do mapa e animação do carrinho.
// Funções puras (sem Angular), fáceis de testar.

export type Ponto = readonly [number, number];

/** Pontos de ancoragem de um nó: a bolinha (dot) e a borda direita. */
export interface Ancora {
  dotX: number;
  dotY: number;
  direitaX: number;
  direitaY: number;
}

/** Curva de Bézier horizontal (galho do mapa mental) de A até B. */
export function controlesCurva(a: Ponto, b: Ponto): [Ponto, Ponto, Ponto, Ponto] {
  const meio = (b[0] - a[0]) * 0.5;
  return [a, [a[0] + meio, a[1]], [b[0] - meio, b[1]], b];
}

export function caminhoSvgCurva(a: Ponto, b: Ponto): string {
  const [p0, p1, p2, p3] = controlesCurva(a, b);
  return `M${p0[0]} ${p0[1]}C${p1[0]} ${p1[1]} ${p2[0]} ${p2[1]} ${p3[0]} ${p3[1]}`;
}

export function caminhoSvgReta(a: Ponto, b: Ponto): string {
  return `M${a[0]} ${a[1]}L${b[0]} ${b[1]}`;
}

export function amostrarCurva(a: Ponto, b: Ponto, passos = 48): Ponto[] {
  const [p0, p1, p2, p3] = controlesCurva(a, b);
  const pontos: Ponto[] = [];
  for (let i = 0; i <= passos; i++) {
    const t = i / passos;
    const u = 1 - t;
    pontos.push([
      u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
      u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1],
    ]);
  }
  return pontos;
}

export function amostrarReta(a: Ponto, b: Ponto, espaco = 6): Ponto[] {
  const n = Math.max(2, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / espaco));
  return Array.from({ length: n + 1 }, (_, i): Ponto => [a[0] + ((b[0] - a[0]) * i) / n, a[1] + ((b[1] - a[1]) * i) / n]);
}

/** Pose do carro: posição e ângulo (graus), virando o carro quando anda para a esquerda. */
export interface Pose {
  x: number;
  y: number;
  angulo: number;
  virado: boolean;
}

export function poseNoSegmento(a: Ponto, b: Ponto, f: number): Pose {
  let angulo = (Math.atan2(b[1] - a[1], b[0] - a[0]) * 180) / Math.PI;
  let virado = false;
  if (angulo > 90 || angulo < -90) {
    virado = true;
    angulo = angulo > 0 ? angulo - 180 : angulo + 180;
  }
  return { x: a[0] + (b[0] - a[0]) * f, y: a[1] + (b[1] - a[1]) * f, angulo, virado };
}

/** Token para cancelar uma viagem em andamento (novo clique durante a animação). */
export interface Viagem {
  cancelada: boolean;
}

/**
 * Anima o carro ao longo dos pontos, com velocidade constante e suavização.
 * Resolve ao chegar ou quando a viagem é cancelada.
 */
export function percorrer(pontos: Ponto[], viagem: Viagem, aplicar: (pose: Pose) => void, velocidadePxMs = 0.75): Promise<void> {
  return new Promise((resolver) => {
    const reduzirMovimento = globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    if (pontos.length < 2 || reduzirMovimento) {
      resolver();
      return;
    }
    const acumulado = [0];
    for (let i = 1; i < pontos.length; i++) {
      acumulado.push(acumulado[i - 1] + Math.hypot(pontos[i][0] - pontos[i - 1][0], pontos[i][1] - pontos[i - 1][1]));
    }
    const total = acumulado[acumulado.length - 1];
    if (total < 2) {
      resolver();
      return;
    }
    const duracao = Math.min(2200, Math.max(450, total / velocidadePxMs));
    const inicio = performance.now();
    let i = 1;

    const quadro = (agora: number) => {
      if (viagem.cancelada) {
        resolver();
        return;
      }
      const t = Math.min(1, (agora - inicio) / duracao);
      const suave = t < 0.5 ? 2 * t * t : 1 - (-2 * t + 2) ** 2 / 2;
      const d = suave * total;
      while (i < acumulado.length - 1 && acumulado[i] < d) i++;
      const f = (d - acumulado[i - 1]) / (acumulado[i] - acumulado[i - 1] || 1);
      aplicar(poseNoSegmento(pontos[i - 1], pontos[i], f));
      if (t < 1) requestAnimationFrame(quadro);
      else resolver();
    };
    requestAnimationFrame(quadro);
  });
}
