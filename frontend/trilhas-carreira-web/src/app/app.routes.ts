import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: 'explorar',
    title: 'Explorar novas trilhas · Trilhas de Carreira',
    loadComponent: () => import('./features/explorar-trilhas/explorar-trilhas').then((m) => m.ExplorarTrilhas),
  },
  { path: '', pathMatch: 'full', redirectTo: 'explorar' },
  { path: '**', redirectTo: 'explorar' },
];
