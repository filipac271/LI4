# Relatório de Cobertura de Testes — Clube BelaVida Backend

**Gerado em:** 2026-04-29 (atualizado após Part C2)  
**Ferramenta:** JaCoCo 0.8.11  
**Framework de testes:** JUnit 5 + Mockito + Spring MockMvc  
**Total de testes:** 173 (83 unitários + 89 integração + 1 contexto)  
**Resultado:** 173/173 PASSED — BUILD SUCCESSFUL

---

## 1. Totais Globais

| Métrica | Coberto | Total | Cobertura |
|---|---|---|---|
| Instruções | 2 203 | 4 721 | **47 %** |
| Linhas | 471 | 968 | **49 %** |
| Branches | 54 | 104 | **52 %** |
| Métodos | 125 | 169 | **74 %** |

> A configuração JaCoCo exclui deliberadamente `ApiApplication`, `model/**` e `repository/**` (código gerado/boilerplate sem lógica testável). Os números acima reflectem apenas a lógica de negócio real.

---

## 2. Cobertura por Classe

### 2.1 Services — Cobertura Total ou Quase Total

| Classe | Cobertura | Notas |
|---|---|---|
| `AtletaService` | **100 %** | Todos os métodos, paths de erro e validações |
| `ConvocatoriaService` | **100 %** | Incluindo limites (>14 atletas, tipo não-jogo) |
| `EscalaoService` | **100 %** | Criar, editar, listar |
| `EventoService` | **100 %** | Todos os paths de validação |
| `UtilizadorService` | **100 %** | Incluindo simulação de resposta Supabase via RestTemplate mock |
| `SecurityConfig` | **100 %** | Carregado nos testes de integração |
| `QuotaService` | **99 %** | 4 instruções não cobertas: branch interno no cálculo de assiduidade com lista vazia (comportamento defensivo) |

### 2.2 Controllers — Cobertura por Classe

Todos os controllers foram testados via MockMvc com cenários de RBAC, validação e propagação de erros.

| Classe | Cobertura | Endpoints testados |
|---|---|---|
| `UtilizadorController` | **100 %** | GET, POST, PUT desativar |
| `EscalaoController` | **100 %** | GET, POST, PUT; RBAC (TREINADOR → 403 em escrita) |
| `PresencaController` | **100 %** | GET presenças/assiduidade, POST lote; evento futuro → 400 |
| `ResultadoController` | **100 %** | GET (com/sem resultado → 200/204), POST; tipo treino → 400 |
| `EventoController` | **83 %** | GET, POST, PUT, DELETE; falta `/proximos` com 401 |
| `ConvocatoriaController` | **100 %** | GET, POST lote, POST notificar; todos os paths de erro cobertos |
| `QuotaController` | **74 %** | GET pendentes/todas/atleta, POST criar/pagar/notificar, GET relatório mensal |
| `AtletaController` | **63 %** | GET, POST, PUT, DELETE; `por-evento` não tem integração |
| `QuotaSchedulerController` | **50 %** | Apenas o endpoint principal |

### 2.3 Componentes com Cobertura Baixa — Justificação

| Classe | Cobertura | Justificação |
|---|---|---|
| `EmailService` | **0 %** | Dependência externa (JavaMail/SMTP). Mockada em todos os testes. Testar requereria um servidor SMTP de teste (ex. GreenMail); fora do âmbito desta fase. |
| `PdfService` | **0 %** | Geração de PDF com iTextPDF. Mockada em todos os testes. A saída binária não é testável com asserções simples; o correto seria comparação de PDFs renderizados, fora do âmbito. |
| `JwtAuthFilter` | **21 %** | O filter é exercitado nos testes de integração mas sem token JWT real — o path de autenticação completo (decodificação Base64 + lookup na BD) não é executado. Testar corretamente requereria gerar um JWT Supabase válido em contexto de teste. |
| `QuotaScheduler` | **35 %** | A lógica do `@Scheduled` e do `@PostConstruct` é difícil de acionar deterministicamente em testes de unidade. O método `gerarQuotasMensais` só corre no dia 1 de cada mês; nos testes o `@PostConstruct` encontra a BD vazia (H2) e não faz nada. |
| `PresencaService` | **6 %** | Service não foi incluído nos testes unitários desta fase (prioridade mais baixa face aos services centrais). |
| `ResultadoService` | **7 %** | Idem. |

---

