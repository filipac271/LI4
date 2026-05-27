# Relatório de Qualidade — ISO/IEC 25010 — Clube BelaVida Backend

**Norma aplicada:** ISO/IEC 25010:2023 — Systems and software Quality Requirements and Evaluation (SQuaRE)  
**Âmbito:** Backend Spring Boot do sistema de gestão do Clube BelaVida  
**Data:** 2026-05-06  
**Versão avaliada:** branch `implementacao` (commit `fd97fb15` + alterações pós-commit)  
**Artefactos de suporte:** 173 testes JUnit 5 (Testcontainers PostgreSQL 15), relatório JaCoCo, matriz de rastreabilidade RF↔Testes

---

## Escala de Avaliação

| Nível | Significado |
|---|---|
| **Bom** | Característica implementada de forma deliberada, evidência forte |
| **Adequado** | Implementada de forma funcional, mas com lacunas conhecidas |
| **Insuficiente** | Presente de forma parcial ou acidental; requer atenção |
| **Fora de âmbito** | Não aplicável a este componente ou fase do projecto |

---

## 1. Functional Suitability — **Bom**

> *O sistema fornece funções que satisfazem necessidades declaradas e implícitas quando utilizado sob condições especificadas.*

### 1.1 Functional Completeness

Todos os 14 requisitos funcionais (RF01–RF14) foram implementados e mapeados na matriz de rastreabilidade (`relatorio_rastreabilidade.md`). Não foi identificado nenhum RF sem implementação ou sem cobertura de teste.

| Domínio | RFs | Estado |
|---|---|---|
| Gestão de atletas e escalões | RF01, RF02, RF03 | Implementado e testado |
| Gestão de eventos e presenças | RF04, RF05, RF06 | Implementado e testado |
| Convocatórias | RF07, RF08, RF09, RF10 | Implementado e testado |
| Quotas e financeiro | RF11, RF12, RF13 | Implementado e testado |
| Resultados de jogo | RF14 | Implementado e testado |

**Excepção nota:** RF14.3 (validação das pontuações por set segundo as regras de voleibol) é validado no frontend; o backend aceita os valores brutos e persiste-os sem validação de domínio desportivo — comportamento adequado para uma API que não conhece o contexto de cada set.

### 1.2 Functional Correctness

- 173/173 testes passam (`BUILD SUCCESSFUL`)
- Todos os services principais com 100% de cobertura de instruções (`AtletaService`, `ConvocatoriaService`, `EscalaoService`, `EventoService`, `UtilizadorService`, `QuotaService`)
- Validações de negócio explícitas: NIF duplicado, CC duplicado, escalão obrigatório no registo de atleta; limite de 14 atletas numa convocatória; resultado só em eventos do tipo "jogo"; presença não registável em eventos futuros

### 1.3 Functional Appropriateness

A arquitectura REST mapeia os recursos com coerência: cada entidade de domínio tem o seu controller, cada operação tem o verbo HTTP semântico correcto (GET/POST/PUT/DELETE). Os códigos de resposta são semanticamente correctos: 201 na criação, 204 quando não há resultado, 400 para erros de negócio, 401/403 para autenticação/autorização.

---

## 2. Performance Efficiency — **Adequado**

> *O desempenho relativo à quantidade de recursos utilizados sob condições estabelecidas.*

### 2.1 Time Behaviour

Não foram realizados testes de carga ou de latência nesta fase. A arquitectura é, no entanto, favorável a baixa latência:

- **Stateless por design** — JWT sem sessão do lado do servidor; sem overhead de sessão HTTP
- **Spring Data JPA** com queries derivadas (`findByAtivo`, `findByEstado`) — JPQL gerado automaticamente, sem N+1 explícito na maioria dos casos
- **`@Scheduled(cron)`** para geração de quotas — processamento periódico isolado, sem impacto no path de pedidos normais

### 2.2 Resource Utilisation

- **Geração de PDF** (`PdfService` com iTextPDF 5.5.13): operação potencialmente intensiva em memória para grandes volumes de dados. Executada de forma síncrona no thread HTTP — em produção com muitos atletas, este endpoint pode tornar-se um gargalo
- **`gerarRelatorioPerformance()`** em `QuotaService`: faz `findAll()` em `presencaRepository` e `convocatoriaRepository` por atleta em loop — padrão N+1 claro que não escala para clubes com muitos atletas e histórico longo
- **Sem paginação** nos endpoints de listagem (`/api/atletas`, `/api/quotas/todas`) — aceitável para volumes pequenos (clube desportivo), mas limitação arquitectural para crescimento

