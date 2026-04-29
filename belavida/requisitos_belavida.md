# Requisitos do Sistema — Clube BelaVida

## Contexto

Sistema de gestão interno para o Clube Desportivo BelaVida (clube de voleibol).  
**Utilizadores do sistema:** Diretor (Oliver Faísca), Staff Administrativo (irmã do Oliver), Treinador.  
**Não utilizadores:** Atletas (não acedem ao sistema).  
**Stack decidida:** React + TypeScript + Tailwind CSS (frontend), Spring Boot 3.5 + Gradle (backend), PostgreSQL via Supabase (base de dados), JavaMail SMTP via Gmail (notificações), iText 5 (geração de PDF).

---

## Requisitos Funcionais

### RF01 — Gestão de Contas de Utilizadores

**Requisito de utilizador:** A Direção é capaz de criar e gerir as contas de acesso dos restantes funcionários do clube.

**Requisitos de sistema:**
1. O sistema deve disponibilizar, apenas para o perfil de "Direção", uma área de "Gestão de Utilizadores".
2. O Diretor deve conseguir criar uma nova conta de acesso, introduzindo o nome, e-mail, uma palavra-passe temporária e definindo o perfil de permissões (Staff Administrativo ou Treinador).
3. O sistema não deve permitir a criação de contas com e-mails já registados.
4. O Diretor deve conseguir desativar a conta de um funcionário, revogando imediatamente o seu acesso (soft delete — campo `ativo = false`).

---

### RF02 — Autenticação e Controlo de Acesso (RBAC)

**Requisito de utilizador:** O Utilizador é capaz de se autenticar de forma segura para aceder à sua área reservada.

**Requisitos de sistema:**
1. O sistema deve solicitar e-mail e palavra-passe no ecrã inicial.
2. O sistema deve validar as credenciais e redirecionar para o Dashboard correspondente ao perfil (`diretor`, `staff`, `treinador`).
3. O sistema deve bloquear o acesso direto a páginas internas a utilizadores não autorizados.
4. O sistema deve disponibilizar a opção de Logout.
5. Perfis e respetivas permissões:
   - **Diretor:** gestão de utilizadores, dashboards/relatórios, consulta geral.
   - **Staff Administrativo:** gestão de atletas, gestão de escalões, gestão de quotas/mensalidades, envio de notificações de cobrança. Sem acesso a criação de eventos desportivos.
   - **Treinador:** agendamento de eventos, registo de presenças, elaboração de convocatórias, notificação de convocados. Sem acesso a pagamentos/quotas.

---

### RF03 — Registo de Novos Atletas

**Requisito de utilizador:** O Staff Administrativo é capaz de registar um novo atleta no sistema.

**Requisitos de sistema:**
1. Formulário com os campos obrigatórios: Nome, Data de Nascimento, Cartão de Cidadão (CC), NIF, Email, Contacto de Emergência, Escalão.
2. Campo opcional: Dados Médicos (alergias, lesões crónicas, etc.).
3. Rejeição de campos obrigatórios vazios ou com formato inválido (NIF, Email, CC).
4. O sistema não deve permitir registar um atleta sem associar um escalão.
5. O sistema não deve permitir NIF ou CC duplicados.
6. Após validação, o atleta é gravado com estado `ativo = true`.
7. Após o registo, o sistema cria automaticamente a quota do mês atual para o novo atleta com estado `pendente`.

---

### RF04 — Consulta e Edição de Dados de Atletas

**Requisito de utilizador:** O Staff Administrativo é capaz de consultar e editar os dados de um atleta.

**Requisitos de sistema:**
1. Listagem geral de atletas ativos com pesquisa por Nome ou NIF.
2. Acesso à ficha detalhada de cada atleta para edição.
3. Campos editáveis: contacto de emergência, dados médicos, escalão e demais campos da ficha.
4. Validação das alterações antes da gravação.

---

### RF05 — Desativação de Atletas (Soft Delete)

**Requisito de utilizador:** O Staff Administrativo é capaz de desativar o registo de um atleta que abandone o clube.

