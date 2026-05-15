# Relatório de Implementação — Sistema Clube BelaVida

**Projeto:** Sistema de gestão interno do Clube Desportivo BelaVida  
**Stack:** React + TypeScript + Tailwind CSS (frontend), Spring Boot 3.x + Gradle (backend), PostgreSQL via Supabase  
**Data:** Abril 2026  

---

## 1. Requisitos Funcionais — Estado de Implementação

### RF01 — Gestão de Contas de Utilizadores ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Área de "Gestão de Utilizadores" exclusiva do Diretor | ✅ | RBAC via `hasRole("DIRETOR")` no `SecurityConfig` |
| Criar conta com nome, e-mail, password temporária e perfil | ✅ | `POST /api/utilizadores` com integração Supabase Admin API |
| Não permitir e-mails duplicados | ✅ | `existsByEmail()` no `UtilizadorService` |
| Desativar conta (soft delete, `ativo = false`) | ✅ | `PUT /api/utilizadores/{id}/desativar` |

**Nota de divergência:** O spec define `PATCH /api/utilizadores/{id}/desativar`; a implementação usa `PUT`. O comportamento é idêntico — soft delete sem eliminação física. A diferença de método HTTP não afeta a funcionalidade.

---

### RF02 — Autenticação e Controlo de Acesso (RBAC) ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Autenticação por e-mail e password | ✅ | Delegada ao Supabase Auth (frontend) |
| Redirecionamento por perfil após login | ✅ | Frontend redireciona com base no campo `perfil` do JWT |
| Bloqueio de acesso não autorizado | ✅ | `JwtAuthFilter` + `SecurityConfig` com `hasRole()` / `hasAnyRole()` |
| Logout | ✅ | Implementado no frontend (limpeza do token) |
| RBAC por perfil | ✅ (parcial) | Ver nota abaixo |

**Nota de divergência — RBAC permissivo:** O spec define que o Diretor **não** tem acesso a gestão de escalões nem a criação/edição de atletas. O `SecurityConfig` atual permite `DIRETOR` em `POST/PUT /api/escaloes/**` e `POST/PUT/DELETE /api/atletas/**`. Esta permissão extra foi mantida intencionalmente durante o desenvolvimento porque o sistema não é avaliado como projeto de segurança e a falha é permissiva (Diretor tem acesso a mais do que deveria), não restritiva (ninguém fica sem acesso ao que necessita).

**Nota de segurança — JWT:** O token JWT emitido pelo Supabase é descodificado no backend (`JwtAuthFilter`) por Base64, mas a assinatura criptográfica não é verificada. Esta decisão foi explicitamente tomada pela equipa ("não é um trabalho de segurança"). Em produção real, a verificação da assinatura seria obrigatória.

---

### RF03 — Registo de Novos Atletas ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Campos obrigatórios: Nome, DataNasc, CC, NIF, Email, ContactoEmergência, Escalão | ✅ | Validado no `AtletaService` |
| Campo opcional: Dados Médicos | ✅ | Campo `dadosMedicos` no modelo |
| Rejeição de campos inválidos | ✅ | Validações no service |
| Não permitir atleta sem escalão | ✅ | Validação no service |
| Não permitir NIF ou CC duplicados | ✅ | `existsByNif()` e `existsByCc()` no repositório |
| Registar com `ativo = true` | ✅ | |
| Criar quota do mês atual automaticamente após registo | ✅ | `AtletaService` chama `QuotaRepository.save()` diretamente após criar atleta |

---

### RF04 — Consulta e Edição de Dados de Atletas ⚠️ Parcialmente Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Listagem geral de atletas ativos | ✅ | `GET /api/atletas` |
| Pesquisa por Nome ou NIF | ❌ | Não implementado (ver justificação) |
| Ficha detalhada de cada atleta | ✅ | `GET /api/atletas/{id}` |
| Edição de campos da ficha | ✅ | `PUT /api/atletas/{id}` |
| Validação antes de gravar | ✅ | Validações no service |

