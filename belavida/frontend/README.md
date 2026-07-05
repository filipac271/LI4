# Clube BelaVida — Frontend

SPA em React + TypeScript responsável pelo Portal de Gestão Interna do Clube BelaVida (dashboards de Diretor, Staff Administrativo e Treinador).

Para uma visão geral do projeto (backend, funcionalidades, como correr tudo com Docker), ver o [README principal](../../README.md).

## Stack

- React + TypeScript
- Vite
- Tailwind CSS
- Radix UI / MUI (componentes de UI)
- React Hook Form
- Supabase JS (autenticação e acesso à BD)
- Playwright (testes e2e)

## A correr localmente (sem Docker)

```bash
npm install
```

Cria um ficheiro `.env` nesta pasta (ver [`../.env.example`](../.env.example) na raiz do `belavida/`) com pelo menos:

```
VITE_SUPABASE_URL=...
VITE_SUPABASE_ANON_KEY=...
VITE_API_URL=http://localhost:8080
```

```bash
npm run dev
```

A aplicação fica disponível em `http://localhost:5173` (porta por defeito do Vite). O backend (Spring Boot) tem de estar a correr em paralelo — ver instruções no [README principal](../../README.md).

## Build de produção

```bash
npm run build
```

## Testes end-to-end (Playwright)

```bash
npm run test:e2e       # modo headless
npm run test:e2e:ui    # modo interativo
```

Os testes cobrem os fluxos principais: login, dashboard, agenda, atletas, mensalidades e utilizadores (`e2e/*.spec.ts`).

## Estrutura

```
src/
├── app/
│   ├── components/   # componentes reutilizáveis (ui/, figma/)
│   ├── pages/         # páginas/rotas da aplicação
│   ├── store.tsx      # estado global da aplicação
│   └── routes.tsx     # definição das rotas
├── lib/                # cliente Supabase, utilitários
└── styles/
```

> Nunca commitar o ficheiro `.env` — já está no `.gitignore`.