**Requisitos de sistema:**
1. Opção "Desativar Atleta" com pedido de confirmação obrigatório.
2. A desativação altera o estado para `ativo = false` sem eliminação física do registo na base de dados.
3. Atletas inativos são removidos das listas operacionais (presenças, convocatórias).
4. O histórico do atleta inativo (quotas, presenças, convocatórias) é mantido e visível nos relatórios da Direção.
5. Deve existir uma vista separada de "Histórico / Inativos" acessível ao Staff.

---

### RF06 — Gestão de Quotas e Notificações de Cobrança

**Requisito de utilizador:** O Staff Administrativo é capaz de registar pagamentos e notificar incumprimentos.

**Requisitos de sistema:**
1. Consulta do histórico de mensalidades por atleta, com indicação do período (`AAAA-MM`), valor e estado (`pendente`, `paga`, `atraso`).
2. Alteração do estado de uma quota de `pendente`/`atraso` para `paga`, com registo da data de pagamento.
3. Suporte a pagamento em lote (selecionar múltiplas quotas e marcar todas como pagas simultaneamente).
4. Após marcar uma quota como paga, o sistema envia automaticamente um e-mail com recibo em PDF ao atleta via SMTP (Gmail).
5. O Staff pode acionar manualmente o envio de e-mail de cobrança padronizado para atletas com quotas pendentes/atraso.
6. O sistema regista a data/hora do último envio de notificação (`notificado_em`) por quota.
7. Um scheduler automático corre no primeiro dia de cada mês e gera quotas com estado `pendente` para todos os atletas ativos que ainda não tenham quota para esse período (evita duplicados com verificação prévia).
8. Existe um endpoint manual `POST /api/quotas/gerar` para acionar a geração imediatamente.

---

### RF07 — Gestão de Escalões

**Requisito de utilizador:** O Staff Administrativo é capaz de criar e gerir os escalões do clube.

**Requisitos de sistema:**
1. O sistema deve permitir criar um escalão com um nome (obrigatório) e uma descrição (opcional).
2. O sistema não deve permitir nomes de escalão duplicados.
3. O sistema deve permitir editar o nome e a descrição de um escalão existente.
4. O sistema deve apresentar a lista de todos os escalões ativos.
5. Escalões têm campo `ativo` para desativação lógica sem apagar histórico.

---

### RF08 — Agendamento de Eventos Desportivos

**Requisito de utilizador:** O Treinador é capaz de agendar eventos e treinos recorrentes.

**Requisitos de sistema:**
1. Formulário com os campos obrigatórios: Tipo (`treino` ou `jogo`), Data, Hora, Local, Escalão.
2. O sistema não deve permitir criar um evento sem associar um escalão.
3. O sistema não deve permitir datas no passado.
4. Para eventos do tipo `treino`: opção de configurar recorrência semanal com data limite, gerando automaticamente todas as ocorrências associadas ao mesmo escalão.
5. Cada ocorrência recorrente pode ser editada individualmente.
6. Para eventos do tipo `jogo`: campo adicional para nome da equipa adversária.

---

### RF09 — Registo de Assiduidade

**Requisito de utilizador:** O Treinador é capaz de registar a assiduidade dos atletas.

**Requisitos de sistema:**
1. O registo de presenças só é permitido para eventos que já ocorreram (data passada).
2. O sistema lista automaticamente apenas os atletas ativos pertencentes ao escalão associado ao treino selecionado.
3. O Treinador marca o estado de cada atleta: `presente` ou `faltou`.
4. Opção de "Marcar todos Presentes" e ajustar individualmente as faltas.
5. Campo de justificação de falta por atleta (opcional).
6. Após submissão, os dados são gravados no histórico individual do atleta e o evento fica bloqueado para edição.
7. O sistema recalcula automaticamente as estatísticas globais de assiduidade após submissão.

---

### RF10 — Elaboração de Convocatórias

**Requisito de utilizador:** O Treinador é capaz de elaborar uma convocatória baseada em dados.