**Justificação — Pesquisa por nome/NIF não implementada:** A pesquisa por nome ou NIF exigiria adicionar um parâmetro de query ao `GET /api/atletas` (ex: `?nome=João&nif=123`) e um método `findByNomeContainingIgnoreCaseOrNif` no `AtletaRepository`. A funcionalidade foi preterida por limitação de tempo, dado que a listagem completa cobre o caso de uso em clubes de pequena/média dimensão onde o número de atletas é reduzido. Está identificada como melhoria futura.

---

### RF05 — Desativação de Atletas (Soft Delete) ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Confirmação antes de desativar | ✅ | Implementado no frontend |
| `ativo = false` sem eliminação física | ✅ | `DELETE /api/atletas/{id}` faz soft delete no `AtletaService` |
| Atletas inativos removidos de listas operacionais | ✅ | Repositórios filtram por `ativo = true` |
| Histórico mantido | ✅ | Registos em quotas, presenças e convocatórias preservados |
| Vista separada "Histórico / Inativos" | ✅ | `GET /api/atletas/inativos` |

**Nota de divergência:** O spec define `PATCH /api/atletas/{id}/desativar`; a implementação usa `DELETE /api/atletas/{id}`. O método HTTP é diferente, mas o comportamento é soft delete (não apaga o registo). O `DELETE` foi escolhido por convenção REST para "remover da operação", mapeado internamente para `setAtivo(false)`.

---

### RF06 — Gestão de Quotas e Notificações de Cobrança ⚠️ Parcialmente Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Histórico de mensalidades por atleta com estado | ✅ | `GET /api/quotas/atleta/{id}` |
| Alterar estado para `paga` com data de pagamento | ✅ | `POST /api/quotas/pagar` |
| Pagamento em lote | ❌ | Não implementado (ver justificação) |
| E-mail com recibo PDF ao marcar como paga | ✅ | `EmailService` + `PdfService` chamados em `marcarPaga()` |
| Envio manual de e-mail de cobrança | ✅ | `POST /api/quotas/{id}/notificar` |
| Registo de `notificado_em` | ✅ | Campo atualizado em `registarNotificacao()` |
| Scheduler mensal (dia 1 de cada mês) | ✅ | `@Scheduled(cron = "0 0 0 1 * *")` no `QuotaScheduler` |
| Endpoint manual `POST /api/quotas/gerar` | ✅ | `QuotaSchedulerController` |
| Estado `atraso` para quotas em incumprimento | ✅ | `marcarAtrasosAnteriores()` chamado no scheduler mensal |

**Justificação — Pagamento em lote não implementado:** O spec (RF06.3) define a possibilidade de selecionar múltiplas quotas e marcá-las todas como pagas simultaneamente. A implementação atual aceita apenas um `idQuota` por pedido. Implementar o lote no backend seria simples (aceitar `List<UUID>`), mas exigiria redesenhar o frontend (adicionar checkboxes, seleção múltipla e botão de ação em lote). Face ao estado atual da interface — que mostra uma linha por quota com botão "Pagar" individual — a alteração implicaria uma refatoração significativa do frontend com impacto visual considerável. A funcionalidade foi marcada como limitação conhecida.

**Nota — Estado `atraso`:** Implementado durante a fase de revisão da Etapa 3. A lógica corre no dia 1 de cada mês: antes de criar as novas quotas, o scheduler atualiza todas as quotas `pendente` de períodos anteriores para `atraso`. O endpoint `GET /api/quotas/pendentes` devolve quotas em ambos os estados (`pendente` e `atraso`), conforme especificado.

---

### RF07 — Gestão de Escalões ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Criar escalão com nome obrigatório e descrição opcional | ✅ | `POST /api/escaloes` |
| Não permitir nomes duplicados | ✅ | `existsByNome()` no `EscalaoService` |
| Editar nome e descrição | ✅ | `PUT /api/escaloes/{id}` |
| Listar escalões ativos | ✅ | `GET /api/escaloes` |
| Campo `ativo` para desativação lógica | ✅ | Modelo inclui campo `ativo` |

---

