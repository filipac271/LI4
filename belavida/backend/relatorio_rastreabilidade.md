# Matriz de Rastreabilidade — RF → Testes

**Gerado em:** 2026-05-06  
**Total de testes:** 173 (83 unitários + 89 integração + 1 contexto)  
**Resultado:** 173/173 PASSED — BUILD SUCCESSFUL

Cada requisito funcional (RF01–RF14) está mapeado aos testes que o verificam, com referência à classe de teste e nome do método.

---

## Legenda

| Sigla | Significado |
|---|---|
| `AST` | `AtletaServiceTest` |
| `CST` | `ConvocatoriaServiceTest` |
| `EST` | `EscalaoServiceTest` |
| `EVT` | `EventoServiceTest` |
| `QST` | `QuotaServiceTest` |
| `UST` | `UtilizadorServiceTest` |
| `ACT` | `AtletaControllerTest` |
| `CCT` | `ConvocatoriaControllerTest` |
| `ECT` | `EscalaoControllerTest` |
| `EvCT` | `EventoControllerTest` |
| `PCT` | `PresencaControllerTest` |
| `QCT` | `QuotaControllerTest` |
| `RCT` | `ResultadoControllerTest` |
| `UCT` | `UtilizadorControllerTest` |

---

## RF01 — Gestão de Contas de Utilizadores

> A Direção pode criar e gerir as contas de acesso dos funcionários.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF01.1 — Área de "Gestão de Utilizadores" restrita ao Diretor | Outros roles recebem 403 | `UCT::listar_comStaff_403`, `UCT::listar_comTreinador_403`, `UCT::criar_comStaff_403`, `UCT::desativar_comStaff_403` |
| RF01.2 — Criar conta com nome, e-mail, password e perfil | Conta criada e devolvida | `UST::criar_perfilStaff_valido_criaUtilizador`, `UST::criar_perfilTreinador_valido_criaUtilizador`, `UCT::criar_comDiretor_201` |
| RF01.3 — Rejeitar e-mail duplicado | Lança exceção / devolve 400 | `UST::criar_emailDuplicado_lancaExcecao`, `UCT::criar_emailDuplicado_400` |
| RF01.4 — Desativar conta (soft delete, `ativo = false`) | Estado alterado; revogação imediata | `UST::desativar_utilizadorExiste_ficaInativo`, `UST::desativar_utilizadorInexistente_lancaExcecao`, `UCT::desativar_comDiretor_200`, `UCT::desativar_inexistente_400` |

---

## RF02 — Autenticação e Controlo de Acesso (RBAC)

> Autenticação segura e acesso restrito por perfil.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF02.3 — Bloquear pedidos sem autenticação com 401 | Spring Security retorna 401 (não 403) | `UCT::listar_semAuth_401`, `ACT::listar_semAuth_401`, `QCT::listarPendentes_semAuth_401`, `EvCT::listarTodos_semAuth_401`, `ECT::listarAtivos_semAuth_401`, `PCT::listarPorEvento_semAuth_401`, `RCT::buscarResultado_semAuth_401`, `CCT::listarPorEvento_semAuth_401` |
| RF02.5 — Permissões por perfil: Staff sem acesso a eventos, Treinador sem acesso a quotas | Roles errados recebem 403 | Todos os testes `*_403` nos 8 ficheiros de integração (32 testes de RBAC no total) |
| RF02.5 — JWT validado e assinatura ES256 verificada em cada pedido | `JwtAuthFilter` verifica assinatura via chave pública JWKS; filter chain ativo nos testes de integração | `ApiApplicationTests::contextLoads` + comportamento implícito em todos os 89 testes de integração |

---

## RF03 — Registo de Novos Atletas