### 2.3 Capacity

Sem especificação de capacidade máxima documentada. Para o contexto do domínio (clube de voleibol com dezenas de atletas), as queries actuais são adequadas.

---

## 3. Compatibility — **Adequado**

> *O grau em que um produto pode trocar informação com outros produtos e/ou realizar as suas funções enquanto partilha o mesmo ambiente.*

### 3.1 Co-existence

- **CORS** configurado explicitamente em `SecurityConfig.corsConfigurationSource()`: origem permitida configurável, métodos `GET/POST/PUT/DELETE/OPTIONS`, credentials permitidas
- A origem CORS foi externalizada para propriedade Spring (`cors.allowed-origin`) injetada via `@Value("${cors.allowed-origin:http://localhost:5173}")`. O valor por defeito preserva o ambiente de desenvolvimento (`npm run dev` continua a funcionar sem configuração extra); em produção é sobreposto por variável de ambiente sem recompilação. A propriedade está declarada em `application.properties` e em `application-test.properties`.

### 3.2 Interoperability

| Integração | Mecanismo | Estado |
|---|---|---|
| Frontend React + TypeScript | REST/JSON via CORS | Operacional |
| Supabase (autenticação) | JWT Bearer Token decodificado manualmente em `JwtAuthFilter` | Operacional |
| Servidor SMTP (email) | JavaMail via `spring-boot-starter-mail` | Operacional (não testado com servidor real) |
| iTextPDF (relatórios) | Biblioteca local, sem integração externa | Operacional |
| PostgreSQL (produção) | Spring Data JPA / Hibernate | Operacional |
| PostgreSQL (testes) | Perfil `test` com Testcontainers (PostgreSQL 15 em Docker) | Operacional |

A API expõe exclusivamente JSON (`application/json`), com a excepção dos endpoints de PDF que devolvem `application/pdf` — contrato claro e standard.

---

## 4. Usability — **Fora de âmbito (parcial)**

> *Grau em que um produto pode ser utilizado por utilizadores específicos para atingir objectivos com eficácia, eficiência e satisfação.*

A usabilidade no sentido clássico aplica-se à interface de utilizador (frontend SvelteKit), fora do âmbito deste relatório. Do ponto de vista da API como produto consumido por programadores:

### 4.1 API Usability (Developer Experience)

| Aspecto | Observação |
|---|---|
| Nomenclatura de URLs | Consistente com REST semântico: `/api/atletas`, `/api/eventos/{id}/convocatoria` |
| Mensagens de erro | `IllegalArgumentException` propagada como JSON `{"erro": "..."}` com HTTP 400 — mensagem descritiva em português |
| Distinção 401 vs 403 | Implementada correctamente após correcção derivada dos testes (ver `SecurityConfig`) |
| Documentação de API | Não existe Swagger/OpenAPI — lacuna para integradores externos |

---

## 5. Reliability — **Adequado**

> *O grau em que um sistema executa funções especificadas sob condições especificadas durante um período de tempo especificado.*

### 5.1 Maturity

- **Validação defensiva** em todos os services: entidades inexistentes lançam `IllegalArgumentException` capturada nos controllers com resposta 400 estruturada — sem stack traces expostos ao cliente
- **`QuotaScheduler.gerarQuotasMensais()`** tem try/catch em dois níveis: nível interno para quotas duplicadas (continua para os restantes atletas), nível externo para falhas de base de dados ou infra-estrutura — erros fatais são registados com `log.error` sem derrubar a aplicação
- **`@PostConstruct`** garante que quotas do mês actual existem desde o arranque — resiliência face a reinicios no início do mês

### 5.2 Fault Tolerance

| Cenário | Comportamento |
|---|---|
| Entidade inexistente | `IllegalArgumentException` → HTTP 400 com mensagem descritiva |
| Token JWT malformado | Try/catch em `JwtAuthFilter` → pedido prossegue sem autenticação → Spring Security rejeita com 401 |
| Chave pública JWT indisponível (Supabase inacessível no arranque) | `JwtAuthFilter` devolve HTTP 503 Service Unavailable a todos os pedidos — falha explícita e detectável em vez de comportamento implícito |
| Quota duplicada no scheduler | Catch interno → restantes atletas processados normalmente |
| Falha de BD ou infra no scheduler | Catch externo → erro registado com `log.error`; aplicação não é derrubada |
| SMTP indisponível | `EmailService` regista o erro com `log.error` e lança `RuntimeException` — sem retry; falha visível nos logs |
| PDF gerado com lista vazia | `PdfService` recebe lista vazia e gera PDF — comportamento indefinido se a biblioteca lançar excepção |

