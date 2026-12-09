// Desenvolvimento local.
// usarDadosDeExemplo = true  → a tela funciona sem backend (lê public/dados-exemplo/trilhas.json).
// usarDadosDeExemplo = false → chama a API .NET. O `ng serve` repassa /api para
//                              https://localhost:7180 (ver proxy.conf.json).
export const environment = {
  production: false,
  apiUrl: '/api',
  usarDadosDeExemplo: true,
};