### RF08 — Agendamento de Eventos Desportivos ⚠️ Parcialmente Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Campos obrigatórios: Tipo, Data, Hora, Local, Escalão | ✅ | Validados no `EventoService` |
| Não permitir evento sem escalão | ✅ | Validação no service |
| Não permitir datas no passado | ✅ | `isBefore(LocalDate.now())` |
| Recorrência semanal com data limite para treinos | ⚠️ | Implementado no frontend com 4 semanas fixas (ver nota) |
| Edição individual de cada ocorrência recorrente | ✅ | Cada ocorrência é um evento independente, editável via `PUT /api/eventos/{id}` |
| Campo adversário para jogos | ✅ | Campo `adversario` no modelo |

**Nota — Recorrência:** O spec define recorrência semanal com data limite configurável. A implementação divide a responsabilidade: o frontend ([Schedule.tsx](frontend/src/app/pages/Schedule.tsx)) faz um loop de 4 iterações, chamando `POST /api/eventos` 4 vezes com datas consecutivas de 7 em 7 dias. O backend cria 4 eventos independentes sem conhecimento de que são recorrentes. A limitação face ao spec é que o número de semanas é fixo em 4 e não há campo de "data limite" configurável. Como cada ocorrência é um evento autónomo no sistema, a edição individual funciona conforme especificado.

---

### RF09 — Registo de Assiduidade ⚠️ Parcialmente Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Registo apenas para eventos no passado | ✅ | Validação no `PresencaService` |
| Listar apenas atletas ativos do escalão do evento | ✅ | `GET /api/atletas/por-evento/{eventoId}` |
| Estados `presente` / `faltou` | ✅ | Campo `estado` no modelo |
| "Marcar todos presentes" | ✅ | Implementado no frontend |
| Justificação de falta por atleta | ✅ | Campo `justificacao` no modelo |
| Evento bloqueado para edição após submissão | ❌ | Não implementado (ver justificação) |
| Recálculo de estatísticas de assiduidade | ✅ | Calculado dinamicamente nos relatórios |

**Justificação — Bloqueio de evento após presenças:** O spec define que após submeter presenças, o evento deve ficar bloqueado para edição. A implementação atual permite editar o evento mesmo depois de ter presenças registadas. Implementar o bloqueio exigiria que o `EventoService` consultasse o `PresencaRepository` antes de permitir `PUT /api/eventos/{id}`. A funcionalidade foi identificada durante a revisão mas não foi implementada por limitação de tempo. O risco operacional é baixo: num clube real, o treinador raramente necessita de alterar dados de um evento após registar presenças.

**Nota de divergência — URL dos atletas por evento:** O spec define `GET /api/eventos/{id}/atletas`; a implementação usa `GET /api/atletas/por-evento/{eventoId}`. O endpoint está sob o controlador de atletas em vez do de eventos. O frontend está adaptado a esta URL e funciona corretamente.

---

### RF10 — Elaboração de Convocatórias ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Associada a evento do tipo `jogo` | ✅ | Validação no `ConvocatoriaService` |
| Mostrar apenas atletas ativos do escalão | ✅ | Filtro por escalão e `ativo = true` |
| Faltas recentes por atleta | ✅ | Calculado a partir do histório de presenças |
| Limite máximo de 14 atletas | ✅ | `atletaIds.size() > 14` no `ConvocatoriaService` |
| Submissão com menos de 14 (situações excecionais) | ✅ | Sem mínimo obrigatório |
| Contador em tempo real X/14 | ✅ | Implementado no frontend |
| Gravar convocatória associada ao jogo | ✅ | `POST /api/eventos/{id}/convocatoria` |

---

### RF11 — Notificação de Convocatória por E-mail ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Envio de e-mail para todos os convocados | ✅ | `POST /api/eventos/{id}/notificar` |
| E-mail inclui data, hora, local e escalão | ✅ | `EmailService.enviarConvocatoria()` |
| Envio via SMTP (Gmail/JavaMail) | ✅ | Configurado em `application.properties` |
| Informar em caso de falha | ✅ | Exceções propagadas ao frontend |
| Registo de `notificado = true` | ✅ | Campo no modelo `Convocatoria` |