### 5.3 Recoverability

A aplicação é stateless: um reinício não perde estado de sessão. A recuperação de falhas depende da disponibilidade da base de dados PostgreSQL (externa, Supabase).

**Limitação:** Não existe mecanismo de dead-letter ou fila de retry para emails falhados. Uma falha de SMTP é registada nos logs e propagada como `RuntimeException`, tornando a falha visível ao operador, mas sem recuperação automática.

---

## 6. Security — **Adequado**

> *O grau em que um produto protege informação e dados, de forma que pessoas ou sistemas tenham o grau de acesso aos dados adequado aos seus tipos e níveis de autorização.*

### 6.1 Confidentiality

- **JWT Supabase:** os tokens são emitidos e assinados pelo Supabase com o algoritmo ES256 (ECDSA P-256); o backend verifica criptograficamente a assinatura obtendo a chave pública EC do endpoint JWKS do Supabase (`/auth/v1/.well-known/jwks.json`) no arranque da aplicação
- **Implementação:** `JwtAuthFilter` usa JJWT 0.12.6 com `Jwts.parser().verifyWith(PublicKey)` — tokens forjados são rejeitados com `JwtException` antes de qualquer acesso à base de dados
- **Indisponibilidade do JWKS:** se o Supabase não estiver acessível no arranque, o filtro devolve HTTP 503 a todos os pedidos, impedindo que a API opere sem verificação de assinatura
- **Mensagens de erro de autenticação externa:** erros devolvidos pelo Supabase Auth (`/auth/v1/admin/users`) são registados internamente com `log.warn` e não expostos ao cliente — a resposta ao cliente é uma mensagem genérica sem detalhes do sistema externo

### 6.2 Integrity

- **CSRF desactivado:** adequado para APIs stateless com autenticação por token (sem cookies de sessão)
- **Validação de input de negócio:** NIF único, CC único, limite de convocatórias — impede inconsistências de dados
- **Validação de campos obrigatórios nos controllers:** campos críticos dos pedidos (`atletaId`, `periodo`, `idQuota`, `atletaIds`) são verificados explicitamente antes de serem processados — pedidos com campos ausentes devolvem HTTP 400 com mensagem descritiva
- **Sem validação de formato genérica** no corpo dos pedidos (não usa `@Valid`/`@NotNull` nas DTOs) — a validação é manual e pontual; dados malformados fora dos campos críticos podem ainda atingir a camada de serviço

### 6.3 Authenticity

| Mecanismo | Implementação |
|---|---|
| Autenticação | Bearer JWT decodificado em `JwtAuthFilter` |
| Lookup de utilizador | `UtilizadorRepository.findById(UUID)` — verifica existência e estado `ativo` |
| Autorização | Spring Security RBAC com 3 roles: `DIRETOR`, `STAFF`, `TREINADOR` |
| Preflight CORS | `OPTIONS /**` permitido sem autenticação — correcto para CORS |

### 6.4 Accountability

- Logging estruturado via SLF4J/Logback em todos os componentes (`JwtAuthFilter`, `QuotaScheduler`): tokens rejeitados são registados com `log.warn`, sem exposição de dados pessoais (nomes, emails, UUIDs) nos logs

### 6.5 Non-repudiation

Sem log de auditoria de acções (quem criou/editou cada registo). Limitação relevante para contextos com requisitos de compliance.

---

## 7. Maintainability — **Bom**

> *O grau de eficácia e eficiência com que um produto pode ser modificado.*

### 7.1 Modularity

Arquitectura de 3 camadas bem definida:

```
Controller (HTTP)  →  Service (lógica de negócio)  →  Repository (persistência)
```

Cada camada tem responsabilidade única. Os controllers não contêm lógica de negócio; os services não conhecem HTTP. A injecção de dependências via construtor (não `@Autowired` em campos) facilita testes unitários com Mockito.

### 7.2 Reusability

- `EmailService` centraliza todos os envios de email — reutilizado em `QuotaService`, `ConvocatoriaService`
- `PdfService` centraliza geração de PDF — reutilizado em `QuotaService`
- `QuotaService.marcarAtrasosAnteriores()` é chamado tanto pelo `QuotaScheduler` como pode ser chamado manualmente via controller

### 7.3 Analysability