> O Staff pode registar um novo atleta com os seus dados.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF03.1-4 — Formulário com campos obrigatórios; rejeitar escalão inexistente | Exceções lançadas para dados inválidos | `AST::registar_dadosValidos_criaAtletaEQuota`, `AST::registar_escalaoInexistente_lancaExcecao`, `AST::registar_semEscalao_lancaExcecao` |
| RF03.5 — Rejeitar NIF ou CC duplicados | Exceção lançada; HTTP 400 devolvido | `AST::registar_nifDuplicado_lancaExcecao`, `AST::registar_ccDuplicado_lancaExcecao` |
| RF03.6 — Gravar atleta com `ativo = true` | Campo verificado no objeto gravado | `AST::registar_dadosValidos_criaAtletaEQuota` |
| RF03.7 — Criar automaticamente quota do mês atual após registo | Quota criada via ArgumentCaptor | `AST::registar_dadosValidos_criaAtletaEQuota` |
| RF03 — Endpoint HTTP (STAFF → 201, TREINADOR → 403) | RBAC e serialização JSON | `ACT::criar_comStaff_201`, `ACT::criar_comTreinador_403` |

---

## RF04 — Consulta e Edição de Dados de Atletas

> O Staff pode consultar e editar a ficha de um atleta.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF04.1 — Listagem de atletas ativos | Lista devolvida; lista vazia tratada | `AST::listarAtivos_devolveSoAtivos`, `AST::listarAtivos_semAtivos_listaVazia`, `ACT::listar_comStaff_200` |
| RF04.2 — Ficha individual por ID | Atleta encontrado e não encontrado | `AST::buscarPorId_atletaExiste_devolve`, `AST::buscarPorId_atletaInexistente_lancaExcecao` |
| RF04.3-4 — Editar campos e escalão com validação | Campos atualizados; erros tratados | `AST::atualizar_atletaExiste_atualizaCampos`, `AST::atualizar_atletaInexistente_lancaExcecao`, `AST::atualizar_comNovoEscalao_atualizaEscalao`, `AST::atualizar_escalaoInexistente_lancaExcecao`, `ACT::atualizar_comStaff_200` |

---

## RF05 — Desativação de Atletas (Soft Delete)

> O Staff pode desativar o registo de um atleta sem eliminar o histórico.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF05.1-2 — Desativar com `ativo = false`; sem eliminação física | Estado verificado no objeto | `AST::desativar_atletaAtivo_ficaInativo`, `AST::desativar_atletaInexistente_lancaExcecao`, `ACT::desativar_comStaff_200` |
| RF05.5 — Vista separada de inativos | Lista de inativos devolvida | `AST::listarInativos_devolveSoInativos` |

---

## RF06 — Gestão de Quotas e Notificações de Cobrança

> O Staff pode registar pagamentos, marcar atrasos e notificar atletas.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF06.1 — Histórico de quotas por atleta e listagem de pendentes | Listas devolvidas por estado | `QST::listarPorAtleta_atletaExiste_devolveLista`, `QST::listarPendentes_devolvePendentesEAtraso`, `QST::listarPendentes_semQuotas_devolveLista_Vazia`, `QCT::listarPorAtleta_comStaff_200`, `QCT::listarPendentes_comStaff_200`, `QCT::listarTodas_comStaff_200` |
| RF06.2 — Marcar quota como paga; rejeitar quota já paga | Estado alterado; duplicado rejeitado | `QST::marcarPaga_quotaPendente_marcaEEnviaEmail`, `QST::marcarPaga_quotaEmAtraso_marcaComoPaga`, `QST::marcarPaga_quotaJaPaga_lancaExcecao`, `QCT::marcarPaga_comStaff_200`, `QCT::marcarPaga_jaEstaPaga_400` |
| RF06.5-6 — Notificação manual com registo de `notificado_em` | Email enviado; data registada | `QST::registarNotificacao_quotaExiste_enviaEmail`, `QST::registarNotificacao_quotaInexistente_lancaExcecao`, `QCT::notificar_comStaff_200` |
| RF06.7 — Scheduler: marcar quotas em atraso automaticamente | Estado atualizado / lista vazia tratada | `QST::marcarAtrasosAnteriores_atualizaEstado`, `QST::marcarAtrasosAnteriores_semQuotas_naoGuarda` |
| RF06 — Treinador sem acesso a quotas | 403 devolvido | `QCT::listarPendentes_comTreinador_403`, `QCT::criar_comTreinador_403` |