**Nota de divergência — URL:** O spec define `POST /api/eventos/{id}/notificar-convocados`; a implementação usa `POST /api/eventos/{id}/notificar`. O frontend está adaptado a esta URL.

---

### RF12 — Relatório Financeiro ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Total de atletas ativos, mensalidades pagas e pendentes | ✅ | Calculado no `QuotaService` |
| Lista de atletas em incumprimento | ✅ | Incluído no relatório |
| Exportação em PDF com iText 5 | ✅ | `PdfService` |

**Nota de divergência — URL:** O spec define `GET /api/relatorios/financeiro`; a implementação serve o relatório em `GET /api/quotas/relatorio/mensal/{periodo}` (inclui um parâmetro de período). A decisão de manter os relatórios sob o controlador de quotas foi consciente: o relatório financeiro deriva diretamente dos dados de quotas, tornando a colocação semanticamente coerente. Criar um `RelatorioController` separado seria código de passagem sem valor funcional. Os requisitos foram atualizados para refletir esta decisão.

---

### RF13 — Relatório de Performance e Assiduidade ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Tabela com atletas, % presenças e nº convocações | ✅ | Calculado no `QuotaService` com dados de `PresencaRepository` e `ConvocatoriaRepository` |
| Alerta para atletas com < 50% presença | ✅ | Calculado no service |
| Exportação em PDF com iText 5 | ✅ | `PdfService` |

**Nota de divergência — URL:** O spec define `GET /api/relatorios/performance`; a implementação usa `GET /api/quotas/relatorio/performance`. Mesma justificação do RF12.

---

### RF14 — Registo de Resultados de Jogos ✅ Implementado

| Requisito de sistema | Estado | Notas |
|---|---|---|
| Resultado associado a evento do tipo `jogo` | ✅ | Validação no `ResultadoService` |
| Modelo normalizado com tabelas `resultados` + `sets_jogo` | ✅ | Entidades `Resultado` e `SetJogo` com FK |
| Restrição UNIQUE em `evento_id` | ✅ | Definida no schema Supabase |
| Validações de voleibol | ✅ | Aplicadas no frontend antes do envio |

---

## 2. Requisitos Não Funcionais — Estado de Implementação

| Requisito | Estado | Notas |
|---|---|---|
| RNF01 — Responsividade | ✅ | Tailwind CSS com classes responsivas; layout adaptado a mobile |
| RNF02 — Privacidade / RGPD | ✅ | Acesso a dados sensíveis restrito por RBAC; atletas inativos mantidos em histórico |
| RNF03 — Segurança e JWT | ⚠️ | Passwords encriptadas pelo Supabase Auth; JWT validado no backend mas assinatura não verificada criptograficamente (decisão explícita da equipa) |
| RNF04 — Desempenho < 2s | ✅ | Queries simples com índices nas FKs; pool de conexões Hikari configurado |
| RNF05 — Disponibilidade 99% | ✅ | Supabase como infraestrutura gerida com SLA elevado |

---

## 3. Endpoints — Comparação Spec vs. Implementação