**Requisitos de sistema:**
1. A convocatória está associada a um evento do tipo `jogo`.
2. O sistema exibe apenas os atletas ativos do escalão associado ao jogo.
3. O sistema mostra o número de faltas recentes (últimos 7 dias) de cada atleta junto ao seu nome, com alerta visual para atletas com faltas.
4. O limite máximo é de 14 atletas por convocatória; o sistema impede a gravação acima deste limite.
5. Em situações excecionais (lesões), é permitido submeter com menos de 14 atletas, com justificação.
6. Um contador em tempo real (`X / 14`) é atualizado à medida que os atletas são selecionados.
7. A convocatória é gravada na base de dados associada ao jogo.

---

### RF11 — Notificação de Convocatória por E-mail

**Requisito de utilizador:** O Treinador é capaz de notificar os atletas convocados por e-mail.

**Requisitos de sistema:**
1. Após fechar a convocatória, o Treinador pode acionar o envio de e-mail para todos os convocados.
2. O e-mail inclui: Data, Hora, Local do jogo e nome do escalão.
3. O sistema envia via SMTP (Gmail/JavaMail).
4. Em caso de falha no SMTP, o sistema informa o Treinador e permite tentar novamente.
5. O sistema regista o campo `notificado = true` para cada atleta notificado.

---

### RF12 — Relatório Financeiro (Dashboard da Direção)

**Requisito de utilizador:** O Diretor é capaz de consultar o estado financeiro do clube.

**Requisitos de sistema:**
1. Dashboard com: número total de atletas ativos, total de mensalidades pagas, total de mensalidades pendentes no mês atual.
2. Lista destacada com os nomes dos atletas em incumprimento.
3. Gráfico circular com proporção de quotas pagas vs. pendentes, filtrável por mês e ano.
4. Disponível para exportação/download em PDF (gerado com iText 5), com bloco de sumário executivo (total de atletas, receita recebida, valor por receber) e aviso automático se existirem quotas pendentes.

---

### RF13 — Relatório de Performance e Assiduidade (Dashboard da Direção)

**Requisito de utilizador:** O Diretor é capaz de consultar a performance e assiduidade dos atletas.

**Requisitos de sistema:**
1. Tabela com atletas, percentagem de presenças em treinos e número de convocações para jogos oficiais na época atual.
2. Alerta visual para atletas com menos de 50% de presença (considerados "em risco").
3. Disponível para exportação/download em PDF (gerado com iText 5), com bloco de sumário executivo (média de assiduidade da equipa, número de atletas em risco, total de convocações) e alerta com recomendação de intervenção se existirem atletas em risco.

---

### RF14 — Registo de Resultados de Jogos

**Requisito de utilizador:** O Treinador é capaz de registar o resultado de um jogo oficial.

**Requisitos de sistema:**
1. O resultado é registado associado a um evento do tipo `jogo`.
2. O marcador é registado ao nível dos sets (pontos por set) — tabelas `resultados` e `sets_jogo` (modelo normalizado, não JSON).
3. Validações de regras oficiais do voleibol (aplicadas no frontend antes do envio):
   - Sets 1 a 4: ganhos pelo primeiro a atingir 25 pontos com diferença mínima de 2 (26-24, 27-25, etc., são válidos).
   - Set 5 (tie-break): ganho pelo primeiro a atingir 15 pontos com diferença mínima de 2.
   - Um set não pode terminar empatado.
4. Cada jogo tem no máximo um resultado associado (restrição UNIQUE em `evento_id`).

---

## Requisitos Não Funcionais

### RNF01 — Usabilidade e Responsividade

A interface deve ser obrigatoriamente responsiva e otimizada para ecrãs de menor dimensão (smartphones e tablets), para que o Treinador consiga registar presenças de pé no pavilhão sem depender de computador.

---

### RNF02 — Privacidade e RGPD

O sistema deve assegurar a total privacidade e proteção dos dados pessoais dos atletas (NIF, CC, contactos e informações médicas), garantindo que informações sensíveis só são acessíveis a perfis autorizados.

---

### RNF03 — Segurança e Encriptação

Todas as palavras-passe dos utilizadores devem ser encriptadas na base de dados. Autenticação via JWT (tokens emitidos pelo Supabase Auth), validados pelo backend em cada pedido.

---

### RNF04 — Desempenho e Tempos de Resposta

O sistema deve processar listagens e submissões de formulários com um tempo de resposta máximo de 2 segundos.

---

### RNF05 — Disponibilidade

