# Trilhas de Carreira — Tela "Explorar novas trilhas"

Aplicação web do Grupo Autoglass que mostra ao colaborador, em formato de **mapa mental**, os caminhos de carreira:
**Mundo Glass → Áreas → Trilhas → Cargos**. O carrinho parte do Mundo Glass e percorre os galhos a cada clique. Ao chegar num cargo, a ficha abre em pop-up.

- **Áreas:** Lojas e Unidades (trilhas Estoque, Frota e Lojas) e Negócios (trilhas Atendimento, Sinistro e Vendas da Ceven).
- **Ficha do cargo:** Responsabilidades do cargo, Requisitos, Competências e Indicadores de resultado.

| Campo da ficha | Origem na Planilha Mor |
| --- | --- |
| Responsabilidades do cargo | Coluna "Atividade e Responsabilidade" (aba Folha 1 - Sem form) |
| Requisitos | Coluna "Requisitos Técnicos" (aba Folha 1 - Sem form) |
| Competências | Coluna "Competências" (aba Folha 1) |
| Indicadores de resultado | Coluna "Indicadores de resultado" (aba Folha 1 - Sem form) |

## Arquitetura

```mermaid
flowchart LR
  subgraph Navegador
    A[Angular 22<br/>SCSS componentizado]
  end
  subgraph Servidor
    B[ASP.NET Core .NET 10<br/>API REST JSON]
    C[Application<br/>casos de uso + DTOs]
    D[Domain<br/>entidades + RN06]
    E[Infrastructure<br/>EF Core]
  end
  F[(PostgreSQL<br/>schema trilhas)]
  A -- HTTP/JSON --> B --> C --> D
  C --> E --> F
```

| Camada | Pasta | Responsabilidade |
| --- | --- | --- |
| Banco | `database/` | Tabelas, índices, visão e carga inicial (scripts SQL) |
| Domain | `backend/src/TrilhasCarreira.Domain` | Entidades e a regra salarial (RN06), sem dependências |
| Application | `backend/src/TrilhasCarreira.Application` | Casos de uso da tela e DTOs (sem salário) |
| Infrastructure | `backend/src/TrilhasCarreira.Infrastructure` | `DbContext`, mapeamento EF Core, PostgreSQL (Npgsql) |
| API | `backend/src/TrilhasCarreira.Api` | Controllers REST, CORS, cache, OpenAPI, health check |
| Testes | `backend/tests/TrilhasCarreira.Tests` | xUnit: RN01, RN06 e "nenhum DTO expõe salário" |
| Frontend | `frontend/trilhas-carreira-web` | Angular: mapa, carrinho, filtro, busca e pop-up |

## Como rodar

### 1. Banco (PostgreSQL 14 ou superior)
```bash
psql -U postgres -c "CREATE DATABASE trilhas_carreira;"
psql -U postgres -d trilhas_carreira -f database/01_schema.sql   # schema trilhas, tabelas e extensão unaccent
psql -U postgres -d trilhas_carreira -f database/02_seed.sql     # 3 áreas, 6 trilhas e 33 cargos
```
- Os dois scripts podem rodar de novo sem duplicar dados.
- Tabelas e colunas em snake_case (padrão PostgreSQL): `trilhas.area`, `trilhas.cargo`, `trilhas.trilha`, `trilhas.trilha_etapa`.
- A busca sem acento usa a extensão `unaccent`. O script a cria; se o usuário não puder criar extensões, peça ao DBA.
- Para a API, crie um usuário só de leitura (exemplo):
  ```sql
  CREATE ROLE trilhas_app LOGIN PASSWORD '...';
  GRANT USAGE ON SCHEMA trilhas TO trilhas_app;
  GRANT SELECT ON ALL TABLES IN SCHEMA trilhas TO trilhas_app;
  ```

### 2. Backend (.NET 10)
```bash
cd backend
dotnet restore
dotnet test                                   # testes de regra de negócio
dotnet run --project src/TrilhasCarreira.Api  # https://localhost:7180
```
- Connection string: `ConnectionStrings:TrilhasCarreira` em `appsettings.json` (`Host=...;Database=trilhas_carreira;Username=...;Password=...`). A senha não vai para o repositório: em desenvolvimento use `dotnet user-secrets`; em servidor, a variável de ambiente `ConnectionStrings__TrilhasCarreira`.
- Documento OpenAPI (só em desenvolvimento): `https://localhost:7180/openapi/v1.json`.
- Para testar as rotas, use o arquivo `TrilhasCarreira.Api.http` (Visual Studio ou VS Code).