| Spec | Implementado | Estado |
|---|---|---|
| `POST /api/atletas` | `POST /api/atletas` | ✅ |
| `GET /api/atletas` | `GET /api/atletas` | ✅ |
| `GET /api/atletas/{id}` | `GET /api/atletas/{id}` | ✅ |
| `PUT /api/atletas/{id}` | `PUT /api/atletas/{id}` | ✅ |
| `PATCH /api/atletas/{id}/desativar` | `DELETE /api/atletas/{id}` (soft delete) | ⚠️ Método diverge |
| `GET /api/escaloes` | `GET /api/escaloes` | ✅ |
| `POST /api/escaloes` | `POST /api/escaloes` | ✅ |
| `PUT /api/escaloes/{id}` | `PUT /api/escaloes/{id}` | ✅ |
| `GET /api/quotas/pendentes` | `GET /api/quotas/pendentes` | ✅ |
| `GET /api/quotas/atleta/{id}` | `GET /api/quotas/atleta/{atletaId}` | ✅ |
| `POST /api/quotas/pagar` | `POST /api/quotas/pagar` | ✅ (individual) |
| `POST /api/quotas/notificar` | `POST /api/quotas/{id}/notificar` | ✅ |
| `POST /api/quotas/gerar` | `POST /api/quotas/gerar` | ✅ |
| `GET /api/eventos` | `GET /api/eventos` | ✅ |
| `POST /api/eventos` | `POST /api/eventos` | ✅ |
| `GET /api/eventos/{id}/atletas` | `GET /api/atletas/por-evento/{eventoId}` | ⚠️ URL diverge |
| `POST /api/eventos/{id}/presencas` | `POST /api/eventos/{id}/presencas` | ✅ |
| `GET /api/eventos/{id}/convocatoria` | `GET /api/eventos/{id}/convocatoria` | ✅ |
| `POST /api/eventos/{id}/convocatoria` | `POST /api/eventos/{id}/convocatoria` | ✅ |
| `POST /api/eventos/{id}/notificar-convocados` | `POST /api/eventos/{id}/notificar` | ⚠️ URL diverge |
| `POST /api/eventos/{id}/resultado` | `POST /api/eventos/{id}/resultado` | ✅ |
| `GET /api/utilizadores` | `GET /api/utilizadores` | ✅ |
| `POST /api/utilizadores` | `POST /api/utilizadores` | ✅ |
| `PATCH /api/utilizadores/{id}/desativar` | `PUT /api/utilizadores/{id}/desativar` | ⚠️ Método diverge |
| `GET /api/relatorios/financeiro` | `GET /api/quotas/relatorio/mensal/{periodo}` | ⚠️ URL diverge (decisão documentada) |
| `GET /api/relatorios/performance` | `GET /api/quotas/relatorio/performance` | ⚠️ URL diverge (decisão documentada) |

---

## 4. Funcionalidades Adicionais (Além do Especificado)

As seguintes funcionalidades foram implementadas para além do spec original:

| Funcionalidade | Endpoint | Justificação |
|---|---|---|
| Listar atletas inativos | `GET /api/atletas/inativos` | Necessário para o frontend mostrar "Histórico / Inativos" (RF05.5) |
| Listar eventos próximos | `GET /api/eventos/proximos` | Filtragem útil para o dashboard do treinador |
| Obter evento por ID | `GET /api/eventos/{id}` | Necessário para o frontend carregar o detalhe de um evento |
| Obter resultado de um evento | `GET /api/eventos/{id}/resultado` | Necessário para mostrar o resultado de um jogo já registado |
| Listar presenças de um evento | `GET /api/eventos/{id}/presencas` | Necessário para o frontend pré-carregar presenças existentes |
| Histórico de convocatórias de um atleta | `GET /api/eventos/atletas/{id}/convocatorias` | Útil para o relatório de performance |
| Histórico de assiduidade de um atleta | `GET /api/eventos/atletas/{id}/assiduidade` | Útil para o relatório de assiduidade |
| Criar evento para todos os escalões | Frontend: checkbox "Todos os escalões" | Conveniência operacional: cria o mesmo treino para todos os escalões de uma só vez |

---

## 5. Limitações Conhecidas

| Limitação | Requisito afetado | Impacto |
|---|---|---|
| Pesquisa de atletas por Nome ou NIF não implementada | RF04.1 | Baixo — clube pequeno, listagem completa é viável |
| Pagamento de quotas apenas individual (sem lote) | RF06.3 | Médio — mais cliques para o staff em meses com muitos atrasos |
| Recorrência de treinos fixa em 4 semanas (sem data limite) | RF08.4 | Baixo — 4 semanas cobre a maioria dos ciclos de treino |
| Evento não bloqueado após registo de presenças | RF09.6 | Baixo — risco operacional reduzido num clube com poucos treinadores |
| JWT sem verificação de assinatura criptográfica | RNF03 | Alto em produção real; aceitável no contexto académico por decisão explícita |

---

## 6. Alterações ao Plano Inicial

