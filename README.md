# Clube BelaVida — Sistema de Gestão

Sistema de gestão interna para um clube desportivo (caso de estudo: Clube Desportivo BelaVida, voleibol), desenvolvido no âmbito da unidade curricular de Laboratório de Informática 4 (LI4).

Substitui o registo em papel/Excel usado pela Direção, Staff Administrativo e Treinadores por uma aplicação web com controlo de acessos por perfil (RBAC).

##  Nota Final: 18 valores

## Autores

- Carolina Martins (a107285)
- Cátia Eira (a107382)
- Diogo Ribeiro (a106906)
- Filipa Gonçalves (a107329)
- Filipa Santos (a106837)

## Desenvolvimento assistido por IA

Este projeto foi totalmente desenvolvido com recurso a LLMs (Large Language Models), nomeadamente o **Claude Sonnet** (Anthropic), utilizado através do Claude Code. O uso de assistentes de IA no desenvolvimento era um requisito da unidade curricular, integrado na proposta de trabalho.

## Funcionalidades

- **Gestão de utilizadores** — criação e desativação de contas de Staff/Treinador (exclusivo da Direção)
- **Autenticação e RBAC** — perfis Diretor, Staff Administrativo e Treinador, cada um com permissões distintas
- **Gestão de atletas** — registo, edição, consulta e desativação (soft delete), organizados por escalão
- **Quotas e mensalidades** — geração automática, estados de pagamento e notificações de cobrança por e-mail
- **Eventos e presenças** — agendamento de treinos/jogos, registo de assiduidade, convocatórias com notificação por e-mail
- **Resultados de jogos** — registo de resultados por evento
- **Dashboards** — relatório financeiro e relatório de performance/assiduidade para a Direção

A lista completa de requisitos funcionais está em [`belavida/requisitos_belavida.md`](belavida/requisitos_belavida.md), e o respetivo estado de implementação em [`belavida/relatorio_implementacao.md`](belavida/relatorio_implementacao.md).

## Stack Tecnológico

| Camada | Tecnologia |
|---|---|
| Frontend | React + TypeScript, Tailwind CSS, Vite |
| Backend | Spring Boot 3.5 (Java 17), Gradle |
| Base de dados | PostgreSQL (Supabase) |
| Autenticação | Supabase Auth + JWT |
| E-mail | JavaMail SMTP (Gmail) |
| Geração de PDF | iText 5 |
| Testes | JUnit 5, Mockito, Testcontainers (backend); Playwright (e2e frontend) |
| Containers | Docker + Docker Compose |

## Estrutura do repositório

```
belavida/
├── backend/api/     # API REST em Spring Boot
├── frontend/         # SPA em React
├── docker-compose.yml
└── .env.example      # template de variáveis de ambiente
```

## Como correr o projeto

Pré-requisitos: Docker e Docker Compose, e um projeto Supabase configurado (base de dados + Auth).

```bash
cp belavida/.env.example belavida/.env
# preencher belavida/.env com as credenciais do teu Supabase e SMTP

cd belavida
docker compose up --build
```

- Frontend disponível em `http://localhost:3000`
- Backend (API) disponível em `http://localhost:8080`

> O ficheiro `.env` nunca deve ser commitado — contém segredos e já está no `.gitignore`.

## Testes

- **Backend:** 173 testes (83 unitários + 89 integração), cobertura de ~74% dos métodos com lógica de negócio (JaCoCo). Detalhes em [`belavida/backend/relatorio_cobertura.md`](belavida/backend/relatorio_cobertura.md).
- **Frontend:** testes end-to-end com Playwright — `npm run test:e2e` (dentro de `belavida/frontend`).

## Documentação

- Relatório do projeto: [`belavida/relatory.typ`](belavida/relatory.typ)
- Relatório de qualidade: [`belavida/backend/relatorio_qualidade.md`](belavida/backend/relatorio_qualidade.md)
- Relatório de rastreabilidade: [`belavida/backend/relatorio_rastreabilidade.md`](belavida/backend/relatorio_rastreabilidade.md)

---

Projeto académico (LI4) — nota final: 18/20.
