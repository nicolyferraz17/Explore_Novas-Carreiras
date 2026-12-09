import { ChangeDetectionStrategy, Component } from '@angular/core';

/** Carrinho que percorre o mapa. A posição é aplicada pelo MapaCarreira. */
@Component({
  selector: 'app-carro',
  changeDetection: ChangeDetectionStrategy.OnPush,
  host: { 'aria-hidden': 'true' },
  template: `
    <svg viewBox="0 0 56 34" focusable="false">
      <path d="M6 22c0-4 2-6 6-7l6-7c2-2 4-3 7-3h10c3 0 5 1 7 3l5 7c3 1 5 3 5 7v3c0 1-1 2-2 2H8c-1 0-2-1-2-2z" fill="#1565ff" />
      <path d="M19 9h7v6H14zM29 9h7c1 0 2 1 3 2l3 4H29z" fill="#cfe0ff" />
      <circle cx="16" cy="27" r="5" fill="#1b2233" />
      <circle cx="16" cy="27" r="2" fill="#dfe3ea" />
      <circle cx="42" cy="27" r="5" fill="#1b2233" />
      <circle cx="42" cy="27" r="2" fill="#dfe3ea" />
      <rect x="47" y="17" width="4" height="3" rx="1" fill="#ffd34d" />
    </svg>
  `,
  styles: `
    :host {
      position: absolute;
      left: 0;
      top: 0;
      width: 44px;
      height: 28px;
      z-index: 4;
      pointer-events: none;
      transform-origin: 22px 14px;
      will-change: transform;
    }
    svg {
      width: 100%;
      height: 100%;
      filter: drop-shadow(0 3px 3px rgb(0 0 0 / 22%));
    }
  `,
})
export class Carro {}