---

## RF07 — Gestão de Escalões

> O Staff pode criar e gerir os escalões do clube.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF07.1 — Criar escalão com nome obrigatório | Escalão criado com `ativo = true` | `EST::criar_dadosValidos_persisteComAtivo`, `ECT::criar_comStaff_201` |
| RF07.2 — Rejeitar nomes duplicados | Exceção / HTTP 400 | `ECT::criar_nomeDuplicado_400` |
| RF07.3 — Editar nome e descrição | Campos atualizados; inexistente → 400 | `EST::editar_escalaoExiste_atualizaCampos`, `EST::editar_escalaoInexistente_lancaExcecao`, `ECT::editar_comStaff_200`, `ECT::editar_inexistente_400` |
| RF07.4 — Listar escalões ativos | Lista devolvida; TREINADOR tem acesso | `EST::listarAtivos_devolveSoAtivos`, `EST::listarAtivos_semAtivos_listaVazia`, `ECT::listarAtivos_comTreinador_200`, `ECT::listarAtivos_comStaff_200` |
| RF07.5 — Campo `ativo` para desativação lógica | Desativação sem eliminação física | `EST::editar_comAtivoFalse_desativaEscalao` |
| RF07 — Treinador sem acesso a escrita | 403 devolvido | `ECT::criar_comTreinador_403`, `ECT::editar_comTreinador_403` |

---

## RF08 — Agendamento de Eventos Desportivos

> O Treinador pode agendar treinos e jogos.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF08.1-2 — Formulário com tipo, data, hora, local, escalão obrigatório | Criação válida; escalão inexistente rejeitado | `EVT::criar_eventoTreino_valido_cria`, `EVT::criar_eventoJogo_valido_cria`, `EVT::criar_escalaoInexistente_lancaExcecao`, `EVT::criar_semEscalao_lancaExcecao` |
| RF08.3 — Rejeitar datas no passado | Exceção / HTTP 400 | `EVT::criar_dataNoPassado_lancaExcecao`, `EvCT::criar_dataPassado_400` |
| RF08.1 — Rejeitar tipo inválido | Exceção lançada | `EVT::criar_tipoInvalido_lancaExcecao` |
| RF08 — Editar e cancelar evento | Atualização e remoção correctas | `EVT::atualizar_eventoExiste_atualizaCampos`, `EVT::atualizar_eventoInexistente_lancaExcecao`, `EVT::cancelar_eventoExiste_apaga`, `EVT::cancelar_eventoInexistente_lancaExcecao`, `EvCT::atualizar_comTreinador_200`, `EvCT::cancelar_comTreinador_200`, `EvCT::cancelar_inexistente_400` |
| RF08 — Apenas TREINADOR pode criar/editar/cancelar | Staff recebe 403 | `EvCT::criar_comStaff_403`, `EvCT::atualizar_comStaff_403`, `EvCT::cancelar_comStaff_403` |

---

## RF09 — Registo de Assiduidade

> O Treinador pode registar presenças e calcular assiduidade.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF09.1 — Apenas eventos passados podem ter presenças | Evento futuro → HTTP 400 | `PCT::registarEmLote_eventoFuturo_400` |
| RF09.3-5 — Registar estado `presente`/`faltou` com justificação | Registo bem-sucedido | `PCT::registarEmLote_comTreinador_200` |
| RF09.7 — Calcular percentagem de assiduidade | Percentagem devolvida; atleta inexistente → 400 | `PCT::calcularAssiduidade_comTreinador_200`, `PCT::calcularAssiduidade_atletaInexistente_400` |
| RF09 — Apenas TREINADOR pode registar presenças | Staff recebe 403 | `PCT::registarEmLote_comStaff_403` |
| RF09.2 — Listar atletas ativos de um escalão (para pré-preencher lista) | Atletas filtrados por evento | `AST::listarAtivosPorEvento_eventoExiste_devolveAtletas`, `AST::listarAtivosPorEvento_eventoInexistente_lancaExcecao` |