- **Cobertura de testes:** 47% instruções / 74% métodos (JaCoCo 0.8.11)
- **173 testes** com nomes descritivos no padrão `metodo_condicao_resultadoEsperado`
- `@DisplayName` em português em todos os testes — legíveis por elementos não-técnicos da equipa
- Relatório JaCoCo HTML gerado automaticamente em cada `./gradlew test`

### 7.4 Modifiability

| Aspecto | Evidência |
|---|---|
| Adicionar novo endpoint | Cria um método no controller + método no service; sem impacto lateral |
| Alterar regra de negócio | Alteração isolada no service + teste unitário correspondente |
| Alterar role de acesso | Uma linha em `SecurityConfig` |
| Alterar período de quota | Uma linha no cron expression do `@Scheduled` |

### 7.5 Testability

- 83 testes unitários com Mockito (services isolados da BD)
- 89 testes de integração com MockMvc + PostgreSQL 15 real via Testcontainers
- Perfil `test` separado com configuração própria
- `@MockitoBean` para isolar dependências externas (EmailService, PdfService)
- **48 testes E2E de frontend com Playwright 1.59.1** (Chromium, Node 22) — cobrem Login, Atletas, Dashboard, Utilizadores, Mensalidades e Agenda; verificam RBAC ponta-a-ponta para as 3 contas (`director`, `staff`, `coach`). Ver `relatorio_cobertura.md` §5 para detalhe.

**Limitações conhecidas:**
- `EmailService` e `PdfService` com 0% de cobertura (dependências externas)
- `JwtAuthFilter` com 21% de cobertura (requer JWT Supabase real para testar o path completo)
- `PresencaService` e `ResultadoService` sem testes unitários (apenas integração via controller)

---

## 8. Portability — **Adequado**

> *O grau de eficácia e eficiência com que um sistema pode ser transferido de um ambiente para outro.*

### 8.1 Adaptability

| Aspecto | Estado |
|---|---|
| Runtime | Java 17 LTS (suporte até 2029) |
| Framework | Spring Boot 3.5.x (versão actual, suporte longo) |
| Base de dados (produção) | PostgreSQL via Spring Data JPA — mudança de BD requer apenas alteração do driver |
| Base de dados (testes) | PostgreSQL 15 via Testcontainers (Docker) — motor idêntico ao de produção |
| Empacotamento | Spring Boot fat JAR (`./gradlew bootJar`) — executável em qualquer JVM 17+ |

### 8.2 Installability

- **Sem Dockerfile** incluído no repositório — o deployment requer configuração manual do ambiente Java
- Configuração de base de dados e SMTP por `application.properties` — valores sensíveis não estão externalizados via variáveis de ambiente de forma explícita no código analisado
- **CORS externalizado** via `@Value("${cors.allowed-origin:http://localhost:5173}")` — a origem pode ser alterada por variável de ambiente sem recompilação

### 8.3 Replaceability

- A camada de repository usa interfaces Spring Data JPA — a troca de PostgreSQL por outro RDBMS requer apenas alteração do driver e das queries específicas de PostgreSQL (se existirem)
- `EmailService` e `PdfService` são classes concretas sem interface — a substituição requereria alteração das dependências nos services que as injectam

---

## 9. Sumário Executivo

| Característica | Nível | Nota principal |
|---|---|---|
| Functional Suitability | **Bom** | Todos os 14 RFs implementados e testados; 173/173 testes backend passam |
| Performance Efficiency | **Adequado** | Arquitectura stateless favorável; padrão N+1 em relatório de performance |
| Compatibility | **Bom** | REST/JSON + Supabase JWT; CORS externalizado para variável de ambiente |
| Usability | **Fora de âmbito** | API REST com nomenclatura consistente; sem documentação OpenAPI |
| Reliability | **Adequado** | Validação defensiva correcta; sem retry para falhas de email |
| Security | **Bom** | RBAC completo com 3 roles; verificação de assinatura JWT ES256 via JWKS implementada |
| Maintainability | **Bom** | 3 camadas bem separadas; 173 testes backend + 48 E2E Playwright; JaCoCo integrado no build |
| Portability | **Adequado** | Fat JAR portável; configuração de BD e SMTP não totalmente externalizada |

### Principais riscos a mitigar antes de produção

1. **Dockerfile** — containerizar a aplicação para deployment consistente e reproduzível
2. **Paginação** nos endpoints de listagem com potencial crescimento de dados (`/api/quotas/todas`, `/api/atletas`)

> CORS parametrizado: ✅ resolvido (externalizado para `cors.allowed-origin` com `@Value` e valor por defeito).