## 3. Testes Unitários (Part B)

Cada método público de cada service foi testado isoladamente com Mockito. A estratégia foi: **caminho feliz + todos os paths de erro**.

| Classe de Teste | Testes | Services Cobertos |
|---|---|---|
| `QuotaServiceTest` | 21 | `listarPendentes`, `marcarAtrasosAnteriores`, `listarPorAtleta`, `criar`, `marcarPaga`, `registarNotificacao`, `gerarRelatorioPerformance`, `gerarRelatorioMensal` |
| `AtletaServiceTest` | 18 | `listarAtivos`, `listarInativos`, `listarAtivosPorEvento`, `registar`, `atualizar`, `buscarPorId`, `desativar` |
| `ConvocatoriaServiceTest` | 13 | `listarPorEvento`, `listarPorAtleta`, `registarEmLote`, `marcarNotificado` |
| `EventoServiceTest` | 17 | `listarTodos`, `listarProximos`, `listarPorTipo`, `criar`, `buscarPorId`, `atualizar`, `cancelar` |
| `EscalaoServiceTest` | 6 | `listarAtivos`, `criar`, `editar` |
| `UtilizadorServiceTest` | 8 | `listar`, `criar`, `desativar` |
| **Total** | **83** | |

---

## 4. Testes de Integração (Part C)

Testes end-to-end HTTP com Spring MockMvc, H2 em memória e `@WithMockUser` para simular diferentes roles. Cada teste verifica:
- Routing correto (o endpoint existe)
- RBAC (role errado → 403, sem auth → 401)
- Serialização JSON (body correto)
- Propagação de erros do service (400/404)

| Classe de Teste | Testes | Cenários principais |
|---|---|---|
| `AtletaControllerTest` | 14 | STAFF/TREINADOR/sem-auth; NIF duplicado; GET por ID |
| `QuotaControllerTest` | 13 | TREINADOR sem acesso; pagar/notificar/relatório PDF |
| `EventoControllerTest` | 14 | STAFF vs TREINADOR; criação no passado; cancelar inexistente |
| `UtilizadorControllerTest` | 11 | Apenas DIRETOR; STAFF e TREINADOR bloqueados |
| `EscalaoControllerTest` | 10 | TREINADOR → 403 em escrita; nome duplicado; editar inexistente |
| `ConvocatoriaControllerTest` | 12 | STAFF → 403 em POST; limite 14 atletas; notificar; paths de erro |
| `PresencaControllerTest` | 9 | STAFF → 403 em POST; evento futuro; assiduidade |
| `ResultadoControllerTest` | 7 | 204 sem resultado; 400 tipo não-jogo; STAFF → 403 |
| `ApiApplicationTests` | 1 | Context loads |
| **Total** | **91** | |

---

## 5. Alterações ao Código de Produção Derivadas dos Testes

Os testes revelaram e motivaram duas correções ao código de produção:

1. **`SecurityConfig` — AuthenticationEntryPoint**  
   Sem este bean, o Spring Security devolvia **403** para pedidos sem autenticação em vez de **401**. O comportamento correto segundo HTTP é 401 (não autenticado) vs 403 (autenticado mas sem permissão). Adicionado `exceptionHandling` com `authenticationEntryPoint` que devolve 401.

2. **`QuotaService` — estado `atraso`**  
   Descoberto durante a fase de análise (antes dos testes): quotas pendentes de meses anteriores nunca transitavam para `atraso`. Implementado `marcarAtrasosAnteriores()` e integrado no `QuotaScheduler`. Testado com 2 casos unitários.

---

## 6. O que Falta para Atingir 80%+

A cobertura global de instruções está atualmente em **46 %**. Os controllers secundários foram adicionados nesta revisão (+3 %), passando de 136 para 171 testes. Para atingir 80%+ seria necessário:

| Acção | Ganho estimado |
|---|---|
| Adicionar `PresencaServiceTest` e `ResultadoServiceTest` | +8–10 % |
| Testar `JwtAuthFilter` com token JWT real (ex. biblioteca `java-jwt` + chave de teste) | +3–4 % |
| Testar `QuotaScheduler` diretamente via `@SpringBootTest` com dados H2 pré-populados | +2–3 % |
| Testar `AtletaController` `/por-evento` e restantes paths | +1–2 % |

Estes ganhos estão fora do âmbito da Etapa 4 mas documentados aqui para trabalho futuro.