---

## RF10 — Elaboração de Convocatórias

> O Treinador pode elaborar uma convocatória para um jogo.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF10.1 — Convocatória apenas para eventos do tipo `jogo` | Tipo não-jogo → exceção | `CST::registarEmLote_eventoNaoJogo_lancaExcecao` |
| RF10.4 — Máximo de 14 atletas | Acima do limite → exceção / HTTP 400 | `CST::registarEmLote_maisDe14Atletas_lancaExcecao`, `CCT::registarEmLote_limiteExcedido_400` |
| RF10.7 — Convocatória gravada na BD (com substituição) | Nova convocatória apaga a anterior | `CST::registarEmLote_jogoValido_substituiConvocatorias`, `CST::registarEmLote_comConvocatoriasExistentes_apagaAntes`, `CCT::registarEmLote_comTreinador_200` |
| RF10.2 — Consultar convocatória existente | Lista devolvida; evento inexistente → 400 | `CST::listarPorEvento_eventoExiste_devolveConvocatorias`, `CST::listarPorEvento_eventoInexistente_lancaExcecao`, `CCT::listarPorEvento_comTreinador_200`, `CCT::listarPorEvento_eventoInexistente_400` |
| RF10 — Apenas TREINADOR pode criar convocatória | Staff recebe 403 | `CCT::registarEmLote_comStaff_403` |

---

## RF11 — Notificação de Convocatória por E-mail

> O Treinador pode notificar os atletas convocados por e-mail.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF11.1 — Acionar envio de e-mail para todos os convocados | Emails enviados e campo `notificado` marcado | `CST::marcarNotificado_comConvocados_enviaEmailsEMarca`, `CCT::notificar_comTreinador_200` |
| RF11.4 — Sem convocados, nenhum e-mail é enviado | Método não envia emails | `CST::marcarNotificado_semConvocados_naoEnviaEmails` |
| RF11.4 — Evento inexistente devolvido ao chamador | Exceção / HTTP 400 | `CST::marcarNotificado_eventoInexistente_lancaExcecao`, `CCT::notificar_eventoInexistente_400` |
| RF11 — Apenas TREINADOR pode notificar | Staff recebe 403 | `CCT::notificar_comStaff_403` |
| RF11.3 — Envio via SMTP | `EmailService` testado por mock (comportamento externo) | `EmailService` mockado em todos os 89 testes de integração |

---

## RF12 — Relatório Financeiro (Dashboard da Direção)

> O Diretor pode consultar o estado financeiro e descarregar o relatório em PDF.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF12.1-3 — Dados financeiros: quotas pagas, pendentes, lista de incumprimentos | Cálculo e filtragem por período | `QST::gerarRelatorioMensal_comQuotas_filtraPeriodoEGeraPdf`, `QST::gerarRelatorioMensal_semQuotasNoPeriodo_listaVazia` |
| RF12.4 — Download em PDF (iText 5) | Content-Type `application/pdf` verificado | `QCT::relatorioMensal_comStaff_200` |

---

## RF13 — Relatório de Performance e Assiduidade (Dashboard da Direção)

> O Diretor pode consultar a performance e assiduidade dos atletas.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF13.1-3 — Tabela de atletas com % presenças e convocações; alerta < 50% | Cálculo e geração de PDF | `QST::gerarRelatorioPerformance_comDados_calculaEGeraPdf`, `QST::gerarRelatorioPerformance_semPresencas_assiduidadeZero` |

---

## RF14 — Registo de Resultados de Jogos

> O Treinador pode registar o resultado de um jogo ao nível dos sets.