A plataforma deve estar acessível via Web 24 horas por dia, 7 dias por semana, com uma taxa de disponibilidade de 99%.

---

## Modelo de Dados (Tabelas da Base de Dados)

```sql
-- utilizadores (ligada ao Supabase Auth)
id uuid PK (references auth.users)
nome text NOT NULL
email text NOT NULL UNIQUE
perfil text NOT NULL CHECK ('diretor', 'staff', 'treinador')
ativo boolean NOT NULL DEFAULT true
criado_em timestamptz DEFAULT now()

-- escaloes
id uuid PK DEFAULT gen_random_uuid()
nome text NOT NULL UNIQUE
descricao text
ativo boolean NOT NULL DEFAULT true
criado_em timestamptz DEFAULT now()

-- atletas
id uuid PK DEFAULT gen_random_uuid()
escalao_id uuid FK NOT NULL → escaloes(id)
nome text NOT NULL
data_nascimento date NOT NULL
cc text NOT NULL UNIQUE
nif text NOT NULL UNIQUE
email text NOT NULL
contacto_emergencia text NOT NULL
dados_medicos text
ativo boolean NOT NULL DEFAULT true
criado_em timestamptz DEFAULT now()

-- quotas
id uuid PK DEFAULT gen_random_uuid()
atleta_id uuid FK NOT NULL → atletas(id)
periodo text NOT NULL  -- formato 'AAAA-MM'
valor numeric(10,2) NOT NULL DEFAULT 20.00
estado text NOT NULL CHECK ('pendente', 'paga', 'atraso') DEFAULT 'pendente'
data_pagamento date
notificado_em timestamptz
criado_em timestamptz DEFAULT now()

-- eventos
id uuid PK DEFAULT gen_random_uuid()
escalao_id uuid FK NOT NULL → escaloes(id)
tipo text NOT NULL CHECK ('treino', 'jogo')
data date NOT NULL
hora time NOT NULL
local text NOT NULL
adversario text  -- apenas para jogos
criado_em timestamptz DEFAULT now()

-- presencas
id uuid PK DEFAULT gen_random_uuid()
evento_id uuid FK NOT NULL → eventos(id)
atleta_id uuid FK NOT NULL → atletas(id)
estado text NOT NULL CHECK ('presente', 'faltou')
justificacao text
criado_em timestamptz DEFAULT now()
UNIQUE(evento_id, atleta_id)

-- convocatorias
id uuid PK DEFAULT gen_random_uuid()
evento_id uuid FK NOT NULL → eventos(id)
atleta_id uuid FK NOT NULL → atletas(id)
notificado boolean NOT NULL DEFAULT false
criado_em timestamptz DEFAULT now()
UNIQUE(evento_id, atleta_id)

-- resultados
id uuid PK DEFAULT gen_random_uuid()
evento_id uuid FK NOT NULL UNIQUE → eventos(id)
sets_belavida int NOT NULL
sets_adversario int NOT NULL
criado_em timestamptz DEFAULT now()

-- sets_jogo
id uuid PK DEFAULT gen_random_uuid()
resultado_id uuid FK NOT NULL → resultados(id) ON DELETE CASCADE
numero_set int NOT NULL
pontos_belavida int NOT NULL
pontos_adversario int NOT NULL
```

---

## Endpoints da API REST

