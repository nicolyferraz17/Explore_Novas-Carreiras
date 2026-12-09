import { amostrarCurva, amostrarReta, caminhoSvgCurva, poseNoSegmento } from './geometria';

describe('geometria do mapa', () => {
  it('a curva começa e termina nos pontos informados', () => {
    const pontos = amostrarCurva([0, 0], [100, 50]);
    expect(pontos[0]).toEqual([0, 0]);
    expect(pontos.at(-1)).toEqual([100, 50]);
  });

  it('a reta é amostrada em passos pequenos', () => {
    const pontos = amostrarReta([0, 0], [0, 60], 6);
    expect(pontos.length).toBe(11);
  });

  it('gera o caminho SVG da curva', () => {
    expect(caminhoSvgCurva([0, 0], [100, 0])).toBe('M0 0C50 0 50 0 100 0');
  });

  it('vira o carro quando ele anda para a esquerda', () => {
    expect(poseNoSegmento([100, 0], [0, 0], 0.5)).toEqual({ x: 50, y: 0, angulo: 0, virado: true });
    expect(poseNoSegmento([0, 0], [100, 0], 0.5).virado).toBe(false);
  });
});