| Req. sistema | Verificação | Testes |
|---|---|---|
| RF14.1 — Resultado apenas para eventos do tipo `jogo` | Tipo não-jogo → HTTP 400 | `RCT::gravarResultado_naoEJogo_400` |
| RF14.2 — Marcador ao nível dos sets (tabelas `resultados` + `sets_jogo`) | Resultado criado com sets; `setsBelavida` verificado | `RCT::gravarResultado_comTreinador_201` |
| RF14.4 — Um resultado por jogo (UNIQUE em `evento_id`) | Resultado existente é substituído (lógica no service) | Coberto pela lógica de `ResultadoService.gravarResultado` (usa `findByEvento().orElse(new Resultado())`) |
| RF14 — Consultar resultado existente | 200 com dados / 204 se ainda não registado | `RCT::buscarResultado_comStaff_200`, `RCT::buscarResultado_semResultado_204`, `RCT::buscarResultado_eventoInexistente_400` |
| RF14 — Apenas TREINADOR pode gravar resultado | Staff recebe 403 | `RCT::gravarResultado_comStaff_403` |
| RF14.3 — Validações de voleibol (25 pts, diferença de 2, etc.) | Aplicadas no frontend — não testadas no backend | *(fora do âmbito dos testes de backend)* |

---

## Resumo de Cobertura de Requisitos

| RF | Descrição | Testes unitários | Testes integração | Estado |
|---|---|:---:|:---:|:---:|
| RF01 | Gestão de contas de utilizadores | 4 | 7 | ✅ Coberto |
| RF02 | Autenticação e RBAC | — | 8 × 401 + 32 × 403 | ✅ Coberto |
| RF03 | Registo de novos atletas | 5 | 2 | ✅ Coberto |
| RF04 | Consulta e edição de atletas | 6 | 2 | ✅ Coberto |
| RF05 | Desativação de atletas | 3 | 1 | ✅ Coberto |
| RF06 | Gestão de quotas e notificações | 8 | 7 | ✅ Coberto |
| RF07 | Gestão de escalões | 5 | 6 | ✅ Coberto |
| RF08 | Agendamento de eventos | 8 | 7 | ✅ Coberto |
| RF09 | Registo de assiduidade | 2 | 4 | ✅ Coberto |
| RF10 | Elaboração de convocatórias | 6 | 4 | ✅ Coberto |
| RF11 | Notificação de convocatória | 3 | 3 | ✅ Coberto |
| RF12 | Relatório financeiro | 2 | 1 | ✅ Coberto |
| RF13 | Relatório de performance | 2 | — | ✅ Coberto |
| RF14 | Registo de resultados de jogos | — | 5 | ✅ Coberto |

**Todos os 14 requisitos funcionais têm pelo menos um teste que os verifica.**

---

## Complemento — Testes E2E Frontend (Playwright)

**Ferramenta:** Playwright 1.59.1 (Chromium)  
**Total:** 48 testes / 48 PASSED  
**Objetivo:** validar o comportamento da interface de utilizador ponta-a-ponta, complementando a cobertura de backend acima.

Estes testes não substituem os testes de backend — verificam que o frontend invoca os endpoints correctos, apresenta os dados, aplica as restrições de RBAC visíveis ao utilizador e processa erros de validação nos formulários.

| Ficheiro E2E | Testes | RFs verificados (perspectiva frontend) |
|---|---|---|
| `login.spec.ts` | 4 | RF02 — autenticação, validação de campos, redirect pós-login |
| `atletas.spec.ts` | 7 | RF02 (RBAC "Novo Atleta"), RF03 (formulário + validação), RF04 (listagem + pesquisa) |
| `dashboard.spec.ts` | 11 | RF02 (RBAC por perfil nas 3 contas), RF12 (Relatório Financeiro visível), RF13 (Performance visível) |
| `utilizadores.spec.ts` | 7 | RF01 (formulário + validação + desativar), RF02 (só diretor acede) |
| `mensalidades.spec.ts` | 6 | RF02 (RBAC: staff acede, treinador excluído), RF06 (listagem + pesquisa) |
| `agenda.spec.ts` | 9 | RF02 (RBAC: só treinador cria eventos), RF08 (formulário com campos obrigatórios) |