Todos os pedidos requerem autenticação via Bearer Token (JWT do Supabase) no header `Authorization`.

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| POST | `/api/atletas` | Regista novo atleta + cria quota do mês atual |
| GET | `/api/atletas` | Lista atletas ativos |
| GET | `/api/atletas/{id}` | Ficha completa de um atleta |
| PUT | `/api/atletas/{id}` | Edita dados de um atleta |
| PATCH | `/api/atletas/{id}/desativar` | Soft delete de atleta |
| GET | `/api/escaloes` | Lista escalões ativos |
| POST | `/api/escaloes` | Cria novo escalão |
| PUT | `/api/escaloes/{id}` | Edita escalão |
| GET | `/api/quotas/pendentes` | Lista todas as quotas pendentes/atraso |
| GET | `/api/quotas/atleta/{id}` | Histórico de quotas de um atleta |
| POST | `/api/quotas/pagar` | Marca quota como paga + envia recibo PDF por e-mail |
| POST | `/api/quotas/notificar` | Envia e-mail de cobrança a atletas selecionados |
| POST | `/api/quotas/gerar` | Gera manualmente quotas do mês atual |
| GET | `/api/eventos` | Lista eventos (filtrável por escalão/tipo) |
| POST | `/api/eventos` | Cria evento (com opção de recorrência) |
| GET | `/api/eventos/{id}/atletas` | Lista atletas elegíveis para o evento |
| POST | `/api/eventos/{id}/presencas` | Regista presenças/faltas em lote |
| GET | `/api/eventos/{id}/convocatoria` | Obtém convocatória de um jogo |
| POST | `/api/eventos/{id}/convocatoria` | Grava convocatória (máx. 14 atletas) |
| POST | `/api/eventos/{id}/notificar-convocados` | Envia e-mail de convocatória |
| POST | `/api/eventos/{id}/resultado` | Regista resultado do jogo |
| GET | `/api/utilizadores` | Lista utilizadores (apenas Diretor) |
| POST | `/api/utilizadores` | Cria conta de utilizador (apenas Diretor) |
| PATCH | `/api/utilizadores/{id}/desativar` | Desativa conta (apenas Diretor) |
| GET | `/api/relatorios/financeiro` | Relatório financeiro mensal (download PDF) |
| GET | `/api/relatorios/performance` | Relatório de assiduidade (download PDF) |

---

## Controlo de Acessos por Perfil

| Funcionalidade | Diretor | Staff | Treinador |
|---|:---:|:---:|:---:|
| Gestão de utilizadores | ✅ | ❌ | ❌ |
| Dashboard / Relatórios | ✅ | ❌ | ❌ |
| Gestão de escalões | ❌ | ✅ | ❌ |
| Gestão de atletas (CRUD + soft delete) | ❌ | ✅ | ❌ |
| Gestão de quotas / mensalidades | ❌ | ✅ | ❌ |
| Notificações de cobrança | ❌ | ✅ | ❌ |
| Agendamento de eventos | ❌ | ❌ | ✅ |
| Registo de presenças | ❌ | ❌ | ✅ |
| Elaboração de convocatórias | ❌ | ❌ | ✅ |
| Notificação de convocados | ❌ | ❌ | ✅ |
| Registo de resultados | ❌ | ❌ | ✅ |

---

## Notas de Implementação

- **Soft Delete:** atletas e utilizadores nunca são eliminados fisicamente. O campo `ativo = false` oculta-os das operações sem apagar histórico.
- **Scheduler de quotas:** cron no primeiro dia de cada mês; verifica duplicados com `existsByAtletaAndPeriodo` antes de criar.
- **E-mails:** JavaMail + SMTP Gmail com App Password. `MimeMessage` com `MimeMessageHelper` para e-mails com PDF em anexo; `SimpleMailMessage` para texto simples.
- **PDF:** iText 5 via dependência Gradle. Três documentos: recibo de pagamento, relatório financeiro, relatório de performance.
- **Herança de Evento:** implementada como Single Table Inheritance (uma tabela `eventos` com campo discriminador `tipo`).
- **Resultados de jogos:** modelo normalizado com tabelas `resultados` + `sets_jogo` (não JSON).
- **JWT:** token emitido pelo Supabase Auth, validado no backend com chave pública EC embutida no `SecurityConfig`. `BearerTokenResolver` personalizado (sem regex).
- **Tipos UUID:** coluna `id` de `utilizadores` é `uuid`; entidades JPA devem declarar o campo como `UUID` (não `String`).
- **Serialização JPA:** relacionamentos `@OneToMany` com carregamento lazy — forçar carregamento explícito antes de serializar respostas que incluam listas associadas (ex: sets de um resultado).
- **Validações de voleibol:** aplicadas no frontend antes do envio ao backend (25 pts mínimo, diferença de 2, 5.º set até 15 pts).
- **Frontend:** React + TypeScript + Tailwind CSS v3 (v3, não v4 — compatibilidade com Figma AI). Toda a comunicação HTTP centralizada em `api.ts` que injeta o JWT em cada pedido e trata respostas JSON e texto simples.