### 3. Frontend (Angular)
```bash
cd frontend/trilhas-carreira-web
npm install
npm start        # http://localhost:4200
```
- **Sem backend:** por padrão a tela usa os **dados de exemplo** (`public/dados-exemplo/trilhas.json`), então dá para testar só com o frontend.
- **Com backend:** em `src/environments/environment.development.ts`, troque `usarDadosDeExemplo` para `false`. O `npm start` repassa `/api` para `https://localhost:7180` (`proxy.conf.json`).
- Build de produção: `npm run build`. Testes: `npm test`.

## API REST

| Método | Rota | Retorno |
| --- | --- | --- |
| GET | `/api/areas` | Áreas com nº de trilhas e de cargos |
| GET | `/api/areas/{areaId}/trilhas` | Trilhas da área |
| GET | `/api/trilhas/{trilhaId}` | Trilha com os cargos em ordem e o próximo passo de cada um |
| GET | `/api/cargos/{cargoId}?trilhaId=` | Ficha do cargo e a posição dele na trilha |
| GET | `/api/cargos/busca?termo=&areaId=` | Busca por nome, sem diferenciar acento nem maiúscula (mínimo de 2 letras) |
| GET | `/health` | Saúde da API e do banco |

Os erros seguem o padrão Problem Details (`application/problem+json`).

## Regras de negócio atendidas

- **RN01:** só aparecem no mapa as áreas, trilhas e cargos que estão ligados a uma trilha. Os cargos sem trilha ficaram fora da carga e entram depois do ajuste da base.
- **RN06:** o "Próximo passo" só aparece se o salário-base do cargo seguinte for **igual ou maior**. A regra roda no backend (`RegraSalarial`), e o salário **nunca** sai na API. Um teste automático garante isso.
- **RNF04 (acessibilidade):** cada nó do mapa é um botão de verdade (teclado e leitor de tela), a ficha usa o `<dialog>` nativo (Esc fecha) e as animações respeitam a opção "reduzir movimento" do sistema.

## Estrutura do frontend

```
src/app/
├─ core/
│  ├─ models/trilhas.ts                  contratos da API
│  └─ api/                               cliente HTTP + interceptor de dados de exemplo
└─ features/explorar-trilhas/
   ├─ explorar-trilhas.(ts|html|scss)    página (orquestra tudo)
   ├─ explorar-trilhas.store.ts          estado com signals
   ├─ filtro/                            chips de área + busca
   ├─ mapa/                              mapa mental, nós, galhos (SVG) e geometria
   ├─ carro/                             o carrinho
   └─ ficha-cargo/                       pop-up com a ficha do cargo
src/styles/_tokens.scss                  cores, fonte e raios (trocar pelo manual de marca)
```

## Pontos de atenção

1. **Ordem das trilhas:** a ordem dos cargos é uma proposta e precisa ser validada pelo RH.
1. **Requisitos copiados das responsabilidades:** em 3 cargos o campo "Requisitos Técnicos" da Planilha Mor repete o texto de "Atividade e Responsabilidade" (Gerente Executivo de Vendas, Auxiliar Operador de Estoque e Assistente Administrativo Unidade). Corrigir na base.
2. **Salários fora de ordem na base:** 8 das 27 conexões ficam sem "Próximo passo". Em 5 delas o salário cai (por exemplo, Assistente de Sinistro → Analista de Sinistro I). Nas outras 3 falta o salário-base: Operador de Estoque II, Ajudante de Motorista e Motorista.
3. **Login (RNF01):** a API está aberta (`[AllowAnonymous]`) até a TI liberar o SSO/Azure AD. O ponto de troca está indicado no `Program.cs`.
4. **Identidade visual (RNF09):** a fonte e as cores estão em `_tokens.scss` e devem ser trocadas pelas do manual de marca.
5. **Requisitos:** hoje são texto livre, um por linha. O documento prevê uma tabela própria com Obrigatório/Desejável (RN03), que fica para a próxima evolução.
