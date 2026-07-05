# Clube BelaVida — Backend (API)

API REST em Spring Boot que serve o Portal de Gestão Interna do Clube BelaVida: gestão de utilizadores, atletas, escalões, quotas, eventos, presenças, convocatórias e resultados.

Para uma visão geral do projeto (frontend, funcionalidades, como correr tudo com Docker), ver o [README principal](../../../README.md).

## Stack

- Java 17, Spring Boot 3.5, Gradle
- Spring Data JPA + PostgreSQL (Supabase)
- Spring Security + JWT (validação de tokens emitidos pelo Supabase Auth)
- Spring Mail (notificações por SMTP/Gmail)
- iText 5 (geração de relatórios em PDF)
- JUnit 5 + Mockito + Testcontainers (testes)
- JaCoCo (cobertura de testes)

## A correr localmente (sem Docker)

Requisitos: JDK 17, um projeto Supabase configurado (base de dados + Auth).

Definir as seguintes variáveis de ambiente (ver [`../../.env.example`](../../.env.example) na raiz do `belavida/`):

```
SPRING_DATASOURCE_URL=...
SUPABASE_JWT_SECRET=...
SUPABASE_URL=...
SUPABASE_SERVICE_ROLE_KEY=...
SPRING_MAIL_USERNAME=...
SPRING_MAIL_PASSWORD=...
CORS_ALLOWED_ORIGIN=http://localhost:3000
```

```bash
./gradlew bootRun
```

A API fica disponível em `http://localhost:8080`.

> Nunca commitar valores reais destas variáveis — não existe `application.properties` com segredos no repositório; a configuração é feita inteiramente por variáveis de ambiente.

## Testes

```bash
./gradlew test
```

Gera automaticamente o relatório de cobertura JaCoCo (`build/reports/jacoco/test/html/index.html`). Os testes de integração usam Testcontainers para subir um PostgreSQL real — é necessário ter Docker a correr.

Estado atual: 173 testes (83 unitários + 89 integração), ~74% de cobertura dos métodos com lógica de negócio. Detalhes em [`relatorio_cobertura.md`](../relatorio_cobertura.md).

## Estrutura

```
src/main/java/pt/belavida/api/
├── controller/    # endpoints REST
├── service/        # lógica de negócio
├── repository/     # acesso a dados (Spring Data JPA)
├── model/          # entidades JPA
├── SecurityConfig.java  # regras de autorização por perfil (RBAC)
└── JwtAuthFilter.java   # validação do JWT emitido pelo Supabase Auth
```

## Endpoints principais

| Recurso | Base path |
|---|---|
| Utilizadores | `/api/utilizadores` |
| Atletas | `/api/atletas` |
| Escalões | `/api/escaloes` |
| Quotas / mensalidades | `/api/quotas` |
| Eventos | `/api/eventos` |
| Presenças | `/api/eventos/{id}/presencas` |
| Convocatórias | `/api/eventos/{id}/convocatoria` |
| Resultados | `/api/eventos/{id}/resultado` |

O controlo de acesso por perfil (Diretor / Staff Administrativo / Treinador) está definido em `SecurityConfig.java` e é aplicado a nível de rota.

## Documentação adicional

- [Relatório de cobertura de testes](../relatorio_cobertura.md)
- [Relatório de qualidade](../relatorio_qualidade.md)
- [Relatório de rastreabilidade](../relatorio_rastreabilidade.md)