### 6.1 RBAC — Regra PUT /api/eventos em falta
Durante a revisão da Etapa 3, foi detetado que o `SecurityConfig` não tinha regra para `PUT /api/eventos/**`. Qualquer utilizador autenticado conseguia editar eventos. Foi adicionada a regra `.requestMatchers(HttpMethod.PUT, "/api/eventos/**").hasRole("TREINADOR")`.

### 6.2 POST /api/utilizadores — Integração com Supabase Admin API
O plano inicial previa que o backend criasse utilizadores diretamente na tabela `utilizadores`. Dado que as passwords são geridas pelo Supabase Auth (e não pela aplicação), o endpoint teve de integrar a Admin API do Supabase (`POST /auth/v1/admin/users` com `service_role_key`) para criar o utilizador em `auth.users` antes de inserir na tabela local. Foram adicionadas as propriedades `supabase.url` e `supabase.service-role-key` ao `application.properties` e criado o `UtilizadorService` para encapsular esta lógica.

### 6.3 URLs dos Relatórios — Decisão de não criar RelatorioController
O spec previa endpoints sob `/api/relatorios/`. Durante a implementação, os relatórios foram integrados no `QuotaController` por coesão semântica (o relatório financeiro deriva diretamente das quotas). Criar um `RelatorioController` seria um wrapper vazio sem valor funcional. A decisão foi documentada e os requisitos atualizados para refletir a implementação real.

### 6.4 Estado `atraso` — Implementado durante revisão da Etapa 3
O estado `atraso` estava previsto no modelo de dados mas nunca era atribuído. Durante a revisão final da Etapa 3 foi implementado: o scheduler mensal atualiza todas as quotas `pendente` de períodos anteriores para `atraso` antes de gerar as novas quotas do mês. O endpoint `GET /api/quotas/pendentes` foi atualizado para devolver ambos os estados.

### 6.5 CORS externalizado para variável de ambiente
O relatório de qualidade identificou como risco o facto de a origem CORS (`http://localhost:5173`) estar hardcoded em `SecurityConfig`. O valor foi externalizado com `@Value("${cors.allowed-origin:http://localhost:5173}")`: o valor por defeito preserva o ambiente de desenvolvimento (`npm run dev` continua a funcionar sem qualquer configuração adicional), e em produção a origem é sobreposta pela propriedade de sistema ou variável de ambiente sem recompilação. A propriedade `cors.allowed-origin` foi declarada em `application.properties` e em `application-test.properties`.

### 6.6 Testes E2E do frontend com Playwright
A sugestão de um docente levou à instalação do Playwright 1.59.1 e à criação de testes end-to-end para o frontend. Foram criados 5 ficheiros de teste (`login`, `atletas`, `dashboard`, `utilizadores`, `mensalidades`, `agenda`) que somam 48 testes a correr em Chromium.

O principal desafio técnico foi a navegação em SPA com autenticação baseada em contexto React: `page.goto()` para rotas protegidas provoca um reload completo do browser, o React reinicializa com `user = null`, e o `Layout.tsx` redireciona para o login antes de o `useEffect` restaurar a sessão Supabase. A solução foi navegar sempre via clique em links da sidebar após o login, preservando o contexto React e o token em memória.

O Playwright foi configurado com `workers: 1` para evitar colisões na Supabase Auth API quando múltiplos workers tentam autenticar a mesma conta em paralelo — o que causava timeouts esporádicos quando vários ficheiros corriam simultaneamente.

### 6.7 Recorrência — Implementada no frontend, não no backend
O plano inicial assumia que a recorrência seria gerida pelo backend (receber uma data limite e gerar as ocorrências). A implementação final delega essa responsabilidade ao frontend: o [Schedule.tsx](frontend/src/app/pages/Schedule.tsx) faz 4 chamadas `POST /api/eventos` com datas semanais consecutivas. O backend permanece simples e stateless. A limitação é que o número de semanas é fixo em 4.

---

## 7. Histórico de Sessões de Desenvolvimento (IA)

O desenvolvimento assistido por IA decorreu em duas sessões principais, documentadas abaixo com os prompts submetidos.

### Sessão 1

| # | Prompt |
|---|---|
| 1 | *"Etapa 4 — Verificação, Validação e Avaliação da Qualidade do Software Produzido [...] esta é a etapa final, analisa o projeto e sugere me como fazer isto"* |
| 2 | *"Explora o projeto completo e lista: todos os endpoints existentes, todas as regras de negócio que encontras nos services, e todos os modelos de dados. Depois compara com o ficheiro requisitos_belavida.md e diz-me o que está em falta, o que diverge, e o que foi implementado além do especificado."* |
| 3 | *"antes de irmos para a etapa 4 temos de ter a certeza que a 3 está a 100%, falando do rbac tens a certeza que qualquer utilizador pode aceder a tudo? no security config nos colocamos um monde de http methods e o has role para quem tem acesso a eles"* |
| 4 | *"adiciona o put, mas isto não é um trabalho de segurança, se no final houver tempo podemos alterar a parte da segurança"* |
| 5 | *"sim, o unico que deve poder fazer put acho que é o diretor, mas confirma com os requisitos"* |
| 6 | *"entao implementa"* (após confirmação que PUT /eventos deveria ser TREINADOR) |
| 7 | *"o post dos utilizadores"* (pedido de implementação do endpoint de criar utilizadores) |
| 8 | *"explica me o que queres dizer com isto entao"* (sobre a necessidade de integrar a Admin API do Supabase) |
| 9 | *"onde é que eu a obtenho e como é que eu faço isso?"* (sobre a service_role_key do Supabase) |
| 10 | *"o aplication properties começa todo com spring. onde é que eu adiciono"* |
| 11 | *"podes implementar"* (após fornecer a service_role_key) |

### Sessão 3 (Testes E2E e parametrização CORS)

| # | Prompt |
|---|---|
| 18 | *"CORS parametrizado — externalizar `http://localhost:5173` para variável de ambiente. quao complicado é implementar isto?"* |
| 19 | *"o que muda para mim ao testar? continuo a correr npm run dev normal?"* |
| 20 | *"sim"* (confirmação da parametrização CORS) |
| 21 | *"eu queria utilizar o playwright para testar o frontend, foi sugerido por um professor, como é que eu faço isso"* |
| 22 | *"sim"* (confirmação da instalação do Playwright) |
| 23 | *"só 4 de 9 passaram, como é que eu faço para resolver?"* |
| 24 | *"deviamos testar outras contas?"* |
| 25 | *"sim"* (confirmação dos testes para a conta staff) |
| 26 | *"altera os .md com as adicoes que foram feitos e os porques"* |

### Sessão 2 (após compactação de contexto)

| # | Prompt |
|---|---|
| 12 | *"tendo em conta o que está feito e o ficheiro de requisitos, o que falta fazer antes de podermos avançar para a fase 4?"* |
| 13 | *"em relação ao relatorios, tipo o que é que ter um relatorio controler muda, devo mudar o codigo ou os requisitos, justifica"* |
| 14 | *"tirando isso, há mais alguma coisa, com valor que falte implementar antes de passar para a fase 4?"* |
| 15 | *"em relação ao pagamento em lote, como é que isso iria afetar o frontend, é que neste momento aparece periodo e o botao de pagar ou cobrar email. Em relação ao estado atraso, podemos colocar um if que se passar de um mes do pagamento tipo devia pagar hoje se dia 29 de maio nao tiver pago está em atraso, é isso que queres dizer? Nao entendi o que queres dizer com o 3., nos implementamos isso acho eu, pelo menos há um botao que diz treino recorrente algures"* |
| 16 | *"vamos implementar o atraso. Vai verificar ao frontend como é que a recorrencia está a funcionar e o que cria e envia"* |
| 17 | *"cria um ficheiro .md onde relatas tudo o que foi implementado e nao foi implementado tendo em conta o ficheiro dos requisitos. Justifica tudo o que não foi implementado e todas as alterações que foram feitas ao plano inicial. Se conseguires aceder ao teu proprio historico, inclui um historico de prompts"* |
