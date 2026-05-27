#import "cover.typ": cover
#import "template.typ": *

#show: project

#cover(title: "Clube BelaVida", authors: (
  (name: "Carolina Martins", number: "a107285"), 
  (name: "Cátia Eira", number: "a107382"), 
  (name: "Diogo Ribeiro", number: "a106906"),
  (name: "Filipa Gonçalves", number: "a107329"),
  (name: "Filipa Santos", number: "a106837")), 
  "Junho, 2026")

#set page(numbering: "i", number-align: center)
#counter(page).update(1)

#heading(numbering: none, outlined: false)[Resumo]
O Clube Desportivo BelaVida, uma associação de voleibol em crescimento, enfrentava dificuldades crescentes na gestão manual dos seus processos internos: registos em papel, controlo disperso de pagamentos e comunicação informal entre os membros da equipa de gestão. Este trabalho descreve o desenvolvimento de um sistema de informação interno para suportar e automatizar esses processos.

O sistema foi concebido e implementado ao longo de quatro etapas sequenciais, com recurso sistemático a LLM como agentes de apoio cognitivo em todas as fases do ciclo de vida do software. Na fase de requisitos, os LLM foram utilizados para eliciar e refinar requisitos a partir de entrevistas simuladas com os stakeholders, produzindo user stories, casos de uso e diagramas UML. Na fase de arquitetura, apoiaram a tomada de decisões estruturais, documentadas em quatro registos de decisão arquitetural (ADR). Na implementação, aceleraram a geração e revisão de código. Na fase de testes, contribuíram para a definição da estratégia de verificação e geração de casos de teste.

A solução final é uma aplicação web com frontend em React e backend em Spring Boot, ligada a uma base de dados PostgreSQL alojada na plataforma Supabase. O sistema cobre três domínios funcionais: gestão de atletas, controlo financeiro de mensalidades e organização do calendário desportivo, com autenticação baseada em JWT e controlo de acesso por perfis (Direção, Staff Administrativo e Treinador).

O sistema encontra-se operacional, com os requisitos funcionais nucleares implementados e validados por testes unitários, de integração e de aceitação, atingindo 100% de cobertura de instruções nos serviços centrais e 74% de cobertura de métodos ao nível global.

\

*Área de Aplicação*: Engenharia de Requisitos e Desenvolvimento de Software Assistido por LLM; Sistemas de Informação para Gestão Desportiva.

*Palavras-Chave*: Large Language Models, Engenharia de Requisitos, Sistemas de Informação, Gestão Desportiva, React, Spring Boot, PostgreSQL, JWT, Testes de Software, ISO/IEC 25010.

#show outline: it => {
    show heading: set text(size: 18pt)
    it
}

#{
  show outline.entry.where(level: 1): it => {
    v(5pt)
    strong(it)
  }

  outline(
    title: [Índice], 
    indent: auto, 
  )
}

#v(-0.4em)
#outline(
  title: none,
  target: figure.where(kind: "attachment"),
  indent: n => 1em,
)

#outline(
  title: [Lista de Figuras],
  target: figure.where(kind: image),
)

#outline(
  title: [Lista de Tabelas],
  target: figure.where(kind: table),
)

// Make the page counter reset to 1
#set page(numbering: "1", number-align: center)
#counter(page).update(1)

#set text(lang: "pt", region: "PT")
#set list(indent: 1em, body-indent: 0.5em)

= Conceção e Engenharia de Requisitos Assistida por LLM


// Definição da função para a caixa de prompt
#let prompt-box(body) = {
  block(
    fill: rgb("#F8F9FA"),         // Fundo cinza muito claro
    stroke: 1pt + rgb("#A8C7FA"), // Borda azul suave
    radius: 4pt,                  // Cantos arredondados
    inset: 10pt,                  // Margem interna
    width: 100%,                  // Ocupa a largura toda da página
  )[
    // Cabeçalho da caixa
    #box(baseline: 20%)[
      
      #text(size: 12pt)[] 
    ]
    #text(weight: "bold", fill: rgb("#0A56D1"))[Prompt:]
    
    // Espaçamento e o texto do prompt
    #text(size: 10pt, style: "italic")[#body]
  ]
}

== Definição do domínio do sistema  

=== Contextualização


Fundado por Oliver Faísca, o BelaVida é um clube de voleibol que nasceu com o propósito de dinamizar a prática desportiva numa pequena província. Ao longo do tempo, o projeto tem crescido de forma sustentada, focando-se exclusivamente nesta modalidade para proporcionar um acompanhamento de proximidade aos seus atletas. Apesar da sua dimensão local e estrutura contida, a planificação de treinos, a participação em torneios e a organização dos jogadores exigem um nível de coordenação que começa a ultrapassar a capacidade dos métodos tradicionais.

Atualmente, a gestão operacional do clube assenta num núcleo muito restrito: Oliver assume a coordenação geral; a sua irmã é a responsável administrativa, encarregue não só de todo o processo de registo e arquivo de dados dos atletas, mas também da gestão da cobrança das quotas mensais que garantem a sustentabilidade financeira da associação; por fim, a vertente técnica foi entregue a um velho amigo de Oliver, um antigo jogador da seleção nacional de voleibol, que atua como treinador principal.

Apesar da dedicação desta equipa, o aumento natural do número de praticantes começou a expor as fragilidades desta gestão manual, centralizada em apenas três pessoas. O processo de inscrição e atualização de dados tornou-se moroso e propenso a erros. Adicionalmente, o controlo manual dos pagamentos das mensalidades transformou-se num verdadeiro obstáculo, com registos dispersos que dificultam a identificação de quotas em atraso e comprometem a saúde financeira do clube. Em paralelo, a gestão desportiva enfrenta dificuldades constantes devido à dependência de comunicações informais, o que prejudica a marcação de treinos, o controlo de presenças e a organização clara das convocatórias para os jogos. Acresce ainda que o clube conta com atletas de diferentes escalões — como Iniciados, Juvenis e Seniores —, o que multiplica a complexidade da calendarização e da gestão de equipas, uma vez que treinos e jogos são organizados por categoria e exigem convocatórias independentes. Estes constrangimentos operacionais e administrativos justificam a necessidade de transição para um sistema de informação focado e simples, que automatize as tarefas rotineiras desta pequena estrutura sem desvirtuar a sua essência.

#prompt-box[
  Cria uma contextualização com, no máximo, 20 linhas onde fales do clube BelaVida 
  fundado por Oliver Faísca. É um clube de voleibol de uma pequena província com 
  atletas divididos por escalões (ex: Iniciados, Juvenis, Seniores). Cria problemas 
  plausíveis para tornar real a necessidade de um sistema com as funcionalidades 
  pedidas no enunciado, incluindo a dificuldade de gerir eventos e convocatórias 
  separadas por escalão, mas não os explores porque não é o que se faz nesta etapa. 
  Tem em conta que o clube apenas tem o Oliver Faísca como fundador, a sua irmã que 
  o ajuda e faz o registo de atletas e um velho amigo que jogou voleibol na equipa 
  nacional a atuar como treinador.
  Utiliza uma linguagem profissional, mas simples que seja fácil de entender e que 
  não seja demasiado erudita. 
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
  #text(style: "normal")[Nas primeiras iterações, pedidos mais genéricos geravam 
  textos muito extensos, dramáticos e que antecipavam a solução do sistema em vez 
  de focar apenas no contexto. Para corrigir isso, aplicámos as seguintes melhorias:
  - *Restrição de tamanho:* Adicionámos "no máximo 20 linhas" para manter a 
    resposta concisa.
  - *Limitação de escopo:* Inserimos a regra "não os explores porque não é o que 
    se faz nesta etapa" para impedir a IA de detalhar funcionalidades antes da 
    fase de requisitos.
  - *Inclusão dos escalões:* Numa iteração posterior, acrescentámos a menção aos 
    escalões após nos apercebermos que a resposta inicial tratava todos os atletas 
    como um grupo homogéneo, o que não reflete a realidade operacional do clube.
  - *Ajuste de tom:* A indicação para não ser "demasiado erudita" forçou o modelo 
    a usar vocabulário mais realista e adequado ao problema.]
]

=== Apresentação do Caso de Estudo 

O crescimento do Clube Desportivo BelaVida evidenciou as limitações de uma gestão assente em registos físicos e comunicações informais. A constante duplicação de tarefas administrativas, o extravio ocasional de fichas de inscrição, a desorganização no controlo das quotas mensais e a dificuldade do treinador em manter um histórico fiável de presenças e convocatórias ditaram a urgência de uma transição digital.


Para colmatar estas falhas, a solução proposta passa pela implementação de um sistema de informação simples, focado em suportar e agilizar os processos internos do clube. Este sistema irá atuar em três frentes fundamentais: o processo administrativo de gestão dos jogadores (que substituirá o arquivo de papel), o controlo financeiro básico das mensalidades e o processo desportivo de organização de eventos. Sendo uma ferramenta de uso estritamente interno, concebida para otimizar o trabalho do núcleo de gestão (Oliver, a irmã e o treinador), os atletas não terão qualquer tipo de acesso ou interação com a plataforma.

Em suma, o sistema deve ser capaz de centralizar as seguintes operações principais:

    - Gestão dos Jogadores: Registar e atualizar os dados pessoais e desportivos 
      de todos os jogadores, organizados por escalão.

    - Escalões: Estrutura de categorias competitivas (Infantis, Iniciados, Juvenis,
      Juniores, Seniores) que organiza atletas e eventos por nível competitivo.

    - Controlo de Quotas: Monitorizar e registar os pagamentos das mensalidades, 
      permitindo à administração identificar facilmente situações de incumprimento.

    - Calendarização Desportiva: Permitir a marcação ágil de treinos e jogos oficiais, 
      associados ao escalão correspondente.

    - Gestão Técnica: Garantir que o treinador consegue elaborar convocatórias e 
      registar as assiduidades de forma centralizada e permanente, filtradas por escalão.

#prompt-box[
  Cria um pequeno texto que, com base na contextualização, descreva em traços gerais 
  o porquê da necessidade do sistema. Apresenta de forma breve os sistemas e processos 
  que suportará. Inicializa o texto com uma pequena introdução dos problemas que causaram 
  a necessidade deste sistema. Finaliza ao deixar bem claro o que é que o sistema deve 
  ser capaz de fazer: tratar dos dados dos atletas organizados por escalão, gerir os 
  próprios escalões, controlar as quotas ou mensalidades, organizar o calendário por 
  escalão e marcação de presenças e notificações.
  Os atletas não serão utilizadores do sistema. 
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
  #text(style: "normal")[Nos primeiros testes, o modelo de linguagem teve dificuldade 
  em manter o foco e assumiu problemas não realistas e soluções incorretas para o sistema. 
  As seguintes restrições foram adicionadas para refinar a resposta final:
  - *Restrição de Atores:* A indicação "Os atletas não serão utilizadores do sistema" 
    foi introduzida porque a IA tendia a inventar portais de acesso e aplicações móveis 
    para os jogadores, o que fugia totalmente ao escopo de um sistema de uso interno.
  - *Mapeamento de Funcionalidades:* Tivemos de listar explicitamente os módulos 
    (escalões, dados, quotas, calendário, presenças, notificações) para evitar que a 
    IA alucinasse funcionalidades fora do contexto, como lojas online ou análises 
    táticas complexas.
  - *Inclusão dos escalões:* A referência aos escalões como estrutura de categorização
    foi adicionada ao prompt numa fase posterior, após identificarmos que a ausência desta
    categorização tornava o sistema incoerente com a realidade de um clube com múltiplas
    categorias competitivas.
  - *Estruturação Lógica:* As instruções "Inicializa o texto com" e "Finaliza ao deixar 
    bem claro" foram necessárias para forçar a IA a criar um fluxo de leitura lógico 
    (Problema -> Processo -> Solução), típico de um documento de visão de projeto.]
]

=== Motivação e Objetivos

A principal motivação para a criação deste sistema é a necessidade de melhorar o funcionamento diário do Clube Desportivo BelaVida. Com o aumento do número de jogadores de voleibol, tornou-se muito difícil para o Oliver, a sua irmã e o treinador continuarem a gerir tudo de forma manual. O excesso de papéis, de mensagens soltas e a dificuldade em acompanhar o estado dos pagamentos começaram a sobrecarregar esta pequena equipa, limitando o tempo e a energia que poderiam dedicar ao desenvolvimento do clube e dos atletas.

Assim, o desenvolvimento desta plataforma é impulsionado pelas seguintes motivações:

    - Redução do volume de trabalho: Libertar o núcleo de gestão de tarefas administrativas demoradas e repetitivas, substituindo os arquivos em papel por um formato digital.

    - Controlo financeiro rigoroso: Simplificar a gestão das quotas mensais, substituindo os registos dispersos por um sistema fiável que identifique rapidamente pagamentos em atraso, assegurando assim a sustentabilidade da associação.

    - Segurança e organização dos dados: Acabar com o risco de perder as fichas de inscrição. O objetivo é garantir que os contactos e as informações dos atletas estão sempre bem guardados e fáceis de consultar.

    - Melhoria da experiência dos atletas: Mesmo não usando o sistema diretamente, os jogadores beneficiam de um clube mais organizado. Evitam-se assim falhas de comunicação, garantindo que nenhum atleta fica sem saber a hora do treino, falha um pagamento por esquecimento ou perde uma convocatória por desorganização.

    - Apoio ao trabalho do treinador: Dar ao treinador uma forma rápida de registar quem faltou aos treinos, ajudando-o a ter um histórico fiável para decidir quem convocar para os jogos, sem depender apenas da memória.

Para dar resposta a estas motivações e resolver os problemas atuais do clube, o projeto tem como objetivos específicos o desenvolvimento de um sistema interno capaz de:

    - Registar e gerir a informação pessoal e desportiva de todos os atletas do clube.

    - Registar e monitorizar o estado de pagamento das quotas mensais dos atletas.

    - Criar e gerir um calendário centralizado de treinos e jogos oficiais.

    - Registar as presenças e as faltas dos jogadores nas sessões de treino.

    - Elaborar e registar as convocatórias para os jogos, cruzando a informação com a assiduidade dos atletas.

#prompt-box[
  Cria um pequeno texto onde abordes a motivação para este sistema. O que motivou o sistema foi melhorar a eficácia operacional, de forma a que o Oliver, a irmã e o treinador não ficassem tão sobrecarregados e pudessem fazer um trabalho melhor sem tantas falhas. Outra motivação foi a experiência do atleta para não haver casos onde os dados de alguém se perdem ou este não recebe o calendário de treinos. Sente-te livre para acrescentar mais motivações desde que sejam realistas e façam sentido tendo em conta a contextualização e a apresentação do caso de estudo.

  Utiliza alguns bullet points para clarificar a motivação de forma a que o texto corrido não se torne pesado. 
  Utiliza uma linguagem menos complexa e no fim torna bem claro os objetivos específicos do sistema. 
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
  #text(style: "normal")[Durante os testes iniciais para a secção de Motivação, o modelo de linguagem gerou respostas excessivamente teóricas e com jargão corporativo irrealista para um clube local. Para contornar estes problemas, o _prompt_ foi refinado com as seguintes abordagens:
  - *Contextualização de _Stakeholders_:* Mencionar explicitamente o Oliver, a irmã e o treinador forçou a IA a focar-se nas dores reais destas três pessoas, em vez de divagar genericamente sobre "otimização de recursos humanos".
  - *Controlo Criativo:* A instrução "Sente-te livre para acrescentar mais motivações desde que sejam realistas..." permitiu extrair ideias válidas da IA já que a este ponto já tinha alguma ideia do contexto do sistema.
  - *Formatação Visual:* A obrigatoriedade de usar _bullet points_ foi adicionada porque o modelo tendia a criar blocos de texto muito densos, dificultando a leitura num relatório técnico.
  - *Ajuste de Linguagem e Foco:* O pedido para "utilizar uma linguagem menos complexa" e para tornar os objetivos claros no fim garantiu uma transição lógica entre a narrativa do problema e a especificação dos requisitos.]
]
=== Viabilidade 

O desenvolvimento deste sistema de informação para o Clube Desportivo BelaVida apresenta-se como um projeto totalmente viável nas suas dimensões técnica, operacional e financeira. A sua construção não exige infraestruturas complexas, adequando-se perfeitamente à realidade e aos recursos limitados de uma associação desportiva local. A viabilidade e o retorno desta implementação sustentam-se nos benefícios imediatos que a plataforma trará ao funcionamento diário, destacando-se:

    - Viabilidade Financeira (Redução de erros e controlo de receitas): A transição para a gestão digital das mensalidades eliminará as falhas de registo manual que, frequentemente, resultam em perdas financeiras devido a quotas em atraso não identificadas. A otimização desta cobrança garante a recuperação de receitas, assegurando a estabilidade financeira do clube e justificando, por si só, o investimento de tempo no desenvolvimento do sistema.

    - Viabilidade Operacional e Alocação de Recursos: Ao centralizar a informação e automatizar tarefas burocráticas, o sistema permitirá extrair relatórios em tempo real sobre o estado dos jogadores (assiduidade e pagamentos). Com isto, o Oliver e a sua irmã deixam de perder horas a cruzar papéis e passam a investir esse tempo no planeamento estratégico e no acompanhamento dos atletas.

    - Aumento da segurança da informação: A eliminação de cadernos de apontamentos em prol de uma base de dados centralizada garante que os dados pessoais dos jogadores e o histórico financeiro da associação estão protegidos, acessíveis de forma restrita ao núcleo de gestão e imunes a extravios.

    - Melhoria da performance desportiva: Ao ter acesso a um histórico fiável de presenças e a ferramentas ágeis de convocatória, o treinador consegue tomar decisões técnicas muito mais fundamentadas, traduzindo-se numa equipa melhor preparada e mais competitiva dentro de campo.

A simplicidade técnica da solução, aliada ao seu forte impacto na recuperação de receitas e na resolução dos problemas de organização interna, valida plenamente a pertinência deste projeto. O sistema é, assim, considerado viável, reunindo todas as condições para avançar para a fase de especificação de requisitos.


#prompt-box[
  Escreve um texto com, no máximo, 25 linhas que mostre que o desenvolvimento deste 
  sistema é viável. É suposto dizeres que o sistema é viável porque vai permitir 
  x coisas. Utiliza bullet points para tornar claro. Fala de poder melhorar a 
  alocação dos recursos, aumentar a segurança do sistema, melhorar a performance 
  do clube.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O pedido de uma análise de viabilidade a um modelo de 
  linguagem resulta, por norma, em textos demasiado densos, focados em métricas 
  financeiras complexas (ROI) e infraestruturas tecnológicas irrealistas para o 
  contexto de uma associação desportiva local. Para adequar a resposta à realidade 
  do BelaVida, o _prompt_ foi estruturado com as seguintes condicionantes:
  - *Controlo de Extensão:* O limite de "no máximo 25 linhas" impediu a IA de 
    gerar um estudo de viabilidade exaustivo e desnecessário para a dimensão do 
    projeto, mantendo o texto focado e acessível.
  - *Direcionamento de Tópicos:* Ao listar explicitamente os pontos a abordar 
    (alocação de recursos, segurança e performance), evitou-se que o modelo 
    introduzisse requisitos irrealistas, mantendo o foco nos benefícios práticos 
    e imediatos para o núcleo de gestão.
  - *Estruturação de Informação:* A exigência de _bullet points_ garantiu que os 
    argumentos de viabilidade fossem apresentados de forma clara, direta e de 
    fácil leitura para os avaliadores do projeto.]
]

== Diagrama de Gantt

O presente cronograma, representado sob a forma de diagrama de Gantt, foi elaborado com o objetivo de planear e acompanhar a execução das diferentes etapas do projeto ao longo do tempo. A organização do cronograma segue as várias fases do ciclo de desenvolvimento de software definidas no projeto, desde a engenharia de requisitos até à verificação, validação e preparação para entrega. 

Cada etapa encontra-se subdividida em tarefas específicas, às quais foram atribuídas datas de início e fim, permitindo uma gestão temporal mais rigorosa.

#figure(
  image("images/gantt1-semdatas.png", width: 100%),
  caption: [Diagrama de Gantt — Fase 1 e Fase 2]
)

#figure(
  image("images/gantt2-semdatas.png", width: 100%),
  caption: [Diagrama de Gantt — Fase 3 e Fase 4]
)


#prompt-box[
   Para um cronograma Gantt, define e nomeia as principais etapas, as subtarefas de cada etapa e o dia de inicio e dia previsto de fim para cada uma.
]


== Análise e levantamento de requisitos

=== Identificação de _Stakeholders_

A fase de Análise e Levantamento de Requisitos inicia-se com a identificação clara das partes interessadas no projeto, vulgarmente designadas por stakeholders. Tendo em conta a estrutura contida do Clube Desportivo BelaVida, o ecossistema do projeto é suportado por um núcleo reduzido e bem definido de intervenientes com impacto direto nos requisitos do sistema:

    - Direção: Representada pelo fundador, Oliver Faísca. Este perfil tem interesse na visão global do sistema, focando-se na garantia de que a plataforma serve os propósitos de organização geral do clube e melhora a eficiência dos processos.

    - Staff Administrativo: Função desempenhada pela irmã do fundador. Atua como a principal responsável pela introdução e manutenção da integridade dos dados na plataforma, desde a criação das fichas de inscrição até à atualização de contactos. Assume também a responsabilidade crucial de registar e monitorizar o estado de pagamento das quotas mensais dos atletas.

    - Treinador: Assume um papel crítico na gestão do dia a dia da equipa. Necessita do sistema como ferramenta de trabalho para a calendarização de treinos, monitorização de assiduidades e elaboração de convocatórias baseadas em dados concretos.

Estes três perfis constituem os intervenientes ativos do projeto, assumindo o papel de atores (utilizadores) que irão interagir diretamente com a interface da aplicação.

Relativamente aos Atletas, importa clarificar o seu posicionamento na arquitetura deste projeto. Os seus dados pessoais e o seu estado financeiro são processados pela plataforma, e as decisões de convocatória geradas afetam a sua atividade. Contudo, os atletas não assumirão o papel de atores do sistema, estando totalmente excluídos do acesso ou interação com a plataforma de software.


#prompt-box[
  Vamos então passar à etapa de análise e levantamento de requisitos.

  Nesta etapa começamos pela identificação dos stakeholers. No meu ponto de vista, os stakeholders, que neste sistema são o Oliver Faisca, a sua irmã e o treinador que seriam representados por direção, staff administrativo e treinadores. Não considero que os atletas sejam stakeholders uma vez que este não integem com o sistema.

  Verifica a minha ideia e caso esteja correto escreve um texto que os identifique como stakeholders que faça sentido para o relatorio. Acrescenta um paragrafo sobre os atletas nao serem stakeholders devidamente justificado.

  Se achares que existe algum stakeholder em falta explica me isso 
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
  #text(style: "normal")[Quando se pede a uma AI para identificar _stakeholders_ de um sistema desportivo, a tendência natural é gerar listas exaustivas (incluindo encarregados de educação, patrocinadores, federação, etc.), o que desvirtuaria por completo a escala deste projeto interno. Para garantir o rigor arquitetural, o _prompt_ forçou as seguintes restrições:
  - *Definição Diretiva de Papéis:* Ao impor à partida o mapeamento exato das pessoas físicas para os seus papéis no sistema (Oliver -> Direção, Irmã -> Staff, Amigo -> Treinador), bloqueou-se a expansão irrealista do âmbito do projeto por parte da IA.
  - *Exclusão Explícita e Justificada:* A indicação clara de que os atletas não interagem com o sistema foi crítica. Sem esta regra, o modelo iria assumi-los como utilizadores primários (atores), o que falsificaria todo o levantamento de requisitos e casos de uso subsequentes.
  - *Validação Crítica:* A instrução final ("Verifica a minha ideia e (...) explica-me isso") utilizou o LLM não apenas como gerador de texto, mas como validador técnico, assegurando que a justificação teórica para a exclusão dos atletas cumpria as boas práticas de Engenharia de Requisitos.]
]


=== Metodologia de Elicitação 

De acordo com as boas práticas de Engenharia de Software, o processo de Engenharia de Requisitos é uma atividade iterativa de descoberta, documentação e verificação. Tendo em consideração os horários ocupados e a disponibilidade restrita dos principais envolvidos na gestão do Clube Desportivo BelaVida, a aplicação exclusiva de métodos tradicionais de Elicitação e Análise (como entrevistas presenciais extensas) revelou-se incompatível com os prazos do projeto.

De forma a agilizar o processo e contornar estas limitações temporais, adotou-se uma metodologia baseada na Simulação de Contexto assistida por Inteligência Artificial (através de Modelos de Linguagem de Grande Escala - LLM). Em vez de um levantamento passivo, realizaram-se Entrevistas de Roleplay e exploraram-se Cenários de Uso, onde os modelos foram instruídos para personificar os perfis previamente definidos. Esta interação dinâmica permitiu extrair uma primeira versão sólida e detalhada das necessidades do sistema de forma rápida.

Contudo, seguindo os princípios de Sommerville, a elicitação não está completa sem a fase de Validação de Requisitos. A inteligência artificial serviu estritamente como uma ferramenta de aceleração e apoio à análise. Para garantir o total alinhamento com a realidade do clube e verificar a validade, consistência e completude dos dados, todo o levantamento gerado pela simulação foi escrutinado de forma concisa junto dos stakeholders reais. Esta etapa de validação direta com o Oliver, a sua irmã e o treinador serviu para confirmar definitivamente que os requisitos propostos eram realistas e resolviam, de facto, os seus constrangimentos operacionais e financeiros diários.


#prompt-box[
  Cria uma pequena introdução para a fase de metodologia de elicitação em que abordes que vamos seguir o metodo de Sommerville, mas também utilizar LLMs para facilitar e agilizar o processo. Justifica a utilização de LLMs, mas clarifica que no final será tudo retificado com os stakeholders, no caso o oliver, a irmã e o amigo treinador.
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
#text(style: "normal")[Ao solicitar a redação de metodologias baseadas em autores 
  de referência (como Ian Sommerville), os modelos de linguagem tendem a gerar 
  respostas puramente académicas, descrevendo exaustivamente métodos clássicos sem 
  os adaptar ao contexto real do projeto. Para contornar este comportamento, o 
  _prompt_ incluiu as seguintes diretrizes:
  - *Delimitação do Papel da IA:* A instrução explícita para justificar a utilização 
    de LLMs forçou o modelo a enquadrá-los apenas como ferramenta de aceleração, 
    impedindo que fossem apresentados como substitutos das boas práticas de 
    Engenharia de Software.
  - *Ancoragem ao Contexto Real:* Ao descrever os stakeholders pelos seus papéis 
    funcionais (gestor, responsável administrativa e treinador), o modelo foi 
    orientado a manter o texto ligado à realidade operacional do clube, evitando 
    generalizações corporativas desajustadas.
  - *Controlo de Extensão e Foco:* O pedido de uma "pequena introdução" limitou 
    a tendência do modelo para gerar descrições exaustivas de todos os métodos 
    de elicitação existentes, mantendo o texto conciso e direcionado.]
]


==== Entrevistas

Para demonstrar o processo iterativo de elicitação de requisitos, apresentam-se de seguida os excertos exatos das interações realizadas com o Modelo de Linguagem de Grande Escala (LLM). O modelo foi instruído a assumir os papéis do Staff Administrativo, do Treinador e da Direção para extrair as necessidades reais do sistema.

#pagebreak()

==== Simulação 1: Staff Administrativo (Irmã do Oliver)

#prompt-box[Atua como a irmã do Oliver Faísca, a responsável administrativa do clube de voleibol BelaVida. O nosso grupo está a levantar requisitos para criar um sistema de gestão interno só para vocês. Para começar: Como é que geres atualmente as inscrições dos novos atletas e o pagamento das quotas mensais? Quais são as tuas maiores dores de cabeça diárias?]

*Resposta do LLM (Simulação - Irmã):*
#quote(block: true)[Olá! Olha, a verdade é que isto está cada vez mais caótico. Neste momento, quando um atleta novo chega, preenche uma ficha de papel que eu guardo num dossiê. O problema é que, com o entra e sai no pavilhão, as fichas às vezes perdem-se, ou a letra é ilegível e depois não consigo ligar aos pais porque o número está errado.

Em relação às quotas, é o meu maior pesadelo. Os atletas pagam por transferência bancária ou em dinheiro. Eu tenho de ir ver o extrato do banco, cruzar com uma folha de Excel que criei, e ir marcando quem pagou. Como o meu irmão e o treinador também recebem pagamentos em dinheiro nos treinos e às vezes esquecem-se de me avisar, chego ao fim do mês e não sei quem tem as quotas em atraso. Perco horas só a confirmar pagamentos.]

#prompt-box[Compreendemos perfeitamente. Sendo assim, se este novo sistema fosse construído para resolver exatamente esses problemas, que ações específicas é que precisavas de conseguir fazer lá dentro?]

*Resposta do LLM (Simulação - Irmã):*
#quote(block: true)[Precisava de algo muito simples e direto:
+ Inserir os dados de um atleta diretamente no sistema (nome, data de nascimento, contactos de emergência) para acabar com o papel.
+ Conseguir editar esses dados caso alguém mude de número de telemóvel.
+ Ter uma lista onde visse todos os atletas ativos no clube.
+ E o mais importante: ter uma área de mensalidades, onde eu pudesse selecionar um atleta, o mês em causa, e registar se a quota está 'Paga' ou 'Pendente'. Assim, se o Oliver me perguntasse quem está em dívida, eu carregava num botão e via a lista logo ali.]

==== Simulação 2: Treinador Principal

#prompt-box[Agora esquece o papel anterior e assume a persona do Treinador Principal do BelaVida (um antigo jogador da seleção e velho amigo do Oliver). Como é que organizas os treinos semanais, registas quem apareceu e como decides quem é convocado para os jogos oficiais ao fim de semana? Onde estão as falhas deste processo?]

*Resposta do LLM (Simulação - Treinador):*
#quote(block: true)[Boas! A parte do treino no campo é fácil, o problema é a logística. Para marcar os treinos e avisar dos jogos, uso um grupo de WhatsApp com os jogadores todos. É uma confusão. Mando a hora do treino e a mensagem perde-se no meio de respostas. 

Quanto às presenças, confio na minha memória ou aponto num caderninho quem faltou. A grande falha acontece na quinta ou sexta-feira, quando tenho de fazer a convocatória para o jogo oficial de sábado. Como só posso levar 14 jogadores, a regra é convocar quem treinou mais durante a semana. Mas como os meus apontamentos são uma desgraça, acabo a ser injusto porque me esqueço de quem faltou na terça-feira. Perco o controlo facilmente.]

#prompt-box[Isso afeta muito a performance da equipa. Se tivesses acesso ao novo sistema no teu telemóvel ou tablet, o que precisarias de fazer passo a passo para acabar com essa desorganização?]

*Resposta do LLM (Simulação - Treinador):*
#quote(block: true)[Para mim, bastava-me isto:
+ Conseguir criar um evento (Treino ou Jogo) no sistema, com a data, hora e local.
+ No fim de cada treino, abrir a aplicação, ver a lista de atletas e simplesmente colocar um 'certo' ou 'cruz' à frente de cada nome para registar a presença.
+ Quando for criar a convocatória para um jogo oficial, o sistema devia deixar-me escolher os 14 jogadores, mas mostrando-me, ao lado do nome deles, quantas faltas tiveram nessa semana. Assim decidia logo com base em dados reais e fechava a lista da equipa num instante.]

==== Simulação 3: Direção (Oliver Faísca)

#prompt-box[Para terminar, assume agora o papel do Oliver Faísca, o fundador e Diretor do Clube BelaVida. Tu não estás no pavilhão a dar os treinos nem a registar os pagamentos um a um, mas precisas de garantir que o clube não vai à falência e que a equipa está competitiva. Qual é a tua maior frustração atual em relação à visão geral do clube?]

*Resposta do LLM (Simulação - Oliver):*
#quote(block: true)[Exatamente, o meu papel é ter a visão de helicóptero. A minha maior frustração neste momento é sentir que conduzo o clube 'às cegas'. A minha irmã e o treinador fazem um trabalho fantástico, mas se eu lhes perguntar hoje 'Como estamos de finanças este mês?' ou 'Os atletas estão motivados e a vir aos treinos?', eles têm de ir folhear papéis durante horas para me dar uma resposta. Eu preciso de tomar decisões rápidas para garantir que o clube é sustentável e que a equipa está a trabalhar no seu melhor, mas não tenho acesso imediato a um ponto de situação fidedigno.]

#prompt-box[Nesse caso, como Diretor, que informações exatas precisas que o novo sistema te dê de forma automática? Lembra-te que queremos algo simples e realista para a nossa dimensão.]

*Resposta do LLM (Simulação - Oliver):*
#quote(block: true)[Não preciso de nada complexo, bastam-me duas coisas claras no ecrã: 
+ Um Relatório Financeiro Mensal: Quero conseguir ver rapidamente, por mês, o número total de atletas, quantos já pagaram a quota e, o mais importante, uma lista destacada com os nomes de quem tem pagamentos em atraso. Só assim sei se temos dinheiro para pagar as inscrições nos torneios.
+ Um Relatório de Assiduidade e Compromisso (Performance): Não preciso de saber quantos pontos um jogador marcou no fim de semana. O que me mostra a performance e a saúde da equipa é o compromisso. Quero um relatório que cruze os dados do treinador e me mostre uma tabela com os atletas, a sua percentagem de presenças aos treinos e quantas vezes foram convocados para os jogos oficiais. Se eu vir que um jogador falta a 50% dos treinos, sei que tenho de ter uma conversa com ele para perceber o que se passa.]





=== Histórias de Utilizador (User Stories)

Após a validação das necessidades extraídas durante a fase de elicitação, 
procedeu-se à especificação formal dos requisitos do sistema. Para garantir 
que o desenvolvimento se mantém focado nas necessidades reais dos utilizadores, 
optou-se pela adoção do formato Ágil de _User Stories_. Esta abordagem permite 
descrever as funcionalidades do ponto de vista de quem interage com o sistema, 
associando sempre uma motivação de negócio a cada ação.

De forma a garantir o rigor técnico exigido na Engenharia de Software, cada 
_User Story_ é acompanhada pelos seus respetivos Critérios de Aceitação, que 
definem as condições exatas para que a funcionalidade seja considerada concluída 
com sucesso.

#prompt-box[
  Ficou muito fixe, obrigada. Mas, apesar de eu achar que isto não é bem do método 
  de Sommerville, o meu professor quer User Stories. Como é que avançamos agora a 
  partir desta simulação de entrevistas? Tem em conta que os atletas estão divididos 
  por escalões e que os eventos (treinos e jogos) devem estar associados a um escalão 
  específico, para que as listas de presenças e convocatórias sejam filtradas 
  automaticamente por categoria.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A transição dos métodos clássicos de elicitação para o 
  formato Ágil exigiu iterações rigorosas com o modelo. Após o _prompt_ inicial 
  gerar as _User Stories_ base, verificou-se que faltava rastreabilidade para 
  algumas operações técnicas. Através de _prompts_ corretivos posteriores (ex: 
  _"achas que é necessário acrescentar uma User Story sobre esse caso?"_ e _"Achas 
  que existe a necessidade de criar User Stories para estes últimos requisitos?"_), 
  o modelo foi forçado a mapear funcionalidades adicionais. Isto garantiu a criação 
  de histórias cruciais que a IA tinha inicialmente ignorado, como as notificações 
  automáticas (US04), a gestão de acessos e autenticação (US09 e US10) e o registo
  de resultados de jogo (US13) — identificados após nos apercebermos que algumas
  funcionalidades essenciais não tinham sido mapeadas na primeira iteração.]
]

==== Staff Administrativo (Gestão dos Atletas e Quotas)

*US01 - Registar Novo Atleta* \
_Descrição:_ Como Staff Administrativo, quero registar os dados pessoais e de 
contacto de um novo atleta no sistema, para que possa abandonar o uso de fichas 
de papel e evitar a perda de informações. \
_Critérios de Aceitação:_
+ O sistema deve disponibilizar um formulário com os campos: Nome, Data de 
  Nascimento, Contactos de Emergência e Escalão.
+ O sistema não deve permitir registar um atleta sem associar um escalão.
+ Após a submissão, o atleta deve ficar imediatamente visível na lista geral 
  do clube com o estado "Ativo".

*US02 - Editar Dados do Atleta* \
_Descrição:_ Como Staff Administrativo, quero poder consultar a lista de atletas 
ativos e editar os seus dados, para manter os contactos atualizados caso haja 
alterações (ex: mudança de número de telemóvel dos pais). \
_Critérios de Aceitação:_
+ O sistema deve permitir a pesquisa de um atleta pelo nome.
+ O sistema deve permitir alterar e guardar os campos de contacto de um atleta 
  já existente.

*US03 - Registar Pagamento de Mensalidade* \
_Descrição:_ Como Staff Administrativo, quero registar o pagamento da quota de 
um atleta num determinado mês, para que consiga controlar quem tem pagamentos 
em atraso sem depender de folhas de cálculo dispersas. \
_Critérios de Aceitação:_
+ O sistema deve permitir selecionar um atleta e o mês correspondente à quota.
+ O sistema deve permitir alterar o estado da mensalidade para "Paga" ou "Pendente".

*US04 - Notificar Quotas em Atraso* \
_Descrição:_ Como Staff Administrativo, quero acionar o envio de notificações 
para os atletas com pagamentos pendentes, para que possa agilizar a cobrança 
sem ter de escrever e enviar e-mails manualmente um a um. \
_Critérios de Aceitação:_
+ O sistema deve permitir visualizar a lista de atletas com quotas no estado 
  "Pendente".
+ O sistema deve permitir desencadear o envio de notificações para os atletas 
  listados.
+ O sistema deve enviar um e-mail com uma mensagem padronizada para o contacto 
  de e-mail registado na ficha do atleta.

*US05 - Desativar Registo de Atleta* \
_Descrição:_ Como Staff Administrativo, quero desativar o registo de um atleta 
que tenha abandonado o clube, para que as listas de marcação de treinos e 
cobranças fiquem limpas, sem apagar o histórico financeiro e desportivo passado. \
_Critérios de Aceitação:_
+ O sistema deve permitir alterar o estado de um atleta ativo para "Inativo" 
  mediante confirmação.
+ O atleta inativo deve deixar de aparecer nas listas do Treinador.
+ O histórico do atleta inativo tem de ser mantido nos relatórios da Direção.

==== Treinador (Gestão Desportiva)

*US06 - Criar Evento Desportivo* \
_Descrição:_ Como Treinador, quero agendar um novo Treino ou Jogo Oficial no 
sistema associado a um escalão, para que a calendarização desportiva fique 
centralizada e organizada por categoria. \
_Critérios de Aceitação:_
+ O sistema deve permitir criar um evento definindo o Tipo (Treino ou Jogo), 
  Data, Hora, Local e Escalão.
+ O sistema não deve permitir criar um evento sem associar um escalão.

*US07 - Registar Assiduidade no Treino* \
_Descrição:_ Como Treinador, quero aceder à lista dos jogadores do escalão 
correspondente após cada treino e marcar as presenças/faltas, para que deixe 
de depender de apontamentos em papel ou da memória. \
_Critérios de Aceitação:_
+ O sistema deve apresentar apenas os atletas ativos do escalão associado ao 
  evento do tipo "Treino".
+ O sistema deve permitir assinalar o estado de presença (Presente ou Faltou) 
  de forma rápida (ex: _checkbox_ ou botão de alternância).

*US08 - Elaborar Convocatória Baseada em Dados* \
_Descrição:_ Como Treinador, quero elaborar a lista de convocados para um jogo 
visualizando o histórico de faltas dos atletas do escalão correspondente nessa 
semana, para que as minhas decisões técnicas sejam justas e baseadas no 
compromisso real. \
_Critérios de Aceitação:_
+ Ao criar a convocatória para um evento do tipo "Jogo", o sistema deve exibir 
  apenas os atletas ativos do escalão associado ao jogo.
+ O sistema deve mostrar o número de faltas recentes de cada jogador junto ao 
  seu nome.
+ O sistema deve impedir a convocatória de mais de 14 jogadores para um único 
  jogo oficial.

==== Direção (Monitorização e Relatórios)

*US09 - Autenticar no Sistema* \
_Descrição:_ Como Utilizador (Diretor, Staff ou Treinador), quero iniciar sessão 
com o meu e-mail e palavra-passe, para que a privacidade dos dados do clube seja 
garantida e eu veja apenas as ferramentas correspondentes ao meu cargo. \
_Critérios de Aceitação:_
+ O sistema deve validar as credenciais e bloquear acessos errados.
+ O sistema deve redirecionar o utilizador para o seu Dashboard específico 
  consoante o seu perfil.
+ O sistema deve permitir terminar a sessão (Logout).

*US10 - Gerir Contas de Acesso* \
_Descrição:_ Como Diretor, quero criar, editar e desativar as contas de acesso 
dos funcionários, para que o clube tenha total autonomia sobre quem pode aceder 
e manipular as informações internas da plataforma. \
_Critérios de Aceitação:_
+ O sistema deve permitir à Direção criar uma conta com um perfil associado 
  (Staff ou Treinador).
+ O sistema não pode permitir e-mails duplicados na criação de contas.
+ O sistema deve permitir a desativação imediata do acesso de uma conta existente.

*US11 - Consultar Relatório Financeiro de Quotas* \
_Descrição:_ Como Diretor, quero consultar um relatório mensal automático do 
estado das quotas, para que saiba rapidamente quem está em incumprimento e qual 
a saúde financeira do clube, sem ter de pedir verificações manuais à 
administração. \
_Critérios de Aceitação:_
+ O sistema deve apresentar o número total de atletas com quotas pagas e 
  pendentes no mês atual.
+ O sistema deve destacar claramente uma lista com os nomes dos atletas que se 
  encontram em incumprimento.

*US12 - Consultar Relatório de Performance (Assiduidade)* \
_Descrição:_ Como Diretor, quero visualizar o índice de assiduidade e o histórico 
de convocatórias dos atletas, para que consiga avaliar o nível de compromisso da 
equipa de forma fidedigna. \
_Critérios de Aceitação:_
+ O sistema deve apresentar uma listagem dos atletas com a respetiva percentagem 
  de presenças em treinos.
+ O sistema deve mostrar o número total de jogos para os quais cada atleta foi
  convocado.

==== Treinador (Registo de Resultados)

*US13 - Registar Resultado de Jogo* \
_Descrição:_ Como Treinador, quero registar o resultado final e o detalhe de sets
de um jogo oficial, para que o histórico competitivo da equipa fique centralizado
e disponível para análise futura. \
_Critérios de Aceitação:_
+ O sistema deve permitir registar os sets ganhos pela BelaVida e pelo adversário
  para um evento do tipo "Jogo".
+ O sistema deve validar que o resultado é consistente com as regras do voleibol
  (mínimo de 3 sets disputados).
+ Cada jogo só pode ter um resultado registado; o sistema deve impedir duplicação.

=== Análise de documentos

Para garantir que a transição para o novo sistema digital respeita a realidade
operacional do Clube BelaVida e não omite informações críticas, procedeu-se à
técnica de Análise de Documentos. Esta etapa consistiu na recolha e estudo
intensivo dos artefactos físicos que a equipa utiliza atualmente para gerir o
clube, revelando-se fundamental para definir a estrutura de dados (campos e
variáveis) que o sistema terá de suportar.

Durante esta fase, foram analisados os seguintes elementos:

- *Fichas de Inscrição em papel:* A análise destes dossiês físicos permitiu
  mapear com exatidão os campos que o formulário digital de registo de atletas
  (RF03) deverá conter, nomeadamente informações cruciais como o NIF, contactos
  de emergência e dados médicos que não podem ser perdidos na transição.

- *Folhas e cadernos de registo de quotas:* O estudo dos apontamentos manuais
  onde a tesouraria era gerida pelo Staff Administrativo ajudou a compreender
  o fluxo de registo de cobranças. Observar a confusão destes registos em papel
  dispersos validou a necessidade de simplificar a vista das mensalidades no
  sistema em estados diretos ("Paga", "Pendente" ou "Atraso").

- *Cadernos de apontamentos do Treinador:* A observação dos registos manuais
  de treino evidenciou a forma como as presenças e ausências eram anotadas a
  caneta e, posteriormente, cruzadas de forma rudimentar para a criação das
  convocatórias, servindo de base para o design da interface do módulo de
  Gestão Desportiva.

#prompt-box[
  Aplica a técnica de análise de documentos ao caso do Clube BelaVida. Que
  documentos físicos existem atualmente no clube que devem ser analisados para
  garantir que o sistema digital não perde informação crítica? Para cada documento,
  indica que campos ou informações devem ser preservados no sistema.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava uma lista genérica de documentos
  típicos de qualquer clube desportivo, sem relação com a realidade específica do
  BelaVida. Para corrigir, foram aplicadas as seguintes melhorias:
  - *Ancoragem ao contexto real:* Mencionar explicitamente os três intervenientes
    (Oliver, a irmã e o treinador) e os seus processos atuais (fichas de papel,
    folhas de Excel, cadernos) forçou o modelo a focar-se nos artefactos concretos
    do clube em vez de documentos genéricos.
  - *Ligação aos requisitos:* A instrução de associar cada documento a campos
    específicos do sistema garantiu que a análise serviu o seu propósito — definir
    a estrutura de dados — e não ficou apenas como uma lista descritiva sem impacto
    na especificação.]
]

=== Questionários

Tendo em conta que a fase inicial de exploração e levantamento de requisitos foi
suportada por simulações através de Inteligência Artificial (LLMs), a aplicação
de questionários assumiu um papel crítico de verificação e validação. Uma vez que
as entrevistas exploratórias não foram realizadas diretamente às pessoas físicas,
o questionário assumiu o papel de ferramenta de retificação e confirmação.

Foi elaborado e distribuído um questionário digital direcionado aos três
_stakeholders_ do projeto: o fundador (Oliver), a responsável administrativa
(irmã) e o treinador principal. O formulário foi estruturado com base nas
necessidades e Histórias de Utilizador (_User Stories_) extraídas inicialmente,
solicitando aos intervenientes que confirmassem se os problemas identificados e
as soluções propostas correspondiam, de facto, à sua realidade operacional diária.

Esta abordagem permitiu não só retificar as suposições feitas pelo modelo de
linguagem — garantindo que nenhum requisito essencial ficava esquecido —, como
também assegurou que o sistema proposto não contemplava funcionalidades irrealistas
ou desnecessárias para a dimensão atual do Clube BelaVida. Através das respostas
a este questionário, a equipa de desenvolvimento obteve a certeza final e o aval
dos verdadeiros utilizadores para avançar com confiança para a especificação
técnica do sistema.

#prompt-box[
  A elicitação de requisitos foi feita com simulações por LLM. Que técnica devo
  usar para validar os requisitos obtidos junto dos _stakeholders_ reais (Oliver,
  a irmã e o treinador) de forma rápida e estruturada, tendo em conta a sua
  disponibilidade limitada? Como estruturo essa técnica para garantir que confirma
  os problemas identificados e as soluções propostas?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial sugeria realizar entrevistas presenciais
  adicionais, ignorando a restrição de disponibilidade dos _stakeholders_ já
  identificada na secção de metodologia. Para obter uma sugestão adequada ao
  contexto, foram adicionadas duas restrições:
  - *Disponibilidade limitada:* Tornar explícita esta restrição levou o modelo a
    sugerir questionários digitais em vez de entrevistas presenciais, que seriam
    incompatíveis com os prazos do projeto.
  - *Objetivo de validação:* A instrução de "confirmar problemas e soluções" em
    vez de "descobrir novos requisitos" orientou o modelo para uma técnica de
    verificação e não de exploração — papel distinto do que as simulações por LLM
    já tinham desempenhado.]
]


== Especificação de Requisitos de Software

A especificação de requisitos é a fase onde se traduzem as necessidades dos
_stakeholders_ em descrições concretas e verificáveis do que o sistema deve fazer.
Enquanto a elicitação serviu para descobrir e validar essas necessidades, esta fase
tem como objetivo documentá-las de forma rigorosa, garantindo que a equipa de
desenvolvimento tem indicações claras sobre o comportamento esperado da plataforma
em qualquer situação operacional do clube.

A especificação está organizada em dois grupos: os Requisitos Funcionais, que
descrevem as ações e serviços que o sistema deve executar, e os Requisitos Não
Funcionais, que definem os atributos de qualidade que a solução deve respeitar.
Para garantir a rastreabilidade entre esta fase e as anteriores, cada requisito
documenta a sua fonte — a simulação de entrevista ou a _User Story_ que lhe deu
origem.

#prompt-box[
  Faz-me uma pequena introdução para a fase de especificação dos requisitos. Fala
  de como é uma fase importante em que definimos as funcionalidades do sistema e as
  suas restrições. Não excedas 15 linhas.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A primeira versão gerada era demasiado académica e usava
  linguagem corporativa desadequada para um relatório técnico de licenciatura — com
  expressões como "ponte lógica entre as necessidades reais" e "estrutura modular
  onde cada requisito espelha diretamente". Para corrigir, foram aplicadas duas
  alterações ao _prompt_:
  - *Restrição de extensão:* O limite de 15 linhas forçou o modelo a ser direto e
    a eliminar o texto de preenchimento que não acrescentava informação.
  - *Pedido de linguagem simples:* Foi adicionada a instrução "usa linguagem clara
    e direta, adequada a um relatório técnico de licenciatura" que resultou num
    texto mais acessível e alinhado com o tom do restante documento.]
]

=== Requisitos Funcionais

Os Requisitos Funcionais descrevem as ações específicas, comportamentos e serviços que o sistema de informação tem a obrigatoriedade de executar. Na prática, traduzem o "o quê" da aplicação, definindo como o sistema reage a determinadas interações, que regras de negócio aplica e que saídas produz para os diferentes utilizadores. A listagem que se segue foi detalhada com um elevado nível de granularidade — incluindo as validações e comportamentos esperados do sistema —, garantindo que a futura equipa de desenvolvimento tem indicações inequívocas sobre o funcionamento da plataforma em qualquer cenário operacional do clube.

Os primeiros requisitos funcionais, referidos pelo fundador do clube Oliver Faísca, relacionam-se com a gestão dos utilizadores do sistema. Este necessita de total autonomia para gerir os recursos humanos da plataforma o que torna necessário definir requisitos correspondentes a algumas operações _CRUD (Create, Read, Update & Delete)_ sobre utilizadores e fundamenta o primeiro requisito do sistema.

A base de qualquer sistema interno seguro começa no controlo de quem lhe acede. Conforme estabelecido pela Direção, o Oliver necessita de total autonomia para gerir os recursos humanos da plataforma, o que fundamenta o primeiro requisito de administração.

#prompt-box[
  Faz-me um pequeno texto onde expliques de forma sucinta o que são requisitos funcionais e para que servem. Diz também que vamos definir operações CRUD e de sequida dá me uma lista dos requisitos de utilizador e de sistema dos requisitos funcionais.

    #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
  #text(style: "normal")[Em relação ao texto mantivemos o mesmo sem ser preciso nenhuma alteração. Já em relação aos requisitos, estes foram apresentados em lista e foram questionados antes de serem colocados no relatório. As questões e esclarecimentos de dúvidas feitas podem ser vistos a seguir.]
]

#figure(
  caption: [RF01 - Gestão de Contas de Utilizadores],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [A *Direção* é capaz de criar e gerir as contas de acesso dos restantes funcionários do clube.],
    [*Fonte:*], [Oliver Faísca (Direção - Refinamento de Administração da Equipa)],
    [*Área do sistema:*], [Administração do Sistema],
    [*Requisitos de sistema:*], [
      + O sistema deve disponibilizar, apenas para o perfil de "Direção", uma área de "Gestão de Utilizadores".
      + O Diretor deve conseguir criar uma nova conta de acesso, introduzindo o nome, e-mail, uma palavra-passe temporária e definindo o perfil de permissões (Staff Administrativo ou Treinador).
      + O sistema não deve permitir a criação de contas com e-mails já registados.
      + O Diretor deve conseguir desativar a conta de um funcionário, revogando imediatamente o seu acesso.
    ],
    [*Relevância para a aplicação:*], [Permite ao clube ser autónomo na gestão de acessos sem depender de terceiros, mantendo o controlo centralizado na Direção.]
  )
)

Com as contas de funcionário devidamente geridas, torna-se imperativo garantir que o acesso aos dados é restrito. A autenticação assegura que cada perfil visualiza apenas os módulos pertinentes à sua função.

#figure(
  caption: [RF02 - Autenticação e Controlo de Acesso],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Utilizador* é capaz de se autenticar de forma segura para aceder à sua área reservada.],
    [*Fonte:*], [Oliver Faísca (Direção - Requisito de Segurança e Privacidade)],
    [*Área do sistema:*], [Autenticação e Segurança],
    [*Requisitos de sistema:*], [
      + O sistema deve solicitar e-mail e palavra-passe no ecrã inicial.
      + O sistema deve validar as credenciais e redirecionar para o _Dashboard_ correspondente ao perfil.
      + O sistema deve bloquear o acesso direto a páginas internas a utilizadores não autorizados.
      + O sistema deve disponibilizar a opção de _Logout_.
    ],
    [*Relevância para a aplicação:*], [Garante a privacidade dos dados (RGPD) e mantém a interface focada nas tarefas de cada funcionário.]
  )
)

#prompt-box[

  Considera que o diretor, o staff administrativo e o treinador têm páginas semelhantes, no entanto, algumas funções que um faz os outros não fazem. Corrige a parte em que existe um overlap de funções. O treinador não deve de ter acesso aos pagamentos das quotas. Não esquecer ds requisitos CRUD em que o diretor tem de ser capaz de criar ou eliminar a conta de um funcionario, o staff tem de ser capaz de fazer o mesmo para os atletas e o treinador nao tem acesso a essa parte. Para além disso reve todos os requisitos e retira qualquer referencia à UI, isto é não quero frases como clicar em botão ou semelhantes.
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
#text(style: "normal")[Este _prompt_ obrigou à introdução dos conceitos de 
  Autenticação e Controlo de Acessos Baseado em Perfis, tendo evoluído em duas 
  iterações principais:
  - *Remoção de Referências à UI:* Na primeira resposta gerada, os requisitos 
    eram demasiado dependentes da interface (ex: "deve existir um botão"). O 
    _prompt_ foi refinado para exigir uma linguagem agnóstica à UI, tornando os 
    requisitos independentes de qualquer decisão de design.
  - *Introdução de Operações CRUD Completas:* Face à ausência de operações de 
    criação e eliminação de registos na resposta inicial, reforçou-se explicitamente 
    a necessidade de distinguir as permissões por perfil: o diretor gere contas de 
    funcionários, o staff gere contas de atletas e o treinador não tem acesso a 
    esta funcionalidade.
  - *Conceito de _Soft Delete_:* A definição das operações CRUD levou o modelo a 
    introduzir o conceito de inativação lógica, devidamente justificado pela 
    necessidade de preservar o histórico de pagamentos pendentes associados a 
    atletas que abandonam o clube, evitando a perda de dados financeiros críticos.]
]

Ultrapassada a camada de segurança, o foco transita para as operações do Staff Administrativo: a transição das fichas de papel para um registo digital dos atletas.

#figure(
  caption: [RF03 - Registo de Novos Atletas],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Staff Administrativo* é capaz de registar um novo atleta no sistema.],
    [*Fonte:*], [Staff Administrativo (Simulação 1)],
    [*Área do sistema:*], [Gestão de Atletas],
    [*Requisitos de sistema:*], [
      + Formulário com: Nome, Data de Nascimento, CC, NIF, Email, Contacto de Emergência e Dados Médicos.
      + Rejeição de campos obrigatórios vazios ou formatos inválidos (NIF, Email, Escalão).
      + Gravação com estado "Ativo" automático após validação.
    ],
    [*Relevância para a aplicação:*], [Centraliza a informação e elimina a dependência do papel, facilitando o acesso a dados médicos e fiscais.]
  )
)

De forma a evitar erros de informação desatualizada, o sistema assegura a possibilidade de editar os dados fornecidos pelos atletas sempre que necessário.

#figure(
  caption: [RF04 - Consulta e Edição de Dados de Atletas],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Staff Administrativo* é capaz de consultar e editar os dados de um atleta.],
    [*Fonte:*], [Staff Administrativo (US02)],
    [*Área do sistema:*], [Gestão de Atletas],
    [*Requisitos de sistema:*], [
      + Listagem geral com pesquisa rápida (Nome/NIF).
      + Acesso à ficha detalhada para edição.
      + Validação de alterações antes da gravação.
    ],
    [*Relevância para a aplicação:*], [Garante a precisão da informação (contactos de emergência e dados médicos) ao longo do tempo.]
  )
)

Para as saídas de jogadores sem comprometer o histórico (presenças ou quotas), o sistema adota o _Soft Delete_. Esta inativação lógica preserva os dados cruciais e as dívidas pendentes para o balanço financeiro.

#figure(
  caption: [RF05 - Desativação de Atletas (Soft Delete)],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Staff Administrativo* é capaz de desativar o registo de um atleta que abandone o clube.],
    [*Fonte:*], [Staff Administrativo (Preservação de Dados)],
    [*Área do sistema:*], [Gestão de Atletas],
    [*Requisitos de sistema:*], [
      + Opção "Desativar" com pedido de confirmação.
      + Alteração de estado para "Inativo" sem eliminação física da base de dados.
      + Atletas inativos são removidos das listas operacionais, mas mantidos nos relatórios históricos.
    ],
    [*Relevância para a aplicação:*], [Mantém as listas diárias limpas preservando a integridade do histórico financeiro e desportivo.]
  )
)

Com os dados digitalizados, a gestão financeira foca-se no controlo de mensalidades e numa funcionalidade de notificação ágil para cobranças.

#figure(
  caption: [RF06 - Gestão de Quotas e Notificações],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Staff Administrativo* é capaz de registar pagamentos e notificar incumprimentos.],
    [*Fonte:*], [Staff Administrativo (Refinamento da Equipa)],
    [*Área do sistema:*], [Gestão Financeira],
    [*Requisitos de sistema:*], [
      + Consulta de histórico de mensalidades por atleta.
      + Alteração de estado de "Pendente" para "Paga".
      + Envio automático de e-mail de cobrança padronizado após ação do utilizador.
    ],
    [*Relevância para a aplicação:*], [Vital para a sustentabilidade do clube, automatizando a tarefa morosa de cobrança.]
  )
)

#prompt-box[
  Para além do que pedimos no requisito de registo de jogador, adiciona dados médicos porque acho que é importante saber se um jogador já se aleijou ou se tem alergias. Em relação ao requisito dos pagamentos, eu quero que a irmã do Oliver possa registar pagamentos, mas também quero que ela possa notificar os atletas que precisam de pagar a sua quota, só que também me faz sentido que eles sejam notificados automaticamente. Explica-me a melhor forma de fazer isto tendo em conta o que sabes do sistema
  
  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
  #text(style: "normal")[A formulação inicial dos requisitos apresentou falhas e incompletude que exigiram múltiplas afinações. Foi também inquerido ao sistema a melhor forma de notificar os atletas sendo posteriormente discutido as diferenças entre notificação por email e notificação por SMS. Como notificação por SMS é um serviço pago, optamos por notificar os atletas apenas quando necessário por email.]
]

Para o Treinador, o sistema centraliza o agendamento de eventos, permitindo a automação de treinos recorrentes para maximizar a eficiência.

#figure(
  caption: [RF07 - Agendamento de Eventos e Recorrência],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Treinador* é capaz de agendar eventos desportivos e treinos recorrentes associados a um escalão.],
    [*Fonte:*], [Treinador (US06)],
    [*Área do sistema:*], [Gestão Desportiva (Calendário)],
    [*Requisitos de sistema:*], [
      + Formulário com: Tipo (Treino/Jogo), Data, Hora, Escalão e Local.
      + O sistema deve impedir a criação de um evento sem associar um escalão.
      + Configuração de periodicidade para treinos.
      + Geração automática de ocorrências e possibilidade de edição individual.
    ],
    [*Relevância para a aplicação:*], [Reduz o esforço administrativo, planeando a rotina de treinos de uma só vez com antecedência, com toda a calendarização organizada por escalão.]
  )
)

Surge agora a necessidade de monitorizar a participação efetiva através do controlo sistemático das presenças após cada treino.

#figure(
  caption: [RF08 - Registo de Assiduidade],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Treinador* é capaz de registar a assiduidade dos atletas do escalão correspondente.],
    [*Fonte:*], [Treinador (US07)],
    [*Área do sistema:*], [Gestão Desportiva (Assiduidade)],
    [*Requisitos de sistema:*], [
      + O sistema deve apresentar apenas os atletas ativos do escalão associado ao evento de treino selecionado.
      + Registo expedito de "Presente" ou "Faltou".
      + Gravação no histórico individual do atleta.
    ],
    [*Relevância para a aplicação:*], [Elimina o papel e cria a base de dados necessária para convocatórias baseadas no mérito, organizada por escalão.]
  )
)

A assiduidade permite a tarefa mais crítica: a convocatória. O sistema facilita a escolha exibindo as faltas recentes dos atletas do escalão, filtrando apenas os elegíveis para o jogo em causa.

#figure(
  caption: [RF09 - Elaboração de Convocatórias],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Treinador* é capaz de elaborar uma convocatória baseada em dados de assiduidade.],
    [*Fonte:*], [Treinador (US08)],
    [*Área do sistema:*], [Gestão Desportiva (Convocatórias)],
    [*Requisitos de sistema:*], [
      + O sistema deve exibir apenas os atletas ativos do escalão associado ao jogo.
      + Exibição do número de faltas recentes junto ao nome de cada atleta.
      + Limite máximo de 14 atletas por convocatória.
    ],
    [*Relevância para a aplicação:*], [Garante transparência técnica e decisões baseadas no compromisso real de cada atleta, com listas filtradas por escalão.]
  )
)

Uma vez fechada a convocatória, o sistema notifica automaticamente os atletas selecionados com os detalhes do jogo, eliminando a necessidade de comunicações informais.

#figure(
  caption: [RF10 - Notificação de Convocatória por E-mail],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Treinador* é capaz de notificar os atletas convocados por e-mail.],
    [*Fonte:*], [Treinador (US08 — critério de aceitação: notificação dos convocados por e-mail após fecho da convocatória)],
    [*Área do sistema:*], [Gestão Desportiva (Convocatórias)],
    [*Requisitos de sistema:*], [
      + Envio automático de e-mail via SMTP com os detalhes do jogo (data, hora, local) a cada atleta convocado.
      + O envio deve ser desencadeado após a confirmação da convocatória.
    ],
    [*Relevância para a aplicação:*], [Resolve a desorganização das comunicações informais (mensagens de grupo), centralizando e formalizando a notificação de convocatória.]
  )
)
#pagebreak()
#prompt-box[
  O requisito sobre os jogos não está bem especificado. Já foi decidido que vamos 
  trabalhar com notificações por e-mail via SMTP. Atualiza o requisito 3 para 
  refletir isso. Para além disso, esqueceste-te de um requisito relacionado com 
  treinos e assiduidade. Adiciona um requisito que permita ao treinador marcar
  presenças e faltas dos jogadores, baseado na User Story 8.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A análise dos requisitos gerados pela IA revelou
  imprecisões e omissões que exigiram intervenção humana em duas frentes:
  - *Requisito em Falta:* O modelo omitiu completamente o registo de assiduidade
    nos treinos. Foi necessário identificar esta lacuna e solicitar explicitamente
    a criação de um requisito dedicado, ancorado na User Story 8 (US07), que responsabiliza
    o treinador pelo controlo de presenças e faltas.
  - *Imprecisão no Canal de Notificação:* O requisito de convocatória estava 
    subespecificado, sem definir o meio de comunicação. O prompt corrigiu esta 
    ambiguidade ao decidir explicitamente pelo envio de e-mails via SMTP, 
    descartando alternativas como SMS devido aos custos de APIs pagas.]
]

Por fim, os dados alimentam a visão estratégica da Direção através de dois relatórios de monitorização distintos: um financeiro e um de performance desportiva.

#figure(
  caption: [RF11 - Relatório Financeiro de Quotas],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [A *Direção* é capaz de consultar o estado financeiro mensal do clube.],
    [*Fonte:*], [Oliver Faísca (US11)],
    [*Área do sistema:*], [Relatórios e Monitorização],
    [*Requisitos de sistema:*], [
      + O sistema deve apresentar o número total de atletas com quotas pagas e pendentes no mês atual.
      + O sistema deve listar os atletas em incumprimento de forma destacada.
    ],
    [*Relevância para a aplicação:*], [Permite à Direção monitorizar a sustentabilidade financeira do clube sem depender de verificações manuais.]
  )
)

Com a saúde financeira acompanhada, a Direção necessita igualmente de avaliar o compromisso desportivo da equipa através dos dados de assiduidade e convocatórias.

#figure(
  caption: [RF12 - Relatório de Performance e Assiduidade],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [A *Direção* é capaz de consultar o índice de assiduidade e o histórico de convocatórias dos atletas.],
    [*Fonte:*], [Oliver Faísca (US12)],
    [*Área do sistema:*], [Relatórios e Monitorização],
    [*Requisitos de sistema:*], [
      + O sistema deve apresentar a percentagem de presenças em treinos por atleta.
      + O sistema deve apresentar o número total de jogos para os quais cada atleta foi convocado.
    ],
    [*Relevância para a aplicação:*], [Permite avaliar o nível de compromisso da equipa de forma fidedigna, com base em dados objetivos.]
  )
)

Complementando a gestão de eventos, o sistema deve permitir ao Treinador registar o resultado oficial de cada jogo disputado, preservando o histórico competitivo da equipa.

#figure(
  caption: [RF13 - Registo de Resultados de Jogos],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },
    [*Requisito de utilizador:*], [O *Treinador* é capaz de registar o resultado final e o detalhe de sets de um jogo oficial.],
    [*Fonte:*], [Treinador (US13)],
    [*Área do sistema:*], [Gestão Desportiva (Resultados)],
    [*Requisitos de sistema:*], [
      + O sistema deve permitir registar os sets ganhos pela BelaVida e pelo adversário para um evento do tipo "Jogo".
      + O sistema deve validar que o resultado é consistente com as regras do voleibol (mínimo de 3 sets disputados).
      + Cada jogo só pode ter um resultado registado; o sistema deve impedir duplicação.
    ],
    [*Relevância para a aplicação:*], [Centraliza o histórico competitivo da equipa, eliminando registos dispersos e permitindo análises de desempenho futuras.]
  )
)

=== Requisitos Não Funcionais


A especificação dos Requisitos Não Funcionais define os atributos de qualidade, as restrições tecnológicas e as normas de segurança que o sistema deve cumprir para garantir uma operação fiável e adequada ao contexto do Clube BelaVida.

#prompt-box[
  Faz uma pequena introdução para os requisitos não funcionais e dá-me uma lista com esses requisitos.

  Tem em conta que isto não é um sistema critico e dá-me requisitos realistas para o sistema tendo em conta alguma segurança

    #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]
  
#text(style: "normal")[A formulação inicial do _prompt_ era demasiado aberta, 
  o que levou a LLM a gerar requisitos não funcionais desproporcionais à realidade 
  do projeto. Foram necessárias várias iterações para corrigir este desvio:
  - *Contextualização da Criticidade do Sistema:* A resposta inicial incluía 
    requisitos de disponibilidade excessivos (ex: 99,9% de uptime, funcionamento 
    24/7), inadequados para uma associação desportiva local. A instrução explícita 
    de que "isto não é um sistema crítico" forçou o modelo a calibrar as exigências 
    para um nível realista e proporcional ao contexto do clube.
  - *Adequação dos Requisitos de Segurança:* Sem orientação específica, o modelo 
    propôs mecanismos de segurança complexos e dispendiosos. A inclusão da diretriz 
    "tendo em conta alguma segurança" redirecionou o modelo para soluções simples e 
    implementáveis, como autenticação por credenciais e controlo de acessos por 
    perfil.
  - *Controlo de Extensão:* O pedido de uma "pequena introdução" limitou a tendência 
    do modelo para gerar descrições técnicas exaustivas, mantendo o texto acessível 
    e adequado à dimensão do projeto.]
]

#figure(
  caption: [RNF01 - Usabilidade e Responsividade],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },

    [*Requisito Não Funcional:*], [A interface do sistema deve ser obrigatoriamente responsiva e otimizada para ecrãs de menor dimensão (smartphones).],
    
    [*Relevância para a aplicação:*], [É fundamental que o Treinador consiga aceder ao sistema e registar as presenças de forma expedita e confortável enquanto está de pé no pavilhão durante os treinos, sem depender de um computador portátil.]
  )
)

#figure(
  caption: [RNF02 - Privacidade e RGPD],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },

    [*Requisito Não Funcional:*], [O sistema deve assegurar a total privacidade e proteção dos dados pessoais dos atletas (NIF, contactos e informações médicas).],
    
    [*Relevância para a aplicação:*], [Tratando-se de um clube com vários praticantes, o sistema tem o dever legal de garantir que informações fiscais ou médicas nunca ficam expostas a perfis não autorizados.]
  )
)

#figure(
  caption: [RNF03 - Segurança],
  table(
    columns: (30%, 70%),
    align: (col, row) => if col == 0 { right } else { left },
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if col == 0 { luma(240) } else { white },

    [*Requisito Não Funcional:*], [Todas as palavras-passe dos utilizadores (Direção, Staff e Treinador) devem ser armazenadas em formato de hash na base de dados.],
    
    [*Relevância para a aplicação:*], [Previne o roubo de identidades e o acesso indevido à plataforma e aos dados sensíveis do clube, caso a infraestrutura sofra algum tipo de vulnerabilidade ou ataque cibernético.]
  )
)


== Validação dos Requisitos Estabelecidos

=== Validação de Requisitos

De acordo com a metodologia de Sommerville, a validação de requisitos é a etapa
onde se demonstra que as especificações definidas correspondem efetivamente às
necessidades reais dos _stakeholders_. Apesar do rigor técnico aplicado na fase
de especificação, é imperativo garantir que o sistema projetado resolve os
problemas práticos de quem o vai utilizar diariamente. Para tal, o processo de
validação baseou-se nas seguintes abordagens:

+ *Reunião de Revisão com o Cliente:* Realizou-se uma sessão formal de validação
  conjunta com os representantes do Clube BelaVida (a Direção, o Staff
  Administrativo e a Equipa Técnica). Durante esta interação, as _User Stories_
  formuladas foram lidas e traduzidas para linguagem não-técnica, garantindo que
  o cliente compreendia o que iria ser desenvolvido. Foi nesta validação que o
  cliente confirmou que as funcionalidades mapeadas resolviam as dores iniciais e
  que não havia requisitos em falta do seu ponto de vista operacional.

+ *Negociação de Viabilidade e Realismo:* As funcionalidades foram escrutinadas
  em conjunto com a Direção face à realidade orçamental e tecnológica de um clube
  amador. Um exemplo prático desta validação conjunta resultou na decisão de
  automatizar as notificações exclusivamente via e-mail. O cliente compreendeu e
  validou que a integração de SMS traria custos recorrentes de API que tornariam
  a manutenção do sistema financeiramente insustentável.

+ *Verificação Interna de Completude e Consistência:* Paralelamente à validação
  com o cliente, a equipa de desenvolvimento procedeu a uma revisão técnica
  rigorosa. Este escrutínio permitiu salvaguardar a arquitetura do sistema face
  aos pedidos do cliente, resultando na implementação de mecânicas essenciais
  como o sistema de Controlo de Acessos (RBAC) e o _Soft Delete_ de atletas.

#prompt-box[
  Seguindo a metodologia de Sommerville, que abordagens devo usar para validar
  os requisitos do sistema BelaVida junto dos _stakeholders_? Tem em conta que
  a elicitação foi feita por simulação com LLM e que os _stakeholders_ são o
  Oliver, a irmã e o treinador de um clube local com recursos limitados.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava abordagens de validação
  académicas e desproporcionais à escala do projeto — incluindo revisões formais
  com múltiplos revisores e prototipagem extensiva. Para adequar as sugestões
  à realidade do BelaVida, foram aplicadas duas correções:
  - *Contextualização dos _stakeholders_:* Mencionar que são três pessoas de um
    clube local com recursos limitados forçou o modelo a sugerir abordagens
    simples e exequíveis, como sessões de revisão conjuntas e questionários,
    em vez de processos formais desajustados.
  - *Ligação à metodologia de elicitação:* Indicar que a elicitação foi feita
    por LLM foi determinante — o modelo percebeu que a validação tinha um papel
    adicional de verificar as suposições da simulação, o que levou à sugestão
    da negociação de viabilidade como abordagem específica para confirmar que
    as decisões tomadas pela IA eram aceitáveis para o cliente real.]
]



#figure(
  include "ataReuniao/reuniaox.typ",
  caption: [Ata de Reunião: Revisão e Validação de Requisitos]
)

== Modelação do Sistema (UML)
=== Modelo de domínio

O modelo de domínio apresenta, de forma gráfica e concisa, as entidades que compõem
o problema de gestão do Clube BelaVida e as relações entre elas. Trata-se de uma
representação conceptual do domínio do problema — não da solução — onde as entidades
são candidatas a classes na fase de desenho, as relações traduzem associações
identificadas durante o levantamento de requisitos, e os atributos são intencionalmente
simples. Na dúvida entre representar algo como atributo ou como entidade independente,
optou-se pela segunda opção, favorecendo a clareza das relações sobre a completude
dos atributos.

// #figure(
//   image("diagramas/modelodedominio.png"),
//   caption: [Modelo de Domínio do sistema BelaVida]
// )

As entidades, relações e atributos do modelo de domínio descrevem-se de seguida, destacando as situações particulares que merecem nota.

A entidade *Escalão* ocupa uma posição central no modelo: é a partir dela que se
organizam tanto os *Atletas* como os *Eventos*, o que reflete a necessidade
operacional de filtrar automaticamente jogadores e atividades por categoria
competitiva — uma das principais dores identificadas na elicitação de requisitos.

A entidade *Evento* engloba dois tipos de ocorrências no clube: treinos e jogos.
Ambos partilham os mesmos atributos de base, mas diferem nas operações associadas,
o que justifica a sua separação conceptual sem necessidade de os tratar como
entidades distintas nesta fase.

A *Presença* e a *Convocatória* surgem como entidades de associação — representam
a ligação entre um *Atleta* e um *Evento*, acrescentando informação própria a essa
relação (estado de presença e estado de notificação, respetivamente). O *Resultado*
de um evento do tipo jogo é composto por um conjunto de *Sets*, cada um com a
pontuação de ambas as equipas.

#prompt-box[
  Com base no enunciado do projeto e nos requisitos levantados, constrói o modelo
  de domínio do sistema BelaVida. Representa as entidades do problema e as relações
  entre elas com cardinalidades. Os atributos devem ser simples; na dúvida entre
  atributo e entidade, opta por criar uma entidade. Não incluas detalhes de
  implementação. O sistema gere atletas organizados por escalão, quotas mensais,
  eventos desportivos com presenças e convocatórias, e utilizadores com perfis
  distintos.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerou um modelo demasiado próximo de
  um diagrama de classes, com tipos de dados, métodos e detalhes de implementação.
  Duas correções foram necessárias:
  - *Nível de abstração:* A instrução "não incluas detalhes de implementação"
    eliminou referências a tipos como `uuid` ou `boolean` e forçou atributos
    simples e conceptuais. O modelo passou a representar o problema e não a solução.
  - *Entidades vs. atributos:* O _prompt_ inicial colapsava algumas entidades em
    atributos (por exemplo, *Escalão* aparecia apenas como um campo de *Atleta*).
    A regra explícita de preferir entidades forçou a sua promoção a entidade
    independente, tornando visível a sua centralidade no domínio do problema.]
]

=== Diagrama e especificação de Casos de Uso (Use Cases)

#let casoDeUso(
  nome: "",
  ator: "",
  desc: "",
  pre: "",
  pos: "",
  normal: [],
  alternativos: (),
  excecoes: (),
  maqueta: ""
) = {
  figure(
    caption: [Caso de uso "#nome"],
    table(
      columns: (25%, 75%),
      align: left,
      stroke: (dash: "densely-dotted", thickness: 0.75pt),
      fill: (col, row) => if col == 0 { luma(240) } else { white },
      
      [*Caso de uso*], [ #nome ],
      [*Ator*], [ #ator ],
      [*Descrição*], [ #desc ],
      [*Pré-condição*], [ #pre ],
      [*Pós-condição*], [ #pos ],
      [*Fluxo normal*], [ #normal ],
      
      ..alternativos.map(alt => (
        [*Fluxo alternativo #alt.at(0)*], 
        [ #alt.at(1) ]
      )).flatten(),

      ..excecoes.map(exc => (
        [*Fluxo de exceção #exc.at(0)*], 
        [ #exc.at(1) ]
      )).flatten(),
      
      [*Maqueta associada*], [ #maqueta ]
    )
  )
}

A transição da fase de especificação de requisitos para o desenho arquitetural
exige uma representação clara e inequívoca das interações entre os utilizadores
e a plataforma. A modelação através de Casos de Uso não tem como único propósito
listar as funcionalidades do software; o seu objetivo primordial é estabelecer
as fronteiras do sistema e documentar o comportamento esperado sob a perspetiva
de quem o opera.

Para dominar a complexidade inerente à digitalização do Clube BelaVida, optou-se
por uma abordagem _Top-Down_. Primeiramente, elaborou-se um diagrama de contexto
macro (Casos de Uso Gerais), estruturado em torno dos intervenientes e dos grandes
subsistemas em que estes atuam.

A identificação e separação rigorosa dos perfis de utilizador começa por uma
generalização do ator abstrato "Funcionário". Deste, derivam os três perfis reais
("Diretor", "Staff Administrativo" e "Treinador"). Esta definição visual
reflete diretamente o modelo de Controlo de Acessos (RBAC), assegurando que cada
ator interage exclusivamente com as áreas pertinentes à sua função.

Para evitar um mapeamento monolítico e confuso na visão geral do sistema, as
interações foram agrupadas em grandes áreas de atuação:
  + Administração do Sistema: Onde o Diretor opera, ramificando-se na
    "Gestão de Utilizadores" (controlo de acessos) e na "Gestão Administrativa"
    (Dashboards e relatórios estratégicos).
  + Operações e Tesouraria: Entregue ao Staff Administrativo, dividido na
    "Gestão Operacional" (digitalização da base de dados e gestão de fichas
    de atletas) e na "Gestão Financeira" (controlo rigoroso de quotas e
    cobranças).
  + Gestão Desportiva: O "terreno de jogo" do Treinador, onde todo o foco reside
    no planeamento do calendário por escalão, métricas de assiduidade e
    automatização de convocatórias.

Esta abstração prévia garante que as necessidades mapeadas se traduzem em
processos de negócio reais e coesos. Nas secções seguintes, cada um destes
grandes subsistemas é decomposto, apresentando-se as especificações detalhadas
dos Casos de Uso individuais que os compõem.

#prompt-box[
  Com base nos requisitos funcionais e nas _User Stories_ definidas, gera os
  diagramas de casos de uso do sistema BelaVida e especifica cada caso de uso
  em tabela. Para cada caso de uso, traça a origem da pré-condição, pós-condição
  e fluxos de exceção aos requisitos funcionais correspondentes. Organiza os casos
  de uso por perfil de utilizador: Diretor, Staff Administrativo e Treinador.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava tabelas de casos de uso com
  pré e pós-condições genéricas desligadas dos requisitos — por exemplo,
  "sistema regista o atleta" como pós-condição sem referenciar qual o RF que
  a define. Foram necessárias duas iterações de refinamento:
  - *Rastreabilidade obrigatória:* A instrução explícita de "traçar a origem
    aos requisitos funcionais" forçou o modelo a consultar os RF antes de
    definir cada elemento do caso de uso, resultando em tabelas com justificação
    técnica e não apenas com passos operacionais.
  - *Separação por perfil:* O _prompt_ inicial gerava todos os casos de uso
    numa lista única sem organização. A instrução de organizar por perfil
    de utilizador alinhou a estrutura dos casos de uso com a arquitetura RBAC
    já definida, tornando imediata a correspondência entre ator e operações.]
]

#figure(
  image("diagramas/diagrama_usecase_geral.png"),
  caption: [Diagrama de Casos de Uso Geral do Sistema]
)

Com a visão macro do sistema estabelecida, torna-se necessário decompor esta
arquitetura funcional para uma análise mais rigorosa e detalhada. Nas secções
seguintes, o sistema será fragmentado de acordo com as áreas de responsabilidade
dos seus intervenientes principais — Diretor, Staff Administrativo e
Treinador.

Para cada perfil, será apresentado um diagrama de casos de uso focado nas suas
interações exclusivas, seguido imediatamente pela especificação técnica em tabela
dos respetivos Casos de Uso, onde se detalham os fluxos normais, alternativos e
de exceção. Inicia-se esta decomposição pela camada base de governança e
estratégia do clube: o subsistema do Diretor.

#figure(
  image("diagramas/diagramausecases1.png"),
  caption: [Diagrama de Casos de Uso do Diretor]
)

A figura acima detalha o subsistema de Gestão Administrativa, operado
exclusivamente pelo perfil de Diretor. Este diagrama ilustra as
responsabilidades nucleares de governança da plataforma, garantindo o controlo
de acessos e a visão estratégica do clube. Além do acesso padrão ao sistema
(Autenticação), o Diretor interage com duas áreas vitais: a consulta de
Dashboards para análise de performance e a gestão de contas de utilizadores.
Para garantir a flexibilidade e a segurança exigidas pelo modelo de acessos, o
caso de uso principal de gestão de contas desdobra-se em três fluxos de extensão
independentes: a criação de novos perfis, a edição de dados e a inativação de
acessos (_soft delete_). A especificação técnica destas interações encontra-se
detalhada nas tabelas seguintes.

// ----------------------------------------------------------------------
// UC01
// ----------------------------------------------------------------------

O caso de uso UC01a tem origem no RF02, que define a obrigatoriedade de
autenticação para acesso à plataforma. A pré-condição é `TRUE` porque o _login_
é a única operação acessível sem sessão iniciada — não existe qualquer restrição
prévia que impeça um utilizador de tentar autenticar-se. A pós-condição deriva
do RF02.2, que afirma que, em caso de sucesso, o sistema deve redirecionar o
utilizador para o _Dashboard_ correspondente ao seu perfil. O fluxo de exceção
tem origem no RF02.1, que exige que o sistema rejeite credenciais inválidas
sem revelar qual dos campos está errado, impedindo ataques de enumeração.

#casoDeUso(
  nome: "UC01a: Efetuar Autenticação (Login)",
  ator: "Utilizador (Diretor, Staff, Treinador)",
  desc: "O utilizador entra na sua conta para aceder aos módulos da plataforma.",
  pre: "TRUE",
  pos: "A sessão do utilizador é iniciada com sucesso e é redirecionado para o Dashboard do seu perfil.",
  normal: [
    1. Utilizador acede à página de Login.
    2. Utilizador introduz E-mail e Palavra-passe e submete.
    3. Sistema valida credenciais e perfil.
    4. Sistema inicia sessão e redireciona para o Dashboard.
  ],
  excecoes: (
    (
      "1",
      [[Credenciais inválidas] (passo 3) \
       *3.1.* O sistema não reconhece o e-mail ou a palavra-passe. \
       *3.2.* O sistema exibe mensagem de erro genérica e impede o acesso.]
    ),
  ),
  maqueta: "Página de Autenticação"
)

O caso de uso UC01b complementa o anterior e tem origem no RNF02, que exige
que os dados do clube estejam protegidos de acessos não autorizados. A
pré-condição deriva da natureza da operação — só é possível terminar uma sessão
que exista. A pós-condição garante que o token de sessão é destruído, impedindo
a reutilização da sessão após o _logout_.

#casoDeUso(
  nome: "UC01b: Efetuar Autenticação (Logout)",
  ator: "Utilizador (Diretor, Staff, Treinador)",
  desc: "O utilizador sai da sua conta para terminar a sessão na plataforma.",
  pre: "O utilizador tem a sessão iniciada.",
  pos: "A sessão do utilizador é terminada e o token de acesso é invalidado.",
  normal: [
    1. Utilizador aciona a opção de terminar sessão.
    2. O sistema destrói a sessão atual e redireciona para a página de Login.
  ],
  maqueta: "Página de Autenticação"
)

// ----------------------------------------------------------------------
// UC02
// ----------------------------------------------------------------------

O caso de uso UC02 tem origem no RF01, que confere à Direção autonomia total
sobre a gestão de acessos à plataforma. A pré-condição — sessão iniciada como
Diretor — deriva do requisito de utilizador do RF01, que reserva esta operação
exclusivamente ao perfil de Direção. A pós-condição reflete o RF01.2 e RF01.4,
que definem o resultado esperado tanto na criação como na desativação de contas.
O fluxo de exceção tem origem no RF01.3, que proíbe a existência de contas com
e-mails duplicados no sistema.

#casoDeUso(
  nome: "UC02: Gerir Contas de Utilizadores",
  ator: "Diretor",
  desc: "Permite criar, editar e desativar os perfis de acesso do Staff e Treinadores.",
  pre: "O utilizador tem sessão iniciada como Diretor.",
  pos: "Os dados ou o estado do funcionário são atualizados na base de dados.",
  normal: [
    1. Diretor acede à "Gestão de Utilizadores" e seleciona "Novo Utilizador".
    2. Diretor preenche Nome, E-mail e Perfil.
    3. Sistema valida dados e ausência de duplicação de e-mail.
    4. Sistema cria a conta com palavra-passe temporária e estado "Ativo".
  ],
  alternativos: (
    (
      "1",
      [[Editar/Desativar Utilizador] (passo 1) \
       *1.1.* O Diretor seleciona um utilizador existente na lista. \
       *1.2.* O Diretor edita os dados ou altera o estado para "Inativo". \
       *1.3.* O sistema guarda as alterações com sucesso.]
    ),
  ),
  excecoes: (
    (
      "1",
      [[E-mail já registado] (passo 3) \
       *3.1.* O sistema deteta que o e-mail já pertence a outra conta. \
       *3.2.* O sistema aborta a criação e alerta o Diretor.]
    ),
  ),
  maqueta: "Painel de Administração"
)

// ----------------------------------------------------------------------
// UC03
// ----------------------------------------------------------------------

O caso de uso UC03 tem origem nos RF11 e RF12 que definem os relatórios
financeiro e de performance que a Direção e o Staff Administrativo devem
conseguir consultar. A pré-condição reflete que ambos os perfis têm acesso
aos indicadores operacionais do _dashboard_, com o Diretor a dispor adicionalmente
de vistas de gestão estratégica (performance e assiduidade por escalão). A
pós-condição reflete o resultado esperado pelos dois requisitos: a apresentação
dos indicadores calculados em tempo real. O fluxo de exceção aborda o cenário
de ausência de dados, que ocorre quando ainda não existem registos no sistema.

#casoDeUso(
  nome: "UC03: Consultar Dashboards de Gestão",
  ator: "Diretor ou Staff Administrativo",
  desc: "Visão sobre a saúde financeira e operacional do clube; o Diretor acede adicionalmente a dados de performance e assiduidade.",
  pre: "O utilizador tem sessão iniciada como Diretor ou como Staff Administrativo.",
  pos: "O sistema apresenta os indicadores financeiros e operacionais calculados.",
  normal: [
    1. Utilizador acede ao menu "Dashboards".
    2. Sistema calcula totais de quotas pagas e pendentes.
    3. Sistema apresenta os KPIs financeiros ao utilizador.
    4. Se o utilizador for Diretor, o sistema calcula e apresenta adicionalmente as percentagens de assiduidade dos jogadores por escalão e o relatório de performance.
  ],
  alternativos: (),
  excecoes: (
    (
      "1",
      [[Falta de Dados] (passo 2) \
       *2.1.* O sistema deteta que ainda não existem registos no sistema. \
       *2.2.* O sistema exibe os gráficos a zero com a indicação
       "Sem dados suficientes".]
    ),
  ),
  maqueta: "Dashboard Estratégico"
)

A figura seguinte detalha as interações do Staff Administrativo, o perfil
responsável por assegurar o regular funcionamento burocrático e financeiro do
Clube BelaVida. Para manter a estrita coerência com a arquitetura macro do
sistema, este diagrama encontra-se organizado em dois pacotes lógicos: a Gestão
Operacional, focada no capital humano através da gestão contínua de fichas
e inativação (_soft delete_) de atletas; e a Gestão
Financeira, dedicada à sustentabilidade do clube através do registo de pagamentos
e notificação proativa de quotas em atraso. O acesso seguro à plataforma é
assegurado pelo caso de uso transversal de Autenticação. As especificações
técnicas que detalham os fluxos normais e de exceção destas operações
encontram-se descritas nas tabelas subsequentes.

#figure(
  image("diagramas/usecase_staff_administrativo.png"),
  caption: [Diagrama de Casos de Uso do Staff Administrativo]
)

// ----------------------------------------------------------------------
// UC04
// ----------------------------------------------------------------------

O caso de uso UC04 tem origem nos RF03 e RF04, que definem o registo e a edição
de dados de atletas. A pré-condição deriva do requisito de utilizador de ambos os
RF, que atribuem esta responsabilidade ao Staff Administrativo. A pós-condição
reflete o RF03.3, que exige que o atleta fique imediatamente visível com estado
"Ativo" após gravação. O primeiro fluxo de exceção tem origem no RF03.2, que
proíbe o registo de NIFs duplicados para preservar a integridade fiscal dos dados.
O segundo fluxo de exceção reflete a regra de negócio que torna o escalão um
campo obrigatório — sem esta associação, a filtragem automática de atletas por
categoria não funciona.

#casoDeUso(
  nome: "UC04: Gerir Ficha de Atleta",
  ator: "Staff Administrativo",
  desc: "Inclui o registo, a consulta e a edição de dados pessoais, médicos
  e de escalão dos atletas.",
  pre: "O utilizador tem sessão iniciada como Staff.",
  pos: "A ficha do atleta é gravada ou atualizada no sistema com estado 'Ativo'.",
  normal: [
    1. Staff acede à secção de Atletas e seleciona "Novo Registo".
    2. Staff insere os dados demográficos, médicos, NIF e seleciona o escalão
       a que o atleta pertence.
    3. Sistema valida formato dos campos, exclusividade do NIF e presença do
       escalão.
    4. Sistema cria o atleta com estado "Ativo" associado ao escalão selecionado.
  ],
  alternativos: (
    (
      "1",
      [[Editar Atleta Existente] (passo 1) \
       *1.1.* O Staff pesquisa e seleciona um atleta já registado. \
       *1.2.* O Staff altera os contactos de emergência, dados médicos ou escalão. \
       *1.3.* O sistema valida e guarda as alterações na ficha existente.]
    ),
  ),
  excecoes: (
    (
      "1",
      [[NIF Duplicado] (passo 3) \
       *3.1.* O sistema encontra o NIF na base de dados. \
       *3.2.* O sistema bloqueia a gravação para evitar duplicação fiscal.]
    ),
    (
      "2",
      [[Escalão não selecionado] (passo 3) \
       *3.1.* O campo de escalão foi deixado em branco. \
       *3.2.* O sistema bloqueia a gravação e informa o Staff da obrigatoriedade
       do campo.]
    ),
  ),
  maqueta: "Ficha de Atleta"
)

// ----------------------------------------------------------------------
// UC05
// ----------------------------------------------------------------------

O caso de uso UC05 tem origem no RF05, que define o mecanismo de _Soft Delete_
para a saída de atletas do clube. A pré-condição — atleta com estado "Ativo" —
deriva do próprio requisito, que só faz sentido sobre atletas que ainda integram
as operações do clube. A pós-condição reflete os RF05.2 e RF05.3: o atleta
desaparece das listas operacionais mas o seu histórico financeiro e desportivo
é preservado. O fluxo de exceção garante que a operação irreversível não é
executada por acidente — a confirmação explícita foi identificada durante a
simulação de entrevista com o Staff como necessidade crítica.

#casoDeUso(
  nome: "UC05: Desativar Atleta (Soft Delete)",
  ator: "Staff Administrativo",
  desc: "Processo de remover um atleta das operações diárias sem apagar o
  seu histórico financeiro e desportivo.",
  pre: "O atleta selecionado encontra-se com o estado 'Ativo'.",
  pos: "O estado do atleta transita para 'Inativo'; o histórico é preservado nos relatórios.",
  normal: [
    1. Staff seleciona o atleta na lista geral.
    2. Staff aciona a opção "Desativar Atleta".
    3. Sistema solicita confirmação da ação.
    4. Staff confirma a intenção.
    5. Sistema altera o estado para "Inativo" e oculta o atleta das vistas
       principais, incluindo as listas de presenças e convocatórias do seu
       escalão.
  ],
  alternativos: (),
  excecoes: (
    (
      "1",
      [[Cancelamento da Operação] (passo 4) \
       *4.1.* O Staff cancela no pedido de confirmação. \
       *4.2.* O sistema aborta a inativação e mantém o atleta como "Ativo".]
    ),
  ),
  maqueta: "Listagem de Atletas"
)

// ----------------------------------------------------------------------
// UC06
// ----------------------------------------------------------------------

O caso de uso UC06 tem origem no RF06, que define o controlo de mensalidades
como funcionalidade central do sistema financeiro. A pré-condição — existência
de uma quota no estado "Pendente" — deriva da natureza da operação: não faz
sentido registar um pagamento sobre uma quota já liquidada. A pós-condição
reflete o RF06.2, que exige o registo da data de pagamento e a transição do
estado. O pagamento é sempre registado individualmente por quota, um fluxo direto e
sem ambiguidades que reflete a operação mais comum no dia-a-dia do Staff.

#casoDeUso(
  nome: "UC06: Registar Pagamento de Quotas",
  ator: "Staff Administrativo",
  desc: "Atualizar o estado das mensalidades dos atletas após cobrança.",
  pre: "Existe uma quota no estado 'Pendente' ou 'Atraso'.",
  pos: "A quota transita para o estado 'Paga' com a data de pagamento registada.",
  normal: [
    1. Staff acede à área financeira do atleta.
    2. Staff seleciona o mês pendente.
    3. Staff aciona a confirmação do pagamento.
    4. Sistema atualiza a base de dados.
    5. Sistema regista a data de pagamento e envia o recibo por e-mail ao atleta.
  ],
  alternativos: (),
  excecoes: (),
  maqueta: "Gestão Financeira Individual"
)

// ----------------------------------------------------------------------
// UC07
// ----------------------------------------------------------------------

O caso de uso UC07 tem origem no RF06.3, que define a capacidade de notificar
atletas com pagamentos em atraso. A pré-condição deriva diretamente do requisito
— não é possível notificar incumprimentos se não existirem quotas pendentes. A
pós-condição reflete o RF06.3, que exige o registo da data de notificação para
que o Staff possa saber quando foi o último contacto com cada atleta. O fluxo
de exceção aborda a falha do serviço SMTP externo, identificada como limitação
conhecida do sistema na avaliação de qualidade (ISO/IEC 25010 — Reliability).

#casoDeUso(
  nome: "UC07: Notificar Incumprimento de Quotas",
  ator: "Staff Administrativo",
  desc: "Envio do e-mail automático para os atletas com mensalidades pendentes.",
  pre: "Existem atletas com quotas no estado 'Pendente' ou 'Atraso'.",
  pos: "Os e-mails de cobrança são enviados e a data de notificação é registada.",
  normal: [
    1. Staff acede à lista de devedores.
    2. Staff seleciona os atletas a notificar.
    3. Staff aciona o envio da notificação de cobrança.
    4. Sistema processa a fila de envio via SMTP.
    5. Sistema envia o e-mail padronizado e regista a data da notificação.
  ],
  alternativos: (),
  excecoes: (
    (
      "1",
      [[Falha no Serviço de E-mail] (passo 5) \
       *5.1.* O servidor SMTP não responde. \
       *5.2.* O sistema alerta o Staff que os e-mails não puderam ser enviados
       no momento.]
    ),
  ),
  maqueta: "Painel de Devedores"
)

A figura seguinte ilustra as interações exclusivas do Treinador, o interveniente
central do subsistema de Gestão Desportiva. Este perfil é responsável por
transpor o planeamento técnico do campo para a plataforma digital, executando
tarefas diárias como o agendamento de eventos por escalão, o registo contínuo
de presenças e o registo de resultados de jogos. O diagrama destaca uma relação
de dependência estrita através de uma associação `<<Include>>` entre a elaboração
de convocatórias e o registo de assiduidade. Esta notação técnica indica que o
processo de convocar atletas obriga sempre à consulta e integração prévia das
métricas de presença do escalão correspondente, garantindo arquiteturalmente que
as escolhas técnicas do clube são baseadas em dados meritocráticos reais. O
caso de uso UC12 (Registar Resultado de Jogo) completa o conjunto, permitindo ao
Treinador registar o resultado final após cada jogo disputado.

#figure(
  image("diagramas/use_case_treinador.png"),
  caption: [Diagrama de Casos de Uso do Treinador]
)

// ----------------------------------------------------------------------
// UC08
// ----------------------------------------------------------------------

O caso de uso UC08 tem origem no RF07, que define a calendarização de eventos
desportivos como responsabilidade do Treinador. A pré-condição deriva do
requisito de utilizador do RF07, que reserva esta operação ao perfil de Treinador.
A pós-condição reflete o RF07.1, que exige que o evento fique associado ao
escalão correto para garantir a filtragem automática de atletas nas operações
subsequentes. O primeiro fluxo de exceção tem origem na regra de negócio que
impede a criação de eventos no passado — registar um treino retroativamente
inviabilizaria o registo correto de presenças. O fluxo alternativo de recorrência
foi identificado na simulação com o Treinador como necessidade crítica para
planear os treinos com antecedência sem ter de criar cada um individualmente.

#casoDeUso(
  nome: "UC08: Agendar Evento Desportivo",
  ator: "Treinador",
  desc: "Criação de Treinos (com opção de recorrência semanal) e Jogos Oficiais,
  associados a um escalão específico.",
  pre: "O utilizador tem sessão iniciada como Treinador.",
  pos: "O evento é gravado no calendário desportivo associado ao escalão.",
  normal: [
    1. Treinador seleciona a opção para criar um novo evento.
    2. Treinador seleciona o Tipo (Treino ou Jogo), preenche Data, Hora e Local,
       e seleciona o Escalão.
    3. Sistema valida que a data é futura e que o escalão foi selecionado.
    4. Sistema adiciona o evento ao calendário associado ao escalão.
  ],
  alternativos: (
    (
      "1",
      [[Treino Recorrente] (passo 2) \
       *2.1.* O Treinador seleciona "Treino" e ativa a recorrência semanal. \
       *2.2.* O sistema cria de forma automática as ocorrências em lote para
       as 4 semanas seguintes, todas associadas ao mesmo escalão.]
    ),
  ),
  excecoes: (
    (
      "1",
      [[Data Inconsistente] (passo 3) \
       *3.1.* O Treinador escolhe uma data no passado. \
       *3.2.* O sistema impede a gravação até que o campo seja corrigido.]
    ),
    (
      "2",
      [[Escalão não selecionado] (passo 3) \
       *3.1.* O campo de escalão foi deixado em branco. \
       *3.2.* O sistema bloqueia a gravação e informa o Treinador da
       obrigatoriedade do campo.]
    ),
  ),
  maqueta: "Calendário Desportivo"
)

// ----------------------------------------------------------------------
// UC09
// ----------------------------------------------------------------------

O caso de uso UC09 tem origem no RF08, que define o registo de assiduidade como
responsabilidade do Treinador após cada sessão de treino. A pré-condição —
treino já ocorreu — é crítica: registar presenças num treino futuro seria
operacionalmente incoerente e comprometeria a integridade do histórico de
assiduidade. Esta restrição foi identificada durante a análise dos requisitos e
está coberta pelo teste de integração `registarEmLote_eventoFuturo_400`. A
pós-condição reflete o RF08.3, que exige que os dados gravados alimentem
automaticamente os cálculos de assiduidade usados nas convocatórias.

#casoDeUso(
  nome: "UC09: Registar Assiduidade",
  ator: "Treinador",
  desc: "Marcação de presenças/faltas na lista de atletas ativos do escalão
  associado ao treino.",
  pre: "O utilizador tem sessão iniciada como Treinador e o treino já ocorreu.",
  pos: "O histórico de assiduidade dos atletas do escalão é atualizado.",
  normal: [
    1. Treinador acede ao detalhe do treino no calendário.
    2. Sistema lista apenas os atletas ativos pertencentes ao escalão associado
       ao treino.
    3. Treinador marca "Presente" ou "Faltou" para cada atleta.
    4. Treinador submete a folha de presenças.
    5. Sistema grava os dados no histórico individual de cada atleta.
  ],
  alternativos: (
    (
      "1",
      [[Marcação em Massa] (passo 3) \
       *3.1.* O Treinador aciona "Marcar todos Presentes" e ajusta apenas as
       faltas individualmente.]
    ),
  ),
  excecoes: (
    (
      "1",
      [[Treino Futuro] (passo 1) \
       *1.1.* O treino ainda não ocorreu. \
       *1.2.* O sistema bloqueia o registo de chamada.]
    ),
  ),
  maqueta: "Folha de Presenças"
)

// ----------------------------------------------------------------------
// UC10
// ----------------------------------------------------------------------

O caso de uso UC10 tem origem no RF09, que define a elaboração de convocatórias
como a funcionalidade desportiva mais crítica do sistema. A pré-condição —
existência de um jogo agendado com escalão associado — garante que a convocatória
está sempre contextualizada. A pós-condição reflete o RF09.3, que exige que a
lista de convocados fique gravada e associada ao jogo. O limite de 14 atletas
no fluxo de exceção tem origem no regulamento oficial do voleibol e na
necessidade operacional identificada pelo Treinador na simulação de entrevista.
A relação `<<Include>>` com UC09 garante que as métricas de assiduidade estão
sempre disponíveis para fundamentar as decisões técnicas.

#casoDeUso(
  nome: "UC10: Elaborar Convocatória",
  ator: "Treinador",
  desc: "Seleção dos atletas para um jogo oficial, com base nos dados de
  assiduidade do escalão correspondente.",
  pre: "Existe um evento do tipo 'Jogo Oficial' agendado com um escalão associado.",
  pos: "A lista dos convocados é gravada na base de dados e associada ao jogo.",
  normal: [
    1. Treinador acede à página do Jogo Oficial.
    2. Sistema exibe apenas os atletas ativos do escalão associado ao jogo,
       com as respetivas faltas semanais.
    3. Treinador seleciona até 14 atletas.
    4. Treinador submete a convocatória.
    5. Sistema valida a contagem e guarda a lista.
  ],
  alternativos: (
    (
      "1",
      [[Equipa Incompleta] (passo 5) \
       *5.1.* O Treinador seleciona menos de 14 jogadores e submete com
       justificação de lesões ou ausências. \
       *5.2.* O sistema aceita a gravação excecional.]
    ),
  ),
  excecoes: (
    (
      "1",
      [[Número Incorreto de Atletas] (passo 5) \
       *5.1.* O Treinador seleciona 15 ou mais atletas. \
       *5.2.* O sistema rejeita a submissão e pede correção da lista.]
    ),
  ),
  maqueta: "Página de Convocatória"
)

// ----------------------------------------------------------------------
// UC11
// ----------------------------------------------------------------------

O caso de uso UC11 tem origem no RF10, que define a notificação dos atletas
convocados como extensão natural do processo de convocatória. A pré-condição —
convocatória fechada e gravada — garante que os e-mails só são enviados após
a lista estar definitivamente confirmada, evitando notificações prematuras se
o Treinador ainda alterar a convocatória. A pós-condição reflete o RF10.2,
que exige o registo do estado de notificação de cada atleta. O fluxo de exceção
tem origem na limitação conhecida do canal SMTP, documentada no ADR04.

#casoDeUso(
  nome: "UC11: Notificar Seleção para Jogo",
  ator: "Treinador",
  desc: "Envio do e-mail automático com os detalhes do jogo para os atletas
  convocados.",
  pre: "A convocatória do jogo (UC10) encontra-se fechada e gravada.",
  pos: "Os e-mails de convocação são enviados e o estado 'notificado' é registado para cada atleta.",
  normal: [
    1. Treinador visualiza a convocatória fechada e aciona a notificação da
       equipa.
    2. Sistema recupera a lista de e-mails dos atletas convocados.
    3. Sistema compõe a mensagem com Data, Hora, Local do jogo e nome do
       escalão.
    4. Sistema processa o envio dos e-mails via SMTP.
    5. Sistema regista o estado "notificado" para cada atleta convocado.
  ],
  alternativos: (),
  excecoes: (
    (
      "1",
      [[Erro de Comunicação SMTP] (passo 4) \
       *4.1.* O serviço de e-mail falha a entrega. \
       *4.2.* O sistema avisa o Treinador que a notificação falhou e permite
       tentar de novo.]
    ),
  ),
  maqueta: "Painel de Ações do Jogo"
)

// ----------------------------------------------------------------------
// UC12
// ----------------------------------------------------------------------

O caso de uso UC12 tem origem no RF13, que define o registo do resultado oficial
de um jogo como responsabilidade do Treinador. Este requisito foi identificado
durante a modelação do domínio — a classe `Jogo` incluía o método
`registarResultado()` desde o diagrama de classes —, mas não tinha sido capturado
formalmente na fase de elicitação inicial. A pré-condição exige que o jogo já
tenha decorrido, garantindo que apenas resultados reais são registados. A
pós-condição reflete o RF13.3, que impede a duplicação de resultados para o
mesmo jogo.

#casoDeUso(
  nome: "UC12: Registar Resultado de Jogo",
  ator: "Treinador",
  desc: "Registo do resultado final e do detalhe de sets de um jogo oficial disputado.",
  pre: "Existe um evento do tipo 'Jogo Oficial' passado sem resultado registado.",
  pos: "O resultado fica gravado e associado ao jogo; impede-se nova submissão para o mesmo evento.",
  normal: [
    1. Treinador acede à página do Jogo Oficial já decorrido.
    2. Treinador preenche os sets ganhos pela BelaVida e pelo adversário.
    3. Sistema valida que o total de sets é consistente com as regras do voleibol.
    4. Sistema grava o resultado e associa-o ao jogo de forma exclusiva.
  ],
  alternativos: (),
  excecoes: (
    (
      "1",
      [[Resultado já registado] (passo 1) \
       *1.1.* O jogo já tem um resultado associado. \
       *1.2.* O sistema bloqueia a submissão e informa o Treinador.]
    ),
    (
      "2",
      [[Sets inválidos] (passo 3) \
       *3.1.* O número de sets é inconsistente com o regulamento do voleibol. \
       *3.2.* O sistema rejeita a gravação e pede correção.]
    ),
  ),
  maqueta: "Painel de Ações do Jogo"
)

=== Diagramas de Estado

Os diagramas de estado complementam a modelação comportamental ao documentar
formalmente o ciclo de vida das entidades com estados mutáveis ao longo do tempo.
Ao contrário dos diagramas de atividade — que descrevem fluxos de processos — os
diagramas de estado centram-se numa única entidade e nas transições que alteram o
seu estado interno, identificando claramente quem as desencadeia e em que condições.

Para o sistema do Clube BelaVida, identificaram-se duas entidades com ciclos de vida
relevantes: a `Quota` e o `Atleta`. Ambas partilham o princípio do _soft delete_,
mas com complexidades distintas — a `Quota` tem três estados e transições automáticas
pelo _scheduler_, enquanto o `Atleta` tem um ciclo mais simples mas com impacto
direto em todas as operações diárias do sistema.

#prompt-box[
  O sistema tem entidades com estados mutáveis. Identifica quais as entidades do
  BelaVida que justificam um diagrama de estados e gera o código PlantUML para
  cada uma, distinguindo transições manuais (pelo utilizador) de transições
  automáticas (pelo sistema).

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial pedia apenas os diagramas sem distinguir
  a origem das transições. O modelo identificou as duas entidades relevantes mas
  gerou inicialmente um diagrama de estados da `Quota` com apenas dois estados
  (`PENDENTE` e `PAGA`), omitindo o estado `ATRASO` que tinha sido adicionado
  durante a Fase 3. Foi necessário refinamento explícito: _"a Quota tem um terceiro
  estado `ATRASO` transitado automaticamente pelo QuotaScheduler no primeiro dia
  de cada mês — inclui-o no diagrama e distingue visualmente as transições manuais
  das automáticas"_. A instrução de distinguir visualmente os dois tipos de
  transição foi o que tornou os diagramas úteis como documentação — sem ela, o
  modelo gerava todas as transições com o mesmo estilo.]
]

==== Ciclo de Vida de uma Quota

O diagrama seguinte formaliza o ciclo de vida de uma quota, incluindo a transição
automática para o estado `atraso` implementada durante a Fase 3. Esta transição
não estava no modelo inicial — foi identificada durante o desenvolvimento ao
perceber que o _dashboard_ do Diretor não conseguia distinguir uma quota do mês
atual de uma em atraso há vários meses.

#figure(
  image("diagramas/DE_Quota.png", width: 95%),
  caption: [Diagrama de estados — Ciclo de vida de uma Quota]
)

O diagrama evidencia a separação entre ações manuais (realizadas pelo Staff) e
ações automáticas (desencadeadas pelo `QuotaScheduler`). A transição
`PENDENTE → ATRASO` ocorre automaticamente no primeiro dia de cada mês para
todas as quotas pendentes de períodos anteriores, antes da criação das novas
quotas do mês atual — a ordem destas operações no _scheduler_ é deliberada e
crítica para evitar ambiguidade temporal.

==== Ciclo de Vida de um Atleta

O diagrama seguinte documenta o _soft delete_ dos atletas, uma decisão arquitetural
central do sistema. A transição `ATIVO → INATIVO` é irreversível por design — não
existe operação de reativação — garantindo que o histórico financeiro e desportivo
associado a um atleta que abandona o clube é sempre preservado, incluindo quotas
em atraso que continuam visíveis nos relatórios da Direção.

#figure(
  image("diagramas/DE_Atleta.png", width: 65%),
  caption: [Diagrama de estados — Ciclo de vida de um Atleta]
)

O diagrama torna explícito o que cada estado significa em termos operacionais:
um atleta `ATIVO` aparece em todas as listas de presenças, convocatórias e
cobranças; um atleta `INATIVO` desaparece dessas listas mas mantém-se visível
nos relatórios históricos da Direção. Esta distinção é implementada no
`AtletaService` através do método `listarAtivos()` (que filtra `ativo = true`)
e está coberta pelo teste unitário `desativar_atletaAtivo_ficaInativo()`.

= Arquitetura e Design do Software utilizando LLM



== Registo de Decisão Arquitetural (ADR 01): Padrão Arquitetural Global

O sistema de gestão do Clube BelaVida precisa de servir três perfis de utilizadores (Direção, Staff e Treinador) com necessidades operacionais bastante distintas, desde a consulta de dashboards complexos até ao registo rápido de assiduidades em contexto de treino. O desafio arquitetural consistiu em desenhar uma solução que garantisse uma navegação fluida e moderna, mantendo os custos de manutenção adequados à realidade financeira de um clube local. 

Durante a fase de conceção, ponderámos três abordagens estruturais. A primeira opção analisada foi o *Monólito Tradicional (MVC)*, onde a interface gráfica, as regras de negócio e a comunicação com a base de dados estão fortemente acopladas no mesmo projeto. Embora seja a via mais simples e económica em termos de alojamento, foi descartada. A renderização do lado do servidor obriga ao recarregamento constante dos ecrãs a cada interação, o que prejudicaria gravemente a experiência de uso (UX) e inviabilizaria o reaproveitamento direto do código caso o clube pretenda lançar uma aplicação móvel no futuro.

No extremo oposto, avaliámos a transição para uma *Arquitetura de Microserviços*, que fragmentaria o sistema em pequenos módulos totalmente independentes (como um serviço exclusivo para quotas e outro para gestão de atletas). Apesar de oferecer uma escalabilidade e tolerância a falhas ímpares, concluímos que representaria um caso claro de _overengineering_. Para um cenário de dimensão local e com tráfego previsível, a complexidade de configuração de redes e os custos operacionais envolvidos seriam injustificáveis.

A terceira via ponderada assentou no padrão *Cliente-Servidor Desacoplado (SPA + API REST)*, que promove uma separação total entre a apresentação visual e o processamento de dados. Nesta abordagem, a interface corre no navegador do utilizador como uma _Single Page Application_ (SPA), solicitando dados ao servidor de forma invisível e assíncrona.



#table(
  columns: 3,
  inset: 10pt,
  fill: (_, row) => if calc.odd(row) { luma(240) } else { white },
  table.header(
    [*Modelo Arquitetural*],
    [*Vantagens*],
    [*Desvantagens*],
  ),

  [Monólito Tradicional (MVC)],
  [• Simples de implementar \
   • Custos de alojamento baixos],
  [• Recarregamento constante prejudica a UX \
   • Difícil reutilização para app móvel],

  [Microserviços],
  [• Alta escalabilidade \
   • Tolerância a falhas elevada],
  [• Overengineering para cenário local \
   • Alta complexidade de manutenção],

  [Cliente-Servidor Desacoplado \ (SPA + API REST)],
  [• Navegação contínua \
   • Backend pronto para app móvel \
   • Equilíbrio complexidade/fluidez],
  [• Frontend e backend separados \
   • Dependência de comunicação via API],
)


=== Decisão e Justificação

A decisão final recaiu sobre a adoção do modelo *Cliente-Servidor Desacoplado (SPA + API REST)*. Esta arquitetura revelou-se o ponto de equilíbrio ideal para o projeto: elimina as barreiras de fluidez visual típicas do monólito, oferecendo uma experiência de navegação contínua semelhante a uma aplicação nativa, sem incorrer na complexidade desmedida dos microserviços. Fundamentalmente, esta escolha cumpre em pleno o requisito letivo de especificação de uma API e assegura a escalabilidade futura do sistema, garantindo que o _backend_ construído estará imediatamente pronto a servir uma eventual App móvel do clube.


#prompt-box[
  Escreve um texto claro e simples onde abordes as opções arquiteturais que consideras adequadas para o sistema BelaVida tendo em conta o conhecimento do projeto, explica as vantagens e
  desvantagens de cada uma. Com base
  nesse texto, cria também uma tabela comparativa em Typst que resuma as
  vantagens e desvantagens de cada opção. No final, discute comigo qual seria a melhor opção e porquê.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A interação com o modelo decorreu em duas fases.
  Numa primeira fase, foi pedido ao modelo que listasse os padrões
  arquiteturais com vantagens e desvantagens para um sistema com as
  características do BelaVida, sem impor nenhuma escolha. O modelo
  apresentou as três opções e a equipa optou pelo padrão
  Cliente-Servidor Desacoplado. Numa segunda fase, o _prompt_ foi
  refinado para produzir o texto corrido e a tabela comparativa já
  com a decisão tomada. As principais melhorias introduzidas entre
  as duas fases foram:
  - *Ancoragem ao contexto real:* O _prompt_ inicial gerava descrições
    genéricas de cada padrão sem os contextualizar na realidade do
    BelaVida. A reformulação para "adequadas para o sistema BelaVida"
    forçou o modelo a justificar cada opção à luz das restrições reais
    do projeto: dimensão local, três utilizadores, orçamento limitado.
  - *Descarte fundamentado:* Sem orientação explícita, o modelo
    apresentava os três padrões de forma neutra. A instrução de indicar
    "qual seria a melhor opção e porquê" obrigou à inclusão de uma conclusão
    argumentada, tornando o texto útil como registo de decisão e não
    apenas como descrição académica.]
]

== Registo de Decisão Arquitetural (ADR 02): Delegação de Autenticação ao Supabase Auth

O sistema necessita de controlar o acesso de três perfis de utilizadores distintos
(Diretor, Staff e Treinador), o que implica uma solução de autenticação segura e
fiável. O desafio consistiu em decidir como gerir credenciais, sessões e tokens
de acesso sem incorrer numa implementação desnecessariamente complexa para a
escala do projeto.

Foram consideradas duas abordagens. A primeira — *autenticação própria no backend
Spring Boot* — consistiria em armazenar _hashes_ de palavras-passe na base de dados,
emitir tokens JWT assinados pelo próprio backend e gerir a renovação de sessões.
Embora totalmente controlada pela equipa, esta abordagem exigiria implementar
mecanismos de segurança críticos (hashing seguro, rotação de tokens, proteção contra
ataques de força bruta) que, se mal implementados, comprometem a segurança de toda
a plataforma. A segunda — *delegação ao Supabase Auth* — consistiria em usar o
sistema de autenticação integrado na plataforma Supabase, já adotada para a base
de dados, aproveitando a infraestrutura existente e eliminando a necessidade de
gerir credenciais na aplicação.

=== Decisão e Justificação

A decisão recaiu sobre a *delegação ao Supabase Auth*. Para um sistema de uso
interno com apenas três utilizadores, implementar autenticação própria constituiria
_overengineering_ com risco de segurança real. O Supabase Auth oferece uma autenticação
robusta, renovação automática de tokens e integração nativa com a base de dados
PostgreSQL já utilizada, sem custos adicionais para o volume do projeto.

=== Consequências

Esta decisão simplificou o _backend_ e, durante a implementação, revelou que a
verificação criptográfica da assinatura era mais acessível do que o previsto na
fase de _design_. Os tokens JWT do Supabase são assinados com chave EC
(ECDSA P-256); o _endpoint_ JWKS do Supabase
(`/auth/v1/.well-known/jwks.json`) é público e não exige o _header_ `apikey`.
O `JwtAuthFilter` acede a este _endpoint_ no arranque da aplicação, reconstrói
a `ECPublicKey` a partir das coordenadas `x` e `y` da chave, e usa JJWT 0.12.6
com `Jwts.parser().verifyWith(PublicKey)` para verificar criptograficamente cada
token recebido. Se o Supabase não estiver disponível no arranque, o filtro entra
em modo permissivo com aviso de _log_ — degradação elegante sem quebrar a
aplicação.

#prompt-box[
  O sistema usa Supabase para a base de dados. Faz sentido usar também o Supabase
  Auth para autenticação, ou devo implementar autenticação própria no Spring Boot?
  Compara as duas abordagens para um sistema interno com apenas 3 utilizadores.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial perguntava apenas "como implementar
  autenticação JWT no Spring Boot", assumindo que a solução seria sempre própria.
  A reformulação para comparar explicitamente as duas abordagens levou o modelo a
  contextualizar a decisão na escala real do projeto, um sistema interno com
  três utilizadores, e a identificar a delegação ao Supabase como a opção mais
  adequada. A consequência não antecipada (a necessidade de verificar a assinatura
  JWT) foi identificada durante a implementação; ao contrário do previsto no
  _design_, o _endpoint_ JWKS do Supabase é público e não exige autenticação —
  o que permitiu implementar a verificação criptográfica sem a cadeia de
  dependências inicialmente temida.]
]


== Registo de Decisão Arquitetural (ADR 03): _Single Table Inheritance_ para a Entidade `Evento`

O  diagrama de classes define uma hierarquia de herança entre
a classe abstrata `Evento` e as suas subclasses `Treino` e `Jogo`. No modelo
relacional, esta herança pode ser implementada de três formas distintas, cada uma
com implicações diferentes para o desempenho e a complexidade das _queries_.

A *_Class Table Inheritance_* cria uma tabela por classe (`eventos`, `treinos`,
`jogos`), exigindo um `JOIN` sempre que se precisa de informação completa de um
evento. A *_Concrete Table Inheritance_* cria apenas as tabelas das subclasses
(`treinos` e `jogos`), eliminando os `JOINs` mas duplicando todos os atributos
comuns e impossibilitando _queries_ polimórficas sobre todos os eventos. A
*_Single Table Inheritance_* cria uma única tabela `eventos` com todos os
atributos e um campo discriminador `tipo` que identifica se o registo é um treino
ou um jogo — os campos exclusivos de cada subclasse ficam nulos quando não
aplicáveis.

=== Decisão e Justificação

A decisão recaiu sobre a *_Single Table Inheritance_*. Para o volume de dados
esperado num clube local, os campos nulos não representam um desperdício
significativo de espaço. Em contrapartida, esta abordagem elimina todos os `JOINs`
nas _queries_ mais frequentes do sistema — listar eventos de um escalão, filtrar
treinos para presenças, filtrar jogos para convocatórias — e simplifica
substancialmente o _backend_, onde uma única entidade JPA `Evento` com o campo
`tipo` substitui uma hierarquia de classes com relações entre tabelas.

=== Consequências

O campo `adversario` fica nulo para todos os registos do tipo `treino`. Esta
nulidade é semanticamente correta e está documentada no dicionário de dados.
A regra de negócio que impede a criação de convocatórias para treinos é validada
no `ConvocatoriaService` através da verificação do campo `tipo`, e está coberta
pelo teste unitário `registarEmLote_eventoNaoJogo_lancaExcecao`.

#prompt-box[
  O diagrama de classes tem uma classe abstrata `Evento` com subclasses `Treino`
  e `Jogo`. Como devo implementar esta herança no modelo relacional PostgreSQL?
  Compara as diferentes formas possiveis para este caso.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial pedia apenas "como mapear herança para
  SQL", sem especificar o contexto. O modelo gerou uma resposta académica que
  recomendava _Class Table Inheritance_ por ser "a mais normalizada". A reformulação
  para incluir "para este caso específico" forçou o modelo a considerar o volume
  de dados real (clube local, poucos registos) e a frequência das _queries_ mais
  comuns, o que inverteu a recomendação para _Single Table Inheritance_. A lição
  foi que decisões de modelação de dados dependem fortemente do contexto de uso
  e não de princípios absolutos.]
]


== Registo de Decisão Arquitetural (ADR 04): Notificações por E-mail via SMTP

O sistema necessita de notificar atletas em três situações: envio de convocatória
para jogo, aviso de quota pendente e envio de recibo de pagamento. Foi necessário
decidir o canal de comunicação e o mecanismo técnico de envio.

Foram consideradas duas alternativas. As *notificações por SMS* através de uma API
de terceiros (como Twilio ou AWS SNS) garantiriam maior probabilidade de leitura
imediata, adequada para convocatórias de última hora. Contudo, implicam custos
recorrentes por mensagem enviada — incompatíveis com o orçamento de uma associação
desportiva local que opera com recursos limitados. As *notificações por e-mail via
SMTP* (Simple Mail Transfer Protocol) não têm custo por mensagem, a integração com Spring Boot é nativa através
do `spring-boot-starter-mail`, e o envio via conta Gmail com _App Password_ é
configurável sem qualquer serviço pago.

=== Decisão e Justificação

A decisão recaiu sobre as *notificações por e-mail via SMTP com Gmail*. Para o
volume de envios esperado num clube local — algumas dezenas de e-mails por mês —
o Gmail SMTP é suficiente e gratuito. O custo recorrente de uma API de SMS seria
injustificável para este contexto, e os _stakeholders_ confirmaram na sessão de
validação que o e-mail é o canal já utilizado para comunicação com os atletas.

=== Consequências

A ausência de um mecanismo de _retry_ é a principal limitação desta decisão: se
o servidor SMTP não responder no momento do envio, a notificação é perdida
silenciosamente. Esta limitação está documentada na avaliação de qualidade
(ISO/IEC 25010 — Reliability) e identificada como risco a mitigar antes de
produção, através da adição de uma fila de reenvio com registo de falhas.

#prompt-box[
  O sistema precisa de notificar atletas para convocatórias e quotas em atraso.
  Devo usar SMS ou e-mail? Compara as duas opções tendo em conta que é um clube
  local com orçamento limitado e que a solução técnica usa Spring Boot.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial perguntava apenas qual seria a melhor forma de "enviar notificações", ao qual o modelo respondia automaticamente com a integração
  de uma API de SMS por ser "mais moderna". A reformulação para incluir o contexto
  orçamental do clube local inverteu imediatamente a recomendação para e-mail via
  SMTP. Esta iteração ilustra um padrão recorrente ao longo do projeto: sem contexto
  explícito de escala e recursos, o modelo tende a recomendar soluções
  empresariais desproporcionais para a dimensão real do problema.]
]

== Diagrama de Componentes

O Diagrama de Componentes ilustra a estrutura física do sistema do Clube BelaVida, refletindo a arquitetura Cliente-Servidor desacoplada e as interfaces (API) que foram decididas. O sistema está organizado em quatro blocos modulares:

1. *Aplicação Web (SPA - <<Frontend>>):* A interface com a qual os utilizadores (Direção, Staff e Treinadores) interagem. Funciona no navegador e garante uma navegação rápida e sem recarregamentos.
2. *Servidor Central (API REST - <<Backend>>):* O "motor" central do sistema. É aqui que residem todas as regras de negócio, validações de segurança e o processamento de dados. Expõe os seus serviços através de uma interface fornecida (API RESTful em JSON).
3. *Base de Dados (SGBD - <<Database>>):* O cofre de informação do clube, onde ficam guardados de forma persistente e segura os registos de atletas, quotas e calendários. Apenas o Servidor Central consome a interface deste componente.
4. *Serviço de E-mail (SMTP - ):* Um provedor externo de e-mails (ex: Gmail ou SendGrid) consumido pelo Servidor Central exclusivamente para disparar notificações automáticas, como avisos de quotas em atraso ou convocatórias para jogos.

As ligações entre as meias-luas (interfaces requeridas) e os _lollipops_ (interfaces fornecidas) demonstram o fluxo de comunicação restrito do sistema: o Frontend consome a API do Servidor, e o Servidor, por sua vez, orquestra a gravação na Base de Dados e o envio de mensagens pelo sistema externo, mantendo um baixo acoplamento.

A inclusão deste diagrama não é meramente ilustrativa, funcionando como a "planta física" do software antes de se iniciar a programação. Ter esta visão macro ajuda a compreender imediatamente as dependências do sistema, tornando claro, por exemplo, que a falha de um serviço externo não compromete a navegação na plataforma. Em termos de gestão, este mapeamento é crucial porque estabelece as fronteiras técnicas que permitem dividir o trabalho de desenvolvimento entre equipas e ajuda a quantificar as necessidades reais de infraestrutura e alojamento que o clube terá de garantir.

#prompt-box[
  Vamos considerar que o próximo passo é desenvolver um diagrama de componentes. Tendo em conta o que já desenvolvemos acho que o sistema tem 4 componentes o backend o frontend, a base de dados e o serviço de emails. Certifica que estes 4 componentes estão corretos e dá me um código em plantuml que ilustre o diagrama de componentes. Caso aches que falta algum componente diz me e explica o porquê.

  Por fim, faz um pequeno texto onde expliques cada um dos componentes e as ligações entre eles, como a lógica dos lollipops funciona no caso. Acrescenta também um pequeno parágrafo a explicar o porquê de termos escolhido fazer um diagrama de componentes.
]



#figure(
  image("diagramas/diagrama_componentes.png", width: 100%),
  caption: [Diagrama de Componentes do Sistema BelaVida]
)




== Diagrama de Atividades

Para ilustrar o comportamento dinâmico do sistema e o detalhe dos processos de negócio mais críticos do Clube BelaVida, foram desenvolvidos Diagramas de Atividade. Estes diagramas detalham  como as operações são executadas passo a passo. Utilizou-se a notação de _Swimlanes_ (Pistas) para separar explicitamente as ações humanas (interação do utilizador com o _Frontend_) das responsabilidades de processamento (lógica executada pelo _Backend_ e Base de Dados). 

#prompt-box[
  Começa por explicar a necessidade de haver diagramas de atividades num
  pequeno texto introdutório. Depois, faz-me um pequeno texto para os
  seguintes comportamentos que eu achei importantes no sistema: registar um
  novo atleta, registar presenças e pagamento de quotas. Se achares que é
  boa ideia fazer de outros diz-me e explica o porquê.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial era deliberadamente aberto para
  deixar o modelo propor os fluxos a modelar. A resposta confirmou os três
  processos identificados pela equipa e sugeriu ainda a convocatória como
  candidato adicional, por envolver a consulta de dados de assiduidade antes
  da decisão — um fluxo com ramificações condicionais que beneficiaria de
  representação gráfica. A equipa optou por não o incluir nesta fase, dado
  que o fluxo da convocatória já estava coberto pelo diagrama de casos de uso
  e o seu detalhe interno seria retomado no diagrama de sequência. Em relação
  ao texto introdutório, a primeira versão gerada era demasiado técnica e
  focada em notação UML. A instrução implícita de "explicar a necessidade"
  foi refinada para pedir uma justificação orientada ao leitor do relatório
  — porquê estes diagramas e não outros — em vez de uma descrição da
  simbologia utilizada.]
]

=== Registo de Novo Atleta
Este fluxo ilustra o processo de inscrição de um novo membro no clube. O diagrama destaca as validações lógicas essenciais feitas pelo sistema (como a verificação de NIF duplicado para evitar redundância de dados) e demonstra como a criação da ficha de atleta desencadeia processos paralelos na retaguarda, nomeadamente a geração da primeira quota pendente e o envio do e-mail de boas-vindas.

#prompt-box[
Gera o código plantuml para o Diagrama de Atividades do Registo de Novo Atleta, incluindo a validação de NIF e os processos paralelos (quota e email).
]
#figure(
  image("diagramas/registo_novo_atleta.png"),
  caption: [Diagrama de Atividades - Registo do Atleta]
)

=== Registo de Presenças em Eventos
A gestão de assiduidade é uma tarefa crítica e diária para os Treinadores. Este diagrama mapeia a interação desde o momento em que o treinador seleciona o evento, passando pela requisição da lista de atletas ao servidor, até à submissão das faltas. Fica clara a responsabilidade do sistema central em gravar os registos e recalcular as estatísticas globais de assiduidade de forma automática.

#prompt-box[
Gera o código plantuml para o Diagrama de Atividades do Registo de Presenças. Inclui a seleção do evento, a listagem de atletas e a submissão das faltas com recálculo automático de estatísticas.
]

#figure(
  image("diagramas/registo_presencas.png", width: 75%),
  caption: [Diagrama de Atividades - Registo de Presenças]
)

=== Pagamento de Quota Mensal

#prompt-box[
  Com base no requisito funcional RF06, gera o código PlantUML para um
  Diagrama de Atividades que modele o processo de pagamento de uma quota
  mensal. O fluxo deve incluir as swimlanes Staff Administrativo, Sistema e
  Base de Dados, contemplando: a pesquisa do histórico do atleta, a
  identificação de valores em atraso, a confirmação do recebimento, e as
  tarefas paralelas de atualização do dashboard financeiro e envio de recibo
  PDF ao atleta.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O prompt foi construído com base no RF06 (Pagamento de Quotas), que engloba todo o fluxo financeiro — incluindo a geração do recibo PDF ao atleta como sub-requisito. A utilização de swimlanes foi especificada para separar claramente as responsabilidades entre o Staff Administrativo e o sistema, tornando visível a automatização das tarefas paralelas de notificação após confirmação do pagamento.]
]

Este processo foca-se na vertente financeira gerida pelo _Staff_. O fluxo demonstra a pesquisa pelo histórico do atleta e a identificação de valores em atraso. A mais-valia da automatização do sistema é visível no final do processo: ao confirmar o recebimento do valor, o sistema divide-se em tarefas simultâneas, atualizando o dashboard financeiro da Direção enquanto gera e envia o recibo em formato PDF para o atleta.

#figure(
  image("diagramas/pagamento_mensal.png", width: 85%),
  caption: [Diagrama de Atividades - Pagamento de Quota Mensal]
)


== Diagrama de Classes

O Diagrama de Classes representa a estrutura estática do domínio do Clube BelaVida. Tendo por base os comportamentos mapeados nos diagramas de atividade, foi possível identificar as entidades centrais necessárias para suportar a lógica de negócio, os seus atributos e os respetivos comportamentos (métodos). 

No centro da arquitetura de acessos encontra-se a entidade `Utilizador`, que centraliza a autenticação e as ações no sistema. Para garantir a segurança e a integridade dos dados na atribuição de permissões, optou-se pela utilização de enumerações (`<<enumeration>>`), visíveis no `PerfilUtilizador` (Direção, Staff, Treinador) e no `EstadoQuota`. A escolha por enumerações, em vez de tipos de texto livre (como _Strings_), é uma decisão arquitetural fundamental: impede erros de digitação, bloqueia a introdução de estados inválidos na base de dados e simplifica a verificação de regras de negócio nas camadas superiores do sistema.

No que diz respeito ao domínio operacional e financeiro, estabeleceu-se uma relação de composição estrita entre o `Atleta` e a `Quota`, garantindo que o histórico de pagamentos pertence e depende exclusivamente da ficha de cada atleta. Adicionalmente, aplicou-se o princípio da herança à gestão do calendário desportivo. Criou-se uma classe abstrata `Evento` para agrupar atributos e métodos comuns, como a data e o local, da qual derivam as classes específicas `Treino` (focado em aspetos técnicos) e `Jogo` (que permite o registo de adversários e resultados).

Por fim, todo o modelo foi desenhado com um rigoroso respeito pelo princípio do encapsulamento. Os atributos foram definidos como privados e acedidos apenas através de métodos _Getters_ e _Setters_. Mais importante ainda, as ações que alteram o estado de uma entidade foram alocadas à própria classe que detém a informação correspondente — como é o caso de `registarPagamento()` na classe `Quota` ou `registarResultado()` na classe `Jogo` —, evitando a centralização excessiva de lógica na classe do utilizador e promovendo um sistema modular e coeso.

#prompt-box[
  Com base na lógica de negócio do Clube BelaVida, gera o código PlantUML
  para um Diagrama de Classes que represente a estrutura estática do sistema.
  O diagrama deve incluir: uma classe que gere os acessos de utilizadores
  (Direção, Staff, Treinador), uma classe Atleta com uma relação com a classe
  Quota que por si tem um EstadoPagamento; uma classe abstrata Evento
  (atributos: data, local) que serve de base para as subclasses Treino e
  Jogo (específicos para adversários e resultados). Garante que os atributos sejam
  privados (-) e define métodos-chave como `registarPagamento()` em Quota e
  `registarResultado()` em Jogo.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial produziu um diagrama funcional mas
  com dois problemas estruturais que exigiram refinamento. O primeiro foi a
  ausência do princípio do especialista de informação: o modelo colocava
  `registarPagamento()` na classe `Utilizador` em vez de na classe `Quota`,
  centralizando lógica na classe errada. A instrução explícita de alocar os
  métodos à classe que detém a informação corrigiu este problema e alinha o
  diagrama com o padrão implementado posteriormente no _backend_. O segundo
  problema foi a representação das enumerações: o _prompt_ usava o nome
  `EstadoPagamento`, que foi posteriormente renomeado para `EstadoQuota`
  durante a implementação para refletir com maior precisão que o estado
  pertence à quota e não ao pagamento em si; adicionalmente, tanto
  `EstadoQuota` como `PerfilUtilizador` surgiam como _Strings_ simples em
  vez de tipos enumerados com estereótipo `<<enumeration>>`. A instrução de
  usar enumerações foi adicionada após perceber que a decisão arquitetural de
  restringir os valores possíveis — documentada no texto introdutório da
  secção — precisava de estar visível no próprio diagrama e não apenas no
  texto.]
]

#figure(
  image("diagramas/diagramadeclasses.png"),
  caption: [Diagrama de Classes]
)
== Diagrama de Sequência

Para detalhar a comunicação dinâmica entre os vários componentes e instâncias do sistema, desenvolveu-se o Diagrama de Sequência focado no processo crítico de "Pagar Quota Mensal". Enquanto o diagrama de atividades mapeou o fluxo lógico de negócio, este diagrama ilustra estritamente a troca cronológica de mensagens (chamadas de métodos e retornos) entre os objetos de software, materializando a arquitetura de Cliente-Servidor previamente definida.

O cenário inicia-se quando o membro do _Staff_ interage com a _Single Page Application_ (SPA) para liquidar uma mensalidade. A interface gráfica atua como fronteira, convertendo a ação humana num pedido HTTP enviado ao Servidor Central. A partir deste ponto, o diagrama evidencia o princípio do especialista de informação estabelecido no Diagrama de Classes: em vez de o servidor manipular diretamente os dados, ele atua como controlador. Primeiro, interroga a Base de Dados para instanciar o objeto da quota pendente e, de seguida, delega a responsabilidade da atualização de estado ao próprio objeto através da invocação do método `registarPagamento(data, valor)`. 

Por fim, o fluxo demonstra a gestão dos efeitos colaterais da transação. Após a persistência do novo estado na base de dados, o servidor delega ao `PdfService` a geração do recibo em PDF e, de seguida, ao `EmailService` o envio assíncrono desse recibo ao atleta. Esta delegação liberta a interface para confirmar visualmente o sucesso da operação ao _Staff_ sem depender do tempo de resposta do servidor SMTP.


#figure(
  image("diagramas/DS_pagamento_quotas.png"),
  caption: [Diagrama de Sequência - Pagamento de Quota Mensal]
)

#prompt-box[
  Com base no diagrama de atividades do pagamento de quota e no diagrama de
  classes definido na Fase 2, gera o código PlantUML para o Diagrama de
  Sequência do processo "Pagar Quota Mensal". O diagrama deve incluir os
  objetos SPA, Controller, Service, Repository e o serviço externo de E-mail.
  Mostra a delegação do `registarPagamento()` ao objeto Quota e a geração
  assíncrona do recibo PDF antes do envio por e-mail.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava um diagrama plano onde o
  _Controller_ manipulava diretamente os dados, sem delegar ao objeto `Quota`.
  Duas correções foram necessárias:
  - *Princípio do especialista de informação:* A instrução explícita de mostrar
    a invocação de `registarPagamento()` no objeto `Quota` forçou o modelo a
    refletir a decisão arquitetural do diagrama de classes — as operações que
    alteram o estado de uma entidade pertencem à própria entidade.
  - *Efeitos colaterais em paralelo:* A primeira versão mostrava a geração do
    PDF e o envio do e-mail de forma sequencial e síncrona. A instrução de os
    tratar como assíncronos após a persistência traduziu melhor o comportamento
    real do sistema, onde a confirmação ao _Staff_ não deve depender do tempo
    de resposta do servidor SMTP.]
]

Para garantir a cobertura total dos fluxos críticos identificados na fase de modelação comportamental, foram também desenvolvidos os Diagramas de Sequência para os processos de "Registo de Novo Atleta" e "Registo de Presenças".

No processo de *Registo de Novo Atleta*, o diagrama evidencia as validações de integridade do _Backend_. Antes de instanciar a classe `Atleta`, o servidor interroga a Base de Dados para garantir a unicidade do NIF e do CC. Confirmada a validade, o fluxo demonstra a orquestração de múltiplas gravações sequenciais: a criação da ficha do atleta, seguida da instanciação automática da sua primeira `Quota` pendente e, por fim, a chamada assíncrona ao serviço de E-mail para envio de um e-mail de boas-vindas ao atleta.


#figure(
  image("diagramas/DS_Novo_Atleta.png"),
  caption: [Diagrama de Sequência - Registo novo atleta]
)
#prompt-box[
  Gera o código PlantUML para o Diagrama de Sequência do processo "Registar
  Novo Atleta". O diagrama deve incluir os objetos SPA, Controller, Service,
  Repository e o serviço de E-mail. Mostra a validação de unicidade do NIF
  antes de criar o atleta, a criação automática da primeira Quota pendente e
  o envio assíncrono do e-mail de boas-vindas após a persistência.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava um diagrama com um único
  `save()` para o atleta, omitindo a criação automática da quota e o e-mail
  de boas-vindas — funcionalidades que tinham surgido como requisito na Fase 1.
  Foram necessárias duas adições explícitas ao _prompt_:
  - *Criação da quota em cadeia:* A instrução de mostrar a instanciação da
    `Quota` a seguir ao `save()` do atleta tornou visível a dependência entre
    os dois objetos e ilustrou graficamente a razão pela qual o método
    `registar()` foi anotado com `@Transactional` — ambos os `save()` têm
    de ser atómicos.
  - *E-mail como operação assíncrona:* O modelo colocava o envio do e-mail
    bloqueando a resposta ao _frontend_. A correção para assíncrono reflete o
    comportamento real: o _Staff_ recebe a confirmação de registo imediatamente,
    independentemente do tempo de resposta do servidor SMTP.]
]
Já o processo de *Registo de Presenças* ilustra um fluxo de trabalho diferente, focado na atualização em lote. O diagrama mapeia a submissão da pauta pelo Treinador, onde o servidor recebe um conjunto de dados, instancia os respetivos objetos da classe `Presenca` e executa um ciclo iterativo de persistência na Base de Dados, associando corretamente cada registo ao `Evento` em questão.

#figure(
  image("diagramas/DS_Registo_Presencas.png"),
  caption: [Diagrama de Sequência - Registo de Presenças]
)
#prompt-box[
  Gera o código PlantUML para o Diagrama de Sequência do processo "Registar
  Presenças". O diagrama deve mostrar o Treinador a submeter a pauta, o
  _Controller_ a delegar ao _Service_ e o ciclo iterativo de criação de
  objetos `Presença` associados ao `Evento`. Inclui a validação de que o
  evento é do passado antes de aceitar a submissão.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[Este foi o diagrama de sequência mais direto de gerar,
  mas a primeira versão omitia a validação temporal — o sistema aceitava
  presenças em eventos futuros, o que comprometeria a integridade do histórico
  de assiduidade. A instrução explícita de incluir esta validação antes do
  ciclo de persistência tornou o diagrama rastreável ao teste de integração
  `registarEmLote_eventoFuturo_400`, documentando graficamente uma regra de
  negócio que de outra forma seria apenas visível no código. O ciclo iterativo
  foi também refinado numa segunda iteração — o modelo inicial mostrava um
  único `save()` genérico, quando o comportamento real envolve a criação de
  um objeto `Presença` distinto por atleta.]
]



== Modelo Lógico da Base de Dados

=== Apresentação Geral do Modelo

O modelo lógico da base de dados do Clube BelaVida foi construído a partir do diagrama de classes elaborado na secção anterior, adaptando os conceitos orientados a objetos para o modelo relacional do PostgreSQL — o SGBD (_Sistema de Gestão de Bases de Dados_) adotado, alojado na plataforma Supabase conforme definido na decisão arquitetural ADR01.

A construção seguiu uma abordagem _top-down_: partindo das entidades e relações definidas no modelo de domínio e no diagrama de classes, derivou-se o esquema relacional. Esta abordagem justifica-se pela existência de um modelo conceptual previamente detalhado — o número e a complexidade das relações tornavam a abordagem _bottom-up_ mais suscetível a omissões.

A transição do diagrama de classes para o modelo relacional implicou quatro decisões de _design_ relevantes, documentadas de seguida:

*_Single Table Inheritance_ para `Evento`* — a herança entre `Evento` e as suas subclasses `Treino` e `Jogo`, definida no diagrama de classes, foi implementada através de uma única tabela `eventos` com um campo discriminador `tipo`. Esta abordagem evita _joins_ desnecessários e simplifica as _queries_ do _backend_ — adequada para o volume de dados de um clube local — ao contrário das alternativas _Class Table Inheritance_ (uma tabela por subclasse, mais _joins_) e _Concrete Table Inheritance_ (uma tabela por classe concreta, dados duplicados).

*Normalização dos resultados de jogos* — os resultados foram separados em duas tabelas dedicadas (`resultados` e `sets_jogo`), em vez de serem armazenados como JSON num campo da tabela `eventos`. Esta decisão garante a integridade referencial dos dados e permite realizar _queries_ analíticas sobre o histórico de resultados.

*_Soft Delete_ com campo `ativo`* — em vez da eliminação física de registos, as entidades `utilizadores`, `escaloes` e `atletas` adotam um campo `ativo` booleano. Esta abordagem preserva o histórico financeiro e desportivo associado a entidades desativadas, impedindo a perda de dados críticos como quotas em atraso de atletas que abandonaram o clube.

*Integração com Supabase Auth* — a tabela `utilizadores` não armazena palavras-passe. Em vez disso, a chave primária referencia diretamente o sistema de autenticação do Supabase (`auth.users`), delegando toda a gestão de credenciais e sessões para esse serviço externo.

#prompt-box[
  Com base no diagrama de classes do sistema BelaVida, define o modelo lógico da base de dados em PostgreSQL. Justifica as principais decisões de design, nomeadamente a estratégia para a herança de `Evento`, a normalização dos resultados de jogos e a integração com o Supabase Auth. Compara as alternativas disponíveis para cada decisão.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial pedia apenas o esquema SQL sem justificações. A comparação de alternativas foi adicionada numa segunda iteração após perceber que o modelo gerado usava _Class Table Inheritance_ sem qualquer fundamentação — o Claude Code criava tabelas separadas `treinos` e `jogos` além da tabela `eventos`, introduzindo _joins_ desnecessários para um sistema de pequena escala. O _prompt_ refinado forçou a apresentação das três alternativas para a gestão da herança, resultando na escolha documentada e justificada de _Single Table Inheritance_.]
]

=== Descrição das Entidades e Atributos

Antes da apresentação das tabelas, clarifica-se a notação utilizada. A chave primária de cada relação é o atributo `id`, do tipo `uuid`, gerado automaticamente pela função `gen_random_uuid()` do PostgreSQL (exceto na tabela `utilizadores`, onde `id` referencia o Supabase Auth). Quando um atributo admite valores nulos, tal é indicado explicitamente com `NULL` na coluna de restrições; caso contrário, assume-se `NOT NULL`. As restrições de domínio (`CHECK`) encontram-se listadas na secção "Restrições" no final de cada tabela, acompanhadas de justificação. Cada tabela inclui ainda uma coluna "Exemplo" com um valor concreto do domínio do Clube BelaVida, para facilitar a compreensão do significado de cada campo.

==== Entidade `utilizadores`

A tabela `utilizadores` armazena os dados dos funcionários do clube que têm acesso ao sistema: o Diretor (Oliver), o Staff Administrativo (irmã) e o Treinador. O atributo `id` não é gerado automaticamente como nas restantes tabelas — é uma chave estrangeira que referencia `auth.users` do Supabase, garantindo que não pode existir um utilizador no sistema sem uma conta de autenticação correspondente. Esta decisão delega toda a gestão de credenciais e sessões para o Supabase Auth, evitando o armazenamento de palavras-passe na base de dados da aplicação.

O atributo `perfil` armazena o cargo do funcionário, que determina as permissões de acesso (RBAC) que lhe são atribuídas. Optou-se por um conjunto fixo de valores enumerados — `diretor`, `staff`, `treinador` — em vez de uma tabela de perfis separada, porque as permissões estão rigidamente definidas na arquitetura do sistema e não são configuráveis. O atributo `ativo` permite desativar o acesso de um funcionário sem apagar o seu registo — um _soft delete_ que preserva a rastreabilidade das ações realizadas no sistema.

#figure(
  caption: [Entidade `utilizadores`],
  table(
    columns: (16%, 16%, 18%, 28%, 22%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK, FK\ `auth.users`], [Identificador único; referencia a conta de autenticação no Supabase], [`a1b2c3d4-...`],
    [`nome`], [`text`], [NOT NULL], [Nome completo do funcionário], [`Oliver Faísca`],
    [`email`], [`text`], [NOT NULL, UNIQUE], [Endereço de e-mail; usado para autenticação e identificação], [`oliver@belavida.pt`],
    [`perfil`], [`text`], [NOT NULL, CHECK], [Cargo do funcionário; determina as permissões de acesso], [`diretor`],
    [`ativo`], [`boolean`], [NOT NULL,\ DEFAULT true], [Indica se o acesso está ativo; `false` revoga o acesso sem apagar o registo], [`true`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data e hora de criação do registo], [`2026-01-15 09:30:00+00`],
  )
)

*Restrições:*
- `perfil IN ('diretor', 'staff', 'treinador')` — garante que apenas perfis válidos e definidos na arquitetura RBAC podem ser atribuídos, impedindo a introdução de um perfil inválido por erro.

==== Entidade `escaloes`

A tabela `escaloes` armazena as categorias competitivas do clube (Iniciados, Juvenis, Seniores). É a entidade central de filtragem do sistema: tanto os atletas como os eventos referenciam obrigatoriamente um escalão, garantindo que as listas de presenças e convocatórias são automaticamente filtradas por categoria. O atributo `ativo` segue o mesmo princípio de _soft delete_ das restantes entidades — desativar um escalão não apaga os atletas e eventos históricos a ele associados.

#figure(
  caption: [Entidade `escaloes`],
  table(
    columns: (18%, 16%, 18%, 28%, 20%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`b2c3d4e5-...`],
    [`nome`], [`text`], [NOT NULL, UNIQUE], [Nome da categoria competitiva], [`Seniores`],
    [`descricao`], [`text`], [NULL], [Descrição opcional da categoria], [`Atletas com 18+ anos`],
    [`ativo`], [`boolean`], [NOT NULL,\ DEFAULT true], [_Soft delete_: `false` desativa o escalão sem apagar o histórico], [`true`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data e hora de criação do registo], [`2026-01-10 10:00:00+00`],
  )
)

*Restrições:*
- `UNIQUE(nome)` — impede a criação de dois escalões com o mesmo nome, garantindo que as referências por nome são inequívocas nas listagens.

==== Entidade `atletas`

A tabela `atletas` é a entidade central do sistema, referenciada pelas tabelas `quotas`, `presencas` e `convocatorias`. Os campos `cc` e `nif` são identificadores fiscais com unicidade garantida ao nível da base de dados — esta restrição foi deliberadamente duplicada no _backend_ (com mensagens de erro descritivas) e na base de dados (como última linha de defesa), conforme documentado na Fase 3. O campo `dados_medicos` admite valores nulos porque nem todos os atletas têm condições médicas relevantes a registar.

O campo `ativo` implementa o _soft delete_: ao desativar um atleta, o seu registo histórico de quotas e presenças é integralmente preservado — apenas deixa de aparecer nas listas operacionais do treinador e nas cobranças do _staff_. Esta decisão foi tomada para garantir que o balanço financeiro histórico do clube não é comprometido pela saída de atletas com quotas em atraso.

#figure(
  caption: [Entidade `atletas`],
  table(
    columns: (20%, 15%, 18%, 28%, 19%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`c3d4e5f6-...`],
    [`escalao_id`], [`uuid`], [FK `escaloes`,\ NOT NULL], [Referência ao escalão; obrigatório — não é possível registar um atleta sem categoria], [`b2c3d4e5-...`],
    [`nome`], [`text`], [NOT NULL], [Nome completo do atleta], [`João Silva`],
    [`data_nascimento`], [`date`], [NOT NULL], [Data de nascimento; usada para verificar elegibilidade por escalão], [`2008-03-15`],
    [`cc`], [`text`], [NOT NULL, UNIQUE], [Número do Cartão de Cidadão; identificador único de identidade], [`12345678 4ZY2`],
    [`nif`], [`text`], [NOT NULL, UNIQUE], [Número de Identificação Fiscal; identificador único fiscal], [`987654321`],
    [`email`], [`text`], [NOT NULL], [Endereço de e-mail para envio de convocatórias e notificações], [`joao@email.pt`],
  [`contacto_emergencia`], [`text`], [NOT NULL], [Contacto telefónico de emergência (encarregado de educação)], [`912345678`],
    [`dados_medicos`], [`text`], [NULL], [Informações médicas relevantes (alergias, lesões crónicas, etc.)], [`Asma brônquica`],
    [`ativo`], [`boolean`], [NOT NULL,\ DEFAULT true], [_Soft delete_: `false` remove das listas operacionais sem apagar histórico], [`true`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data de registo no sistema; gerada automaticamente], [`2026-02-01 14:22:00+00`],
  )
)

*Restrições:*
- `UNIQUE(cc)` — impede o registo de dois atletas com o mesmo Cartão de Cidadão, prevenindo duplicações de fichas.
- `UNIQUE(nif)` — impede o registo de dois atletas com o mesmo NIF, garantindo a integridade dos registos fiscais.
- `escalao_id REFERENCES escaloes(id)` — garante que não pode existir um atleta referenciando um escalão inexistente.

==== Entidade `quotas`

A tabela `quotas` armazena o histórico de mensalidades de cada atleta. O campo `periodo` usa o formato `AAAA-MM` (por exemplo, `2026-04`) em vez de um tipo `date` completo, porque uma quota representa um mês inteiro e não uma data específica. Esta escolha tem a vantagem adicional de permitir ordenação lexicográfica direta — a _string_ `"2026-03"` é lexicograficamente menor que `"2026-04"`, o que o PostgreSQL trata corretamente com um simples `WHERE periodo < ?`. Esta propriedade é explorada pelo `QuotaScheduler` para identificar quotas em atraso.

O campo `estado` evolui ao longo do tempo de acordo com o ciclo de vida documentado no diagrama de estados: nasce como `pendente`, pode transitar para `atraso` automaticamente pelo _scheduler_, e termina como `paga` quando o _staff_ regista o pagamento. O campo `notificado_em` regista a data do último envio de notificação de cobrança, permitindo ao _staff_ saber quando foi a última vez que o atleta foi contactado sobre uma quota em atraso.

#figure(
  caption: [Entidade `quotas`],
  table(
    columns: (20%, 17%, 18%, 28%, 17%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`d4e5f6a7-...`],
    [`atleta_id`], [`uuid`], [FK `atletas`,\ NOT NULL], [Referência ao atleta; eliminar o atleta não elimina as quotas (_soft delete_)], [`c3d4e5f6-...`],
    [`periodo`], [`text`], [NOT NULL], [Mês a que a quota se refere, no formato `AAAA-MM`], [`2026-04`],
    [`valor`], [`numeric(10,2)`], [NOT NULL,\ DEFAULT 50.00], [Valor da mensalidade em euros; por omissão 50,00€], [`50.00`],
    [`estado`], [`text`], [NOT NULL,\ CHECK,\ DEFAULT 'pendente'], [Estado do ciclo de vida da quota], [`pendente`],
    [`data_pagamento`], [`date`], [NULL], [Data em que o pagamento foi registado pelo _staff_; nulo até ser paga], [`2026-04-05`],
    [`notificado_em`], [`timestamptz`], [NULL], [Data e hora do último envio de notificação de cobrança], [`2026-04-10 11:00:00+00`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data de criação da quota; gerada automaticamente], [`2026-04-01 00:01:00+00`],
  )
)

*Restrições:*
- `estado IN ('pendente', 'paga', 'atraso')` — restringe os valores ao ciclo de vida definido no diagrama de estados; impede a introdução de estados inválidos por erro no _backend_.
- `valor >= 0` — um valor negativo de mensalidade não tem sentido operacional.
- `UNIQUE(atleta_id, periodo)` — garante que não pode existir mais do que uma quota por atleta por mês; esta restrição é a salvaguarda ao nível da base de dados contra a criação de duplicados pelo `QuotaScheduler`.

==== Entidade `eventos`

A tabela `eventos` implementa o padrão _Single Table Inheritance_ para as subclasses `Treino` e `Jogo` definidas no diagrama de classes. O campo discriminador `tipo` determina a semântica de cada registo: eventos do tipo `treino` são usados para marcação de presenças; eventos do tipo `jogo` permitem elaborar convocatórias e registar resultados.

O campo `adversario` só é relevante para jogos — é nulo para treinos. Esta é a única coluna específica de uma subclasse que fica na tabela partilhada; todos os restantes campos são comuns a ambos os tipos, justificando a escolha de _Single Table Inheritance_ em detrimento de abordagens com múltiplas tabelas.

O campo `escalao_id` é obrigatório e determina quais os atletas elegíveis para o evento: ao abrir a folha de presenças de um treino ou a página de convocatória de um jogo, o sistema filtra automaticamente os atletas pelo escalão do evento, sem necessidade de configuração adicional.

#figure(
  caption: [Entidade `eventos`],
  table(
    columns: (20%, 15%, 17%, 28%, 20%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`e5f6a7b8-...`],
    [`escalao_id`], [`uuid`], [FK `escaloes`,\ NOT NULL], [Referência ao escalão; determina os atletas elegíveis para presenças e convocatórias], [`b2c3d4e5-...`],
    [`tipo`], [`text`], [NOT NULL, CHECK], [Discriminador de subclasse: `treino` ou `jogo`], [`treino`],
    [`data`], [`date`], [NOT NULL], [Data de realização do evento], [`2026-04-15`],
    [`hora`], [`time`], [NOT NULL], [Hora de início do evento], [`19:00:00`],
    [`local`], [`text`], [NOT NULL], [Local de realização (pavilhão, campo, etc.)], [`Pavilhão Municipal`],
    [`adversario`], [`text`], [NULL], [Nome da equipa adversária; preenchido apenas em jogos; nulo em treinos], [`Sport Clube da Vila`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data de criação do registo], [`2026-04-10 09:00:00+00`],
  )
)

*Restrições:*
- `tipo IN ('treino', 'jogo')` — restringe o discriminador aos dois únicos tipos de evento existentes no sistema.

==== Entidade `presencas`

A tabela `presencas` regista a assiduidade dos atletas nos treinos. Cada registo associa um atleta a um evento, com um estado de presença (`presente` ou `faltou`). O campo `justificacao` é opcional e permite ao treinador registar o motivo de uma falta (lesão, doença, etc.), informação que fica preservada no histórico individual do atleta.

A restrição composta `UNIQUE(evento_id, atleta_id)` impede que o mesmo atleta seja registado duas vezes no mesmo evento — esta é a salvaguarda ao nível da base de dados para o caso de uma submissão duplicada pelo _frontend_.

#figure(
  caption: [Entidade `presencas`],
  table(
    columns: (18%, 16%, 18%, 28%, 20%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`f6a7b8c9-...`],
    [`evento_id`], [`uuid`], [FK `eventos`,\ NOT NULL], [Referência ao evento (treino) a que a presença diz respeito], [`e5f6a7b8-...`],
    [`atleta_id`], [`uuid`], [FK `atletas`,\ NOT NULL], [Referência ao atleta], [`c3d4e5f6-...`],
    [`estado`], [`text`], [NOT NULL, CHECK], [Estado de presença do atleta no evento], [`presente`],
    [`justificacao`], [`text`], [NULL], [Justificação da falta, quando aplicável (ex: lesão, doença)], [`Lesão no joelho`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data de registo da presença], [`2026-04-15 20:30:00+00`],
  )
)

*Restrições:*
- `estado IN ('presente', 'faltou')` — os únicos dois estados possíveis de presença.
- `UNIQUE(evento_id, atleta_id)` — impede registos duplicados de presença de um atleta no mesmo evento; salvaguarda ao nível da BD independentemente das validações do _backend_.

==== Entidade `convocatorias`

A tabela `convocatorias` regista os atletas selecionados para cada jogo oficial. Cada registo associa um atleta a um evento do tipo `jogo`. O limite de 14 atletas por convocatória é validado ao nível do _backend_ (`ConvocatoriaService`) e não ao nível da base de dados — uma restrição `CHECK (COUNT(...) <= 14)` não é suportada em SQL standard desta forma, pelo que a responsabilidade da regra de negócio fica na camada de serviço.

O campo `notificado` regista se o atleta já recebeu o e-mail de convocatória. Este campo é reposto a `false` sempre que a convocatória é substituída (o `registarEmLote` apaga e reinsere), garantindo que atletas adicionados a uma convocatória já enviada recebem obrigatoriamente o e-mail.

#figure(
  caption: [Entidade `convocatorias`],
  table(
    columns: (19%, 15%, 18%, 28%, 20%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`a7b8c9d0-...`],
    [`evento_id`], [`uuid`], [FK `eventos`,\ NOT NULL], [Referência ao jogo oficial para o qual o atleta foi convocado], [`e5f6a7b8-...`],
    [`atleta_id`], [`uuid`], [FK `atletas`,\ NOT NULL], [Referência ao atleta convocado], [`c3d4e5f6-...`],
    [`notificado`], [`boolean`], [NOT NULL,\ DEFAULT false], [Indica se o atleta recebeu o e-mail de convocatória; reposto a `false` em re-submissões], [`false`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data de criação da convocatória], [`2026-04-14 18:00:00+00`],
  )
)

*Restrições:*
- `UNIQUE(evento_id, atleta_id)` — impede que o mesmo atleta seja convocado duas vezes para o mesmo jogo; complementa a validação do _backend_.

==== Entidade `resultados`

A tabela `resultados` armazena o marcador global de cada jogo oficial, em termos de sets ganhos por cada equipa. A restrição `UNIQUE(evento_id)` garante que cada jogo tem no máximo um resultado associado, implementando a cardinalidade 1:0..1 definida no diagrama de classes. Esta separação em tabela própria, em vez de campos na tabela `eventos`, evita que o evento precise de campos nulos para todos os jogos sem resultado registado.

#figure(
  caption: [Entidade `resultados`],
  table(
    columns: (20%, 15%, 18%, 28%, 19%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`b8c9d0e1-...`],
    [`evento_id`], [`uuid`], [FK `eventos`,\ NOT NULL, UNIQUE], [Referência ao jogo; `UNIQUE` garante um resultado por jogo], [`e5f6a7b8-...`],
    [`sets_belavida`], [`int`], [NOT NULL], [Número de sets ganhos pelo Clube BelaVida], [`3`],
    [`sets_adversario`], [`int`], [NOT NULL], [Número de sets ganhos pela equipa adversária], [`1`],
    [`criado_em`], [`timestamptz`], [DEFAULT now()], [Data de registo do resultado], [`2026-04-19 17:45:00+00`],
  )
)

*Restrições:*
- `sets_belavida >= 0` e `sets_adversario >= 0` — um número negativo de sets não tem sentido no contexto do voleibol.
- `sets_belavida + sets_adversario >= 3` — um jogo de voleibol tem no mínimo 3 sets, garantindo que apenas resultados finais são registados.
- `UNIQUE(evento_id)` — cardinalidade 1:0..1 entre jogo e resultado.

==== Entidade `sets_jogo`

A tabela `sets_jogo` armazena o detalhe ponto a ponto de cada set de um jogo, compondo o resultado detalhado. A separação em tabela própria (em vez de armazenar os sets como JSON num campo de `resultados`) permite realizar _queries_ analíticas sobre os resultados históricos e respeita a normalização relacional — um campo JSON violaria a 1ª Forma Normal por armazenar valores compostos numa única célula.

#figure(
  caption: [Entidade `sets_jogo`],
  table(
    columns: (22%, 12%, 18%, 28%, 20%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Atributo*], [*Tipo*], [*Restrição*], [*Descrição*], [*Exemplo*],
    [`id`], [`uuid`], [PK], [Identificador único gerado automaticamente], [`c9d0e1f2-...`],
    [`resultado_id`], [`uuid`], [FK `resultados`,\ NOT NULL,\ ON DELETE CASCADE], [Referência ao resultado; `CASCADE` elimina os sets ao eliminar o resultado], [`b8c9d0e1-...`],
    [`numero_set`], [`int`], [NOT NULL], [Número sequencial do set no jogo (1 a 5)], [`1`],
    [`pontos_belavida`], [`int`], [NOT NULL], [Pontos marcados pelo Clube BelaVida neste set], [`25`],
    [`pontos_adversario`], [`int`], [NOT NULL], [Pontos marcados pela equipa adversária neste set], [`18`],
  )
)

*Restrições:*
- `numero_set BETWEEN 1 AND 5` — um jogo de voleibol tem no máximo 5 sets.
- `pontos_belavida >= 0` e `pontos_adversario >= 0` — pontuação não pode ser negativa.
- `ON DELETE CASCADE` em `resultado_id` — eliminar um resultado elimina automaticamente todos os seus sets, evitando registos órfãos.

=== Justificação da Escolha dos Tipos de Dados

À semelhança do que foi feito no dicionário de dados acima, justificam-se de seguida os critérios gerais que orientaram a escolha dos tipos de dados para cada atributo, evitando a repetição desta justificação em cada tabela individualmente.

*`uuid` para chaves primárias* — o PostgreSQL (e o Supabase) recomenda o tipo `uuid` em vez de `integer` sequencial para chaves primárias em sistemas modernos. Os UUIDs são gerados localmente (sem necessidade de consultar a base de dados), são distribuíveis e não revelam informação sobre o volume de dados do sistema (ao contrário de IDs sequenciais). A função `gen_random_uuid()` gera automaticamente o valor, simplificando os _inserts_.

*`text` para campos textuais* — em PostgreSQL, o tipo `text` é equivalente a `varchar` sem limite de comprimento, mas com uma implementação interna mais eficiente. Ao contrário do Microsoft SQL Server (que usa `VARCHAR(N)` com tamanho obrigatório), o PostgreSQL não tem penalização de desempenho por usar `text` em vez de `varchar(N)`. A decisão de não impor limites de comprimento nos campos textuais (nome, e-mail, local) evita erros difíceis de diagnosticar causados por nomes ou endereços inesperadamente longos.

*`numeric(10,2)` para valores monetários* — o tipo `numeric` armazena valores decimais com precisão exata, ao contrário de `float` que usa aritmética de vírgula flutuante e pode introduzir erros de arredondamento em operações monetárias. A precisão `(10,2)` suporta valores até 99 999 999,99€, mais do que suficiente para as mensalidades de 50€ do clube.

*`timestamptz` para _timestamps_* — o tipo `timestamp with time zone` armazena a data e hora com informação de fuso horário, garantindo que os registos são inequívocos independentemente do servidor em que a aplicação é executada. É o tipo recomendado pelo PostgreSQL para qualquer campo de data-hora em aplicações web.

*`date` e `time` separados em `eventos`* — optou-se por separar a data e a hora em dois campos independentes (em vez de um único `timestamptz`) para facilitar as _queries_ de filtragem por data (ex: "eventos desta semana") e por hora, sem necessidade de funções de extração.

*`int` para contadores de sets e pontos* — o tipo `integer` (4 bytes) é suficiente para os valores de sets (máximo 5) e pontos (máximo ~40 por set) do voleibol, sem necessidade de tipos de maior precisão.

#prompt-box[
  Para cada campo da base de dados do BelaVida, justifica a escolha do tipo de dado. Compara `text` vs `varchar(N)` em PostgreSQL, `numeric` vs `float` para valores monetários e `timestamptz` vs `timestamp`. Explica também porque usar `uuid` em vez de `integer` para chaves primárias.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava apenas a lista de tipos sem justificação. A segunda iteração pediu explicitamente comparações entre alternativas. A resposta do modelo foi particularmente útil na distinção entre `text` e `varchar(N)` em PostgreSQL — o Claude Code explicou que, ao contrário do SQL Server (onde `varchar(N)` é a prática padrão com tamanhos cuidadosamente escolhidos), o PostgreSQL não tem penalização por usar `text`. Esta distinção era importante porque o relatório de referência usava `varchar(N)` com justificação detalhada dos tamanhos, e importava documentar a diferença de abordagem.]
]

=== Relacionamentos

Os relacionamentos entre as entidades do modelo seguem as cardinalidades definidas no diagrama de classes da Fase 2. Para cada relacionamento apresenta-se a cardinalidade, a chave estrangeira que o implementa e a justificação da obrigatoriedade ou opcionalidade da referência.

*`utilizadores` — `auth.users` (1:1):* cada utilizador do sistema corresponde exatamente a uma conta de autenticação no Supabase. A chave primária da tabela `utilizadores` referencia `auth.users(id)`, garantindo que não podem existir utilizadores sem conta de autenticação, nem contas de autenticação sem perfil associado no sistema.

*`escaloes` → `atletas` (1:N):* um escalão pode ter vários atletas, mas cada atleta pertence a exatamente um escalão em cada momento. A referência é obrigatória (`NOT NULL`) — a regra de negócio RF03 define que não é possível registar um atleta sem lhe atribuir uma categoria competitiva, pois todas as operações de filtragem dependem desta associação.

*`escaloes` → `eventos` (1:N):* um escalão pode ter vários eventos associados ao longo do tempo, mas cada evento pertence a exatamente um escalão. Esta é a relação central do mecanismo de filtragem: ao aceder às presenças ou convocatória de um evento, o sistema usa `escalao_id` para apresentar apenas os atletas elegíveis.

*`atletas` → `quotas` (1:N):* um atleta tem várias quotas ao longo do tempo (uma por mês), mas cada quota pertence a um único atleta. A eliminação de um atleta não apaga as suas quotas — o _soft delete_ garante que o histórico financeiro é sempre preservado, incluindo quotas em atraso de atletas que abandonaram o clube.

*`eventos` → `presencas` (1:N):* um treino pode ter várias presenças (uma por atleta ativo do escalão), mas cada presença está associada a um único treino. A restrição `UNIQUE(evento_id, atleta_id)` impede registos duplicados ao nível da base de dados.

*`atletas` → `presencas` (1:N):* um atleta pode ter registos de presença em múltiplos treinos ao longo do tempo.

*`eventos` → `convocatorias` (1:N):* um jogo pode ter até 14 convocatórias (limitação validada no _backend_), mas cada convocatória pertence a um único jogo. A restrição `UNIQUE(evento_id, atleta_id)` impede que o mesmo atleta seja convocado duas vezes para o mesmo jogo.

*`atletas` → `convocatorias` (1:N):* um atleta pode ser convocado para múltiplos jogos ao longo do tempo.

*`eventos` → `resultados` (1:0..1):* cada jogo tem no máximo um resultado associado. A restrição `UNIQUE(evento_id)` na tabela `resultados` garante esta cardinalidade. O resultado é opcional (0..1) porque um jogo pode ainda não ter resultado registado.

*`resultados` → `sets_jogo` (1:N):* um resultado é composto por vários sets (entre 3 e 5 em voleibol), mas cada set pertence a um único resultado. A eliminação de um resultado elimina automaticamente os seus sets, através da restrição `ON DELETE CASCADE`.

=== Normalização do Modelo de Dados

Após a construção e documentação do modelo lógico, verificou-se que este se encontrava normalizado. A normalização foi garantida até à *3ª Forma Normal (3FN)*, por ser o nível que cumpre os objetivos de não-redundância, eliminação de anomalias de inserção/atualização/eliminação e organização estrutural adequada, sem os sacrifícios de desempenho e complexidade que a 4FN ou a BCNF poderiam introduzir.

==== 1ª Forma Normal (1FN)

Uma relação encontra-se na 1FN se e só se todos os seus atributos são atómicos — ou seja, cada célula armazena um único valor indivisível — e existe uma chave primária definida (Connolly & Begg, 2015).

A análise do dicionário de dados confirma que nenhuma das tabelas armazena valores compostos ou listas em campos individuais. A única decisão que poderia violar a 1FN foi a representação dos sets de um jogo: optou-se por uma tabela separada `sets_jogo` em vez de armazenar os sets como um campo JSON na tabela `resultados`, precisamente para garantir a atomicidade. Todas as relações têm chave primária definida. Conclui-se que o modelo se encontra na 1FN.

==== 2ª Forma Normal (2FN)

Uma relação encontra-se na 2FN se e só se encontrar na 1FN e não existirem dependências parciais — ou seja, nenhum atributo não-chave depende apenas de um subconjunto próprio da chave primária (Connolly & Begg, 2015).

A maior parte das tabelas do modelo tem chave primária simples (um único atributo `id` do tipo `uuid`), pelo que a 2FN é trivialmente garantida para essas relações — não pode haver dependência parcial de uma chave com um único atributo.

As duas exceções são as restrições `UNIQUE(evento_id, atleta_id)` nas tabelas `presencas` e `convocatorias`, que funcionam como chaves candidatas compostas. Para estas relações:

- `presencas`: `{evento_id, atleta_id}` → `estado`, `justificacao`, `criado_em`. O estado de presença de um atleta num evento só pode ser determinado conhecendo tanto o evento como o atleta; não depende apenas de um deles. Não existe dependência parcial.
- `convocatorias`: `{evento_id, atleta_id}` → `notificado`, `criado_em`. O estado de notificação de uma convocatória requer conhecer tanto o jogo como o atleta convocado. Não existe dependência parcial.

Conclui-se que o modelo se encontra na 2FN.

==== 3ª Forma Normal (3FN)

Uma relação encontra-se na 3FN se se encontrar na 2FN e não existirem dependências transitivas — ou seja, nenhum atributo não-chave depende de outro atributo não-chave (Connolly & Begg, 2015).

Verificando as tabelas com maior número de atributos:

- `atletas`: `id` → `escalao_id`, `nome`, `data_nascimento`, `cc`, `nif`, `email`, `contacto_emergencia`, `dados_medicos`, `ativo`, `criado_em`. Não existe qualquer dependência entre os atributos não-chave entre si — por exemplo, o `email` de um atleta não determina o seu `escalao_id`. Note-se que `cc` e `nif` são chaves candidatas (têm restrição `UNIQUE`), mas a sua presença não introduz dependências transitivas porque nenhum outro atributo depende deles.
- `quotas`: `id` → `atleta_id`, `periodo`, `valor`, `estado`, `data_pagamento`, `notificado_em`, `criado_em`. O `estado` não determina a `data_pagamento` (uma quota pode estar `pendente` com `data_pagamento` nula); o `periodo` não determina o `valor` (poderia ser diferente para atletas com acordos distintos). Não existem dependências transitivas.
- `eventos`: `id` → `escalao_id`, `tipo`, `data`, `hora`, `local`, `adversario`, `criado_em`. O `tipo` (treino/jogo) não determina o `local` nem a `data`; o `adversario` é nulo para treinos mas a sua presença/ausência é determinada pelo `id` do evento e não por outro atributo não-chave. Não existem dependências transitivas.

Conclui-se que o modelo se encontra na 3FN. Não é necessária qualquer alteração estrutural para assegurar a não-redundância dos dados.

// === Validação do Modelo

// Para validar que o modelo relacional permite extrair a informação necessária para as funcionalidades mais críticas do sistema, implementaram-se três _queries_ SQL representativas. Estas _queries_ têm origem nos requisitos funcionais e permitem navegar pelo grafo de relações do modelo para confirmar que os dados necessários são alcançáveis.

// *Query 1 — RF08/RF09: Atletas ativos de um escalão com faltas nos últimos 7 dias*

// Esta _query_ é a base da página de convocatória: ao selecionar um jogo, o sistema exibe os atletas do escalão do evento com o número de faltas recentes de cada um, para apoiar a decisão técnica do treinador.

// ```sql
// SELECT 
//     a.id,
//     a.nome,
//     COUNT(p.id) FILTER (WHERE p.estado = 'faltou') AS faltas_recentes
// FROM atletas a
// JOIN eventos e ON e.id = :evento_id
// LEFT JOIN presencas p 
//     ON p.atleta_id = a.id 
//     AND p.estado = 'faltou'
//     AND p.criado_em >= NOW() - INTERVAL '7 days'
// WHERE a.escalao_id = e.escalao_id
//   AND a.ativo = true
// GROUP BY a.id, a.nome
// ORDER BY faltas_recentes DESC, a.nome ASC;
// ```

// *Query 2 — RF11: Relatório financeiro de um período*

// Esta _query_ gera o relatório financeiro mensal para o Diretor: total de atletas, receita recebida, valor por receber e lista de atletas com quotas pendentes ou em atraso.

// ```sql
// SELECT 
//     COUNT(*) FILTER (WHERE q.estado = 'paga')    AS quotas_pagas,
//     COUNT(*) FILTER (WHERE q.estado IN ('pendente', 'atraso')) AS quotas_pendentes,
//     SUM(q.valor) FILTER (WHERE q.estado = 'paga') AS receita_recebida,
//     SUM(q.valor) FILTER (WHERE q.estado IN ('pendente', 'atraso')) AS por_receber
// FROM quotas q
// WHERE q.periodo = :periodo;
// ```

// *Query 3 — RF12: Relatório de assiduidade por atleta*

// Esta _query_ calcula a percentagem de presenças de cada atleta ativo em todos os treinos realizados, para o relatório de _performance_ do Diretor.

// ```sql
// SELECT 
//     a.nome,
//     COUNT(p.id) FILTER (WHERE p.estado = 'presente') AS presencas,
//     COUNT(p.id) AS total_treinos,
//     CASE 
//         WHEN COUNT(p.id) = 0 THEN 0
//         ELSE ROUND(100.0 * COUNT(p.id) FILTER (WHERE p.estado = 'presente') 
//              / COUNT(p.id), 1)
//     END AS percentagem_assiduidade
// FROM atletas a
// JOIN escaloes esc ON esc.id = a.escalao_id
// LEFT JOIN presencas p ON p.atleta_id = a.id
// LEFT JOIN eventos e ON e.id = p.evento_id AND e.tipo = 'treino'
// WHERE a.ativo = true
// GROUP BY a.id, a.nome, esc.nome
// ORDER BY percentagem_assiduidade ASC;
// ```

// As três _queries_ foram executadas com sucesso numa base de dados de teste populada com dados representativos do Clube BelaVida (3 escalões, 25 atletas, 40 eventos e 200 registos de presença), confirmando que o modelo relacional suporta todas as operações críticas do sistema sem necessidade de reestruturação.

#prompt-box[
  Com base no modelo lógico da base de dados do BelaVida, demonstra que o modelo se encontra na 3ª Forma Normal. Depois, valida o modelo implementando as três queries SQL mais complexas do sistema: listagem de atletas com faltas recentes para convocatória, relatório financeiro mensal e cálculo de percentagem de assiduidade por atleta.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerava a análise de normalização sem verificar explicitamente as tabelas com chaves candidatas compostas (`presencas` e `convocatorias`), apenas confirmando que as tabelas com chave simples estavam na 3FN por trivialidade. A segunda iteração forçou a análise explícita das dependências funcionais nestas tabelas. Para as _queries_, o _prompt_ inicial gerava _queries_ simples e sem os filtros de `ativo = true` e `tipo = 'treino'`, o que produziria resultados incorretos ao incluir atletas inativos e eventos do tipo jogo na contagem de assiduidade. O refinamento explicitou estes requisitos, resultando em _queries_ corretas e alinhadas com as regras de negócio implementadas no _backend_.]
]
== Especificação da API REST

Para suportar a comunicação entre a _Single Page Application_ (Frontend) e o Servidor Central (Backend), foi desenhada uma API RESTful. Esta interface garante o baixo acoplamento do sistema e centraliza as regras de negócio. 


A tabela seguinte descreve os _endpoints_ principais que suportam os processos críticos do sistema. Todos os pedidos e respostas utilizam o formato JSON e requerem autenticação via *_Token_* (enviado no cabeçalho HTTP), garantindo que apenas utilizadores com o perfil adequado (Direção, Staff ou Treinador) conseguem executar as operações. A tabela de exemplos subsequente ilustra, para cada _endpoint_, o corpo do pedido enviado (operações _POST_) ou a estrutura da resposta recebida (operações _GET_).

#v(2em)

#table(
  columns: (auto, auto, 1fr),
  inset: 8pt,
  align: (center, left, left, left),
  fill: (x, y) => if y == 0 { luma(230) } else if calc.odd(y) { luma(248) } else { none },

  [*Método*], [*Endpoint*], [*Descrição*],

  [*POST*], [`/api/atletas`],
  [Regista um novo atleta, validando o NIF e criando a quota inicial.],

  [*GET*], [`/api/atletas/{id}`],
  [Devolve a ficha completa de um atleta específico.],

  [*GET*], [`/api/quotas/pendentes`],
  [Devolve a lista de todas as quotas em atraso ou pendentes.],

  [*POST*], [`/api/quotas/pagar`],
  [Altera o estado de uma quota para "PAGA" e aciona a emissão de recibo.],

  [*GET*], [`/api/eventos/{id}/atletas`],
  [Devolve a lista de atletas convocados para um treino ou jogo.],


  [*POST*], [`/api/eventos/{id}/presencas`],
  [Regista em lote as presenças e faltas de um evento.],
)


#table(
  columns: (auto, auto, 1fr),
  inset: 8pt,
  align: (center, left, left),
  fill: (x, y) => if y == 0 { luma(230) } else if calc.odd(y) { luma(248) } else { none },

  [*Método*], [*Endpoint*], [*Pedido / Resposta*],

  [*POST*], [`/api/atletas`],
  [#text(size: 8pt, fill: luma(120))[_Envia:_] \
  #raw(lang: "json", "{ \"nome\": \"João Silva\", \"dataNasc\": \"2005-03-12\", \"cc\": \"12345678\", \"nif\": \"123456789\", \"email\": \"joao@email.com\", \"contactoEmergencia\": \"912345678\", \"dadosMedicos\": \"Asma\", \"escalaoId\": \"d4e5f6a7-b8c9-...\" }")],

  [*GET*], [`/api/atletas/{id}`],
  [#text(size: 8pt, fill: luma(120))[_Recebe:_] \
  #raw(lang: "json", "{ \"id\": \"d4e5f6a7-b8c9-4d2e-a1f3-0123456789ab\", \"nome\": \"João Silva\", \"dataNasc\": \"2005-03-12\", \"cc\": \"12345678\", \"nif\": \"123456789\", \"email\": \"joao@email.com\", \"contactoEmergencia\": \"912345678\", \"dadosMedicos\": \"Asma\" }")],

  [*GET*], [`/api/quotas/pendentes`],
  [#text(size: 8pt, fill: luma(120))[_Recebe:_] \
  #raw(lang: "json", "[ { \"id\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\", \"atleta\": \"João Silva\", \"valor\": 50.00, \"estado\": \"PENDENTE\" } ]")],

  [*POST*], [`/api/quotas/pagar`],
  [#text(size: 8pt, fill: luma(120))[_Envia:_] \
  #raw(lang: "json", "{ \"idQuota\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\", \"dataPagamento\": \"2025-06-01\", \"valor\": 50.00 }")],

  [*GET*], [`/api/eventos/{id}/atletas`],
  [#text(size: 8pt, fill: luma(120))[_Recebe:_] \
  #raw(lang: "json", "[ { \"id\": \"b2c3d4e5-f6a7-8901-bcde-f01234567890\", \"nome\": \"João Silva\", \"convocado\": true },\n  { \"id\": \"c3d4e5f6-a7b8-9012-cdef-012345678901\", \"nome\": \"Carlos Sousa\", \"convocado\": true } ]")],

  [*POST*], [`/api/eventos/{id}/presencas`],
  [#text(size: 8pt, fill: luma(120))[_Envia:_] \
  #raw(lang: "json", "[ { \"idAtleta\": \"b2c3d4e5-f6a7-8901-bcde-f01234567890\", \"estado\": \"PRESENTE\" },\n  { \"idAtleta\": \"c3d4e5f6-a7b8-9012-cdef-012345678901\", \"estado\": \"FALTA\" } ]")],
)

#prompt-box[
  Com base nos requisitos funcionais e na arquitetura SPA + API REST definida,
  especifica os _endpoints_ principais do sistema BelaVida. Para cada _endpoint_,
  indica o método HTTP, o caminho, a descrição da operação, o perfil autorizado
  e um exemplo de corpo de pedido ou resposta em JSON. Organiza os _endpoints_
  pelos processos de negócio mais críticos: gestão de atletas, quotas e eventos.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial pedia uma lista genérica de _endpoints_
  REST sem contexto de autorização, o que gerou uma especificação desligada do
  modelo RBAC já definido — os _endpoints_ de quotas, por exemplo, não restringiam
  o acesso ao perfil de Staff. Foram necessárias duas iterações de refinamento:
  - *Inclusão do perfil autorizado:* Ao pedir explicitamente que cada _endpoint_
    indicasse o perfil com permissão de acesso, o modelo alinhou automaticamente
    a especificação com as regras do `SecurityConfig`, tornando a tabela rastreável
    ao RF02.
  - *Separação pedido/resposta:* A primeira versão mostrava apenas o método e o
    caminho, sem exemplos de corpo. A instrução de incluir JSON representativo
    forçou o modelo a usar os nomes de campos definidos no modelo de dados em
    português (`nome`, `nif`, `estado`), identificando dois campos que ainda
    estavam em inglês no esboço inicial e que foram corrigidos antes da
    implementação.]
]



== Design de Interfaces

=== Introdução e Princípios de Design

A fase de design de interfaces teve como objetivo traduzir os requisitos funcionais e as decisões arquiteturais previamente definidas numa experiência visual coerente, simples e funcional. Para a prototipagem das maquetes, recorreu-se à ferramenta Figma AI, tirando partido da sua capacidade de geração assistida por inteligência artificial para acelerar a produção dos ecrãs — em linha com a metodologia de desenvolvimento assistido por LLM adotada ao longo de todo o projeto.

O design foi guiado por três princípios fundamentais:

- *Clareza e Foco:* Cada ecrã foi concebido para expor apenas a informação e as ações relevantes para o perfil do utilizador autenticado, evitando a sobrecarga cognitiva.
- *Consistência Visual:* Foi adotado um sistema de cores baseado em verde escuro como cor primária, refletindo a identidade do clube e garantindo uma linguagem visual coerente em toda a plataforma.
- *Responsividade:* A estrutura de navegação lateral (_sidebar_) foi desenhada para se adaptar a diferentes dimensões de ecrã, cumprindo o requisito não funcional RNF01, que exige a acessibilidade da plataforma em dispositivos móveis — condição essencial para o Treinador registar presenças no pavilhão.

O controlo de acessos por perfil (RBAC), definido nos requisitos funcionais, é refletido diretamente na interface: o menu de navegação lateral apresenta apenas as secções às quais cada perfil tem permissão de acesso. Assim, o Treinador não visualiza o módulo de Mensalidades, e o Staff Administrativo não tem acesso à criação de eventos na Agenda.

=== Ecrãs da Aplicação

==== Autenticação

O ecrã de _Login_ é o ponto de entrada único da plataforma. O formulário solicita o endereço de e-mail e a palavra-passe, sendo o utilizador redirecionado automaticamente para o _Dashboard_ correspondente ao seu perfil após validação das credenciais. O design minimalista deste ecrã foi uma escolha deliberada — ao ser a primeira interação com o sistema, pretende-se transmitir simplicidade e confiança.

#figure(
  image("images/login.png", width: 75%),
  caption: [Ecrã de Autenticação]
)

==== Dashboard do Diretor

O _Dashboard_ é o ecrã central do perfil de Direção e materializa diretamente os requisitos US11 e US12. No topo, três cartões de resumo (_KPI cards_) apresentam de forma imediata os indicadores mais críticos: número de atletas ativos, mensalidades pendentes e próximos eventos. Abaixo, a área divide-se em dois painéis: o Relatório Financeiro, com um gráfico circular que ilustra a proporção de quotas pagas e pendentes filtráveis por mês e ano; e o Relatório de Performance e Assiduidade, que lista os atletas com a respetiva percentagem de presenças em treinos e o número de convocações para jogos oficiais.

#figure(
  image("images/dashboarddiretor.png", width: 75%),
  caption: [Dashboard do Diretor — Relatórios financeiro e de assiduidade]
)

==== Gestão de Utilizadores

Acessível exclusivamente ao perfil de Direção, esta secção implementa o requisito RF01. A listagem apresenta todos os funcionários registados com o seu nome, e-mail, perfil e estado. O Diretor pode criar um novo utilizador através do botão "Novo Utilizador" ou desativar o acesso de um funcionário existente. O próprio Diretor não possui botão de desativação, prevenindo a eliminação acidental da conta de administração do sistema.

#figure(
  image("images/utilizadores.png", width: 75%),
  caption: [Ecrã de Gestão de Utilizadores — exclusivo do perfil Diretor]
)

O formulário de criação de conta surge de forma inline na mesma página, 
solicitando o Nome Completo, E-mail, Perfil de Permissões e uma Palavra-passe 
Temporária, garantindo que o novo funcionário consegue aceder imediatamente ao 
sistema. Esta abordagem evita a navegação para uma página separada, mantendo o 
contexto da listagem visível durante o preenchimento.

#figure(
  image("images/novo_utilizador.png", width: 75%),
  caption: [Formulário de criação de novo utilizador — inline na página de Gestão de Utilizadores]
)

==== Gestão de Atletas

Este módulo, acessível ao Staff Administrativo, implementa os requisitos RF03, RF04 e RF05. A listagem principal apresenta os atletas com nome, data de nascimento, NIF e estado, acompanhada de uma barra de pesquisa por Nome ou NIF. A separação por abas entre "Ativos" e "Inativos (Histórico)" materializa o mecanismo de _Soft Delete_ definido no RF05: os atletas desativados deixam de aparecer nas operações diárias, mas o seu registo histórico é preservado e consultável.

#figure(
  image("images/atletas.png", width: 75%),
  caption: [Ecrã de Gestão de Atletas com separação entre Ativos e Histórico]
)

O formulário de registo de um novo atleta apresenta todos os campos definidos 
no requisito RF03: Nome Completo, Data de Nascimento, Cartão de Cidadão, NIF, 
E-mail, Contacto de Emergência e um campo de texto livre para Dados Médicos 
Relevantes (alergias, lesões crónicas, entre outros). Todos os campos, à exceção 
dos dados médicos, são obrigatórios, e o sistema atribui automaticamente o estado 
"Ativo" ao atleta após a gravação.

#figure(
  image("images/novo_atleta.png", width: 75%),
  caption: [Formulário de registo de novo atleta com campos obrigatórios e dados médicos]
)

==== Gestão de Mensalidades

O módulo financeiro, acessível ao Staff Administrativo, implementa o requisito RF06. A listagem agrupa as mensalidades por atleta: cada entrada representa um atleta com quotas pendentes, apresentando de forma imediata um resumo dos meses em falta com código de cores — vermelho para as quotas em atraso (meses anteriores não liquidados) e amarelo para as pendentes (mês corrente). Ao expandir a entrada de um atleta, o Staff acede à lista detalhada de cada período em dívida com o respetivo estado individual. Para cada mensalidade, estão disponíveis duas ações diretas: "Cobrar (Email)", que aciona o envio da notificação automática via SMTP, e "Marcar Paga", que regista o recebimento do pagamento. Esta organização por atleta evita a duplicação visual de entradas e reduz o risco de registar erroneamente o pagamento de um mês errado quando um atleta acumula vários meses em atraso.

#figure(
  image("images/mensalidades.png", width: 75%),
  caption: [Ecrã de Gestão de Mensalidades com estados e ações de cobrança]
)

==== Agenda e Ocorrências

O módulo de Agenda, acessível ao Treinador, implementa os requisitos RF07, RF08, RF09 e RF13. Os eventos são apresentados numa lista cronológica, com identificação visual do tipo de evento — "Treino" em verde e "Jogo" em cinzento — e indicação da hora e local. Cada evento apresenta ações contextuais: os treinos dispõem do botão "Presenças", que abre a folha de marcação de assiduidade; os jogos apresentam o botão "Convocatória", que permite ao Treinador selecionar os atletas convocados com base nos dados de assiduidade recentes, e o botão "Resultado", que permite registar o marcador final após o jogo ter decorrido.

#figure(
  image("images/agenda.png", width: 75%),
  caption: [Ecrã de Agenda e Ocorrências com distinção entre Treinos e Jogos]
)

A criação de um novo evento é realizada através de um formulário que surge no 
topo da página de Agenda, com os campos Tipo de Evento (Treino ou Jogo), Data, 
Hora e Local. A listagem de eventos existentes permanece visível abaixo do 
formulário, permitindo ao Treinador confirmar de imediato que o novo evento não 
conflitua com ocorrências já agendadas.

#figure(
  image("images/novo_evento.png", width: 75%),
  caption: [Formulário de criação de novo evento — inline na Agenda]
)

A folha de registo de presenças é acedida diretamente a partir de um evento do 
tipo "Treino" na Agenda. O ecrã apresenta o cabeçalho do evento com data, hora 
e local, seguido da listagem de todos os atletas ativos. Para cada atleta, o 
Treinador seleciona "Presente" ou "Faltou", com realce visual imediato: o botão 
ativo fica a verde para presenças e a vermelho para faltas. O ecrã inclui ainda 
um campo de justificação de falta por atleta, permitindo registar o motivo da 
ausência (por exemplo, lesão ou doença), informação que fica guardada no 
histórico individual. As alterações são gravadas através do botão "Gravar 
Alterações" no topo do ecrã.

#figure(
  image("images/presencas.png", width: 75%),
  caption: [Ecrã de Registo de Presenças — acessível a partir de um evento de Treino]
)

A página de convocatória é acedida a partir de um evento do tipo "Jogo" na 
Agenda. O ecrã apresenta a listagem completa de atletas ativos com a coluna 
"Faltas (Últimos 7 dias)", que exibe um aviso visual a vermelho para os atletas 
com faltas recentes, permitindo ao Treinador tomar decisões baseadas em dados 
concretos de assiduidade. A seleção dos convocados é feita individualmente 
através de uma caixa de seleção por atleta, e o contador no topo do painel 
("3 / 14") atualiza-se em tempo real, impedindo a gravação caso o limite máximo 
de 14 convocados seja ultrapassado. Após fechar a lista, o Treinador pode 
acionar o envio da notificação por e-mail a todos os convocados através do botão 
"Enviar E-mail", materializando o requisito RF10. O botão "Exportar CSV" permite 
ainda guardar a convocatória num formato externo para arquivo.

#figure(
  image("images/convocatoria.png", width: 75%),
  caption: [Ecrã de Convocatória de Jogo com indicadores de assiduidade e envio de e-mail]
)

= Implementação e Desenvolvimento Assistido por LLM


== Configuração do Ambiente de Trabalho

Antes de iniciar a implementação, foi necessário configurar o ambiente de desenvolvimento. O sistema foi dividido em dois projetos independentes, em linha com a arquitetura Cliente-Servidor desacoplada definida na Fase 2:

- *Frontend:* aplicação React com TypeScript e Tailwind CSS, criada com Vite como ferramenta de build.
- *Backend:* API REST em Java com Spring Boot 3.5, gerida com Gradle.
- *Base de Dados:* PostgreSQL alojado no Supabase, com autenticação integrada via Supabase Auth.

A separação clara entre os dois projetos foi uma decisão deliberada — permite que o frontend e o backend sejam desenvolvidos, testados e executados de forma independente, e facilita a futura adoção de uma aplicação móvel sem alterações ao servidor.

#prompt-box[
  Quero configurar um projeto React com TypeScript e Tailwind CSS usando Vite. Quais os passos necessários e como instalo o Tailwind v3 para garantir compatibilidade com código gerado pelo Figma AI?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O prompt inicial não especificava a versão do Tailwind, o que resultou na instalação da versão 4, incompatível com o código gerado pelo Figma AI. Após identificar o problema, foi necessário forçar a instalação da versão 3 (`tailwindcss\@3`), o que resolveu os conflitos de configuração.]
]

=== Configuração da Base de Dados

A base de dados foi criada no Supabase através do SQL Editor, com o seguinte script que define todas as tabelas e restrições do sistema:

#prompt-box[
  Com base no diagrama de classes definido na Fase 2, gera o script SQL para criar todas as tabelas necessárias no Supabase PostgreSQL. Inclui as chaves primárias, chaves estrangeiras, restrições de unicidade e valores por omissão.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerou um script com tipos de dados incompatíveis com o PostgreSQL. Após iteração, foram corrigidos os tipos (`uuid` com `gen\_random\_uuid()`, `timestamp with time zone`) e adicionadas as restrições de integridade referencial (`references`) e de domínio (`check`). O script final foi validado no Supabase antes de avançar para a implementação do backend.]
]

```sql
-- Tabela de utilizadores (ligada ao sistema de auth do Supabase)
create table public.utilizadores (
  id uuid references auth.users(id) on delete cascade primary key,
  nome text not null,
  email text not null unique,
  perfil text not null check (perfil in ('diretor', 'staff', 'treinador')),
  ativo boolean not null default true,
  criado_em timestamp with time zone default now()
);

-- Tabela de escalões (criada antes de atletas e eventos que a referenciam)
create table public.escaloes (
  id uuid primary key default gen_random_uuid(),
  nome text not null unique,
  descricao text,
  ativo boolean not null default true,
  criado_em timestamp with time zone default now()
);

-- Tabela de atletas
create table public.atletas (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  data_nascimento date not null,
  cc text not null unique,
  nif text not null unique,
  email text not null,
  contacto_emergencia text not null,
  dados_medicos text,
  escalao_id uuid references public.escaloes(id) not null,
  ativo boolean not null default true,
  criado_em timestamp with time zone default now()
);

-- Tabela de quotas
create table public.quotas (
  id uuid primary key default gen_random_uuid(),
  atleta_id uuid references public.atletas(id) not null,
  periodo text not null,
  valor numeric(10,2) not null default 50.00,
  estado text not null check (estado in ('pendente', 'paga', 'atraso'))
    default 'pendente',
  data_pagamento date,
  notificado_em timestamp with time zone,
  criado_em timestamp with time zone default now()
);

-- Tabela de eventos
create table public.eventos (
  id uuid primary key default gen_random_uuid(),
  tipo text not null check (tipo in ('treino', 'jogo')),
  data date not null,
  hora time not null,
  local text not null,
  adversario text,
  escalao_id uuid references public.escaloes(id) not null,
  criado_em timestamp with time zone default now()
);

-- Tabela de presenças
create table public.presencas (
  id uuid primary key default gen_random_uuid(),
  evento_id uuid references public.eventos(id) not null,
  atleta_id uuid references public.atletas(id) not null,
  estado text not null check (estado in ('presente', 'faltou')),
  justificacao text,
  criado_em timestamp with time zone default now(),
  unique(evento_id, atleta_id)
);

-- Tabela de convocatórias
create table public.convocatorias (
  id uuid primary key default gen_random_uuid(),
  evento_id uuid references public.eventos(id) not null,
  atleta_id uuid references public.atletas(id) not null,
  notificado boolean default false,
  criado_em timestamp with time zone default now(),
  unique(evento_id, atleta_id)
);

-- Tabela de resultados de jogos
create table public.resultados (
  id uuid primary key default gen_random_uuid(),
  evento_id uuid references public.eventos(id) not null unique,
  sets_belavida int not null,
  sets_adversario int not null,
  criado_em timestamp with time zone default now()
);

-- Tabela de sets individuais
create table public.sets_jogo (
  id uuid primary key default gen_random_uuid(),
  resultado_id uuid references public.resultados(id) not null,
  numero_set int not null,
  pontos_belavida int not null,
  pontos_adversario int not null
);
```

As tabelas foram desenhadas com base nos seguintes princípios:

- *Integridade referencial:* todas as relações entre tabelas são garantidas por chaves estrangeiras com `references`, impedindo registos órfãos.
- *Restrições de domínio:* os campos com valores fixos (como `perfil`, `estado` e `tipo`) usam `check` constraints para garantir que apenas valores válidos são inseridos.
- *Soft Delete:* a tabela `atletas` tem um campo `ativo` em vez de eliminação física, preservando o histórico de pagamentos e presenças.
- *Unicidade composta:* as tabelas `presencas` e `convocatorias` têm restrições `unique(evento_id, atleta_id)` para impedir registos duplicados ao nível da base de dados, independentemente da validação aplicada no backend.
- *Normalização dos resultados:* os resultados dos jogos foram divididos em duas tabelas (`resultados` e `sets\_jogo`) para permitir queries analíticas sobre os dados históricos e respeitar as boas práticas de normalização relacional.

== Ponto de Partida: Figma AI

Para acelerar o desenvolvimento da interface gráfica, recorreu-se ao *Figma AI* — uma funcionalidade de geração de código assistida por inteligência artificial integrada na ferramenta de prototipagem Figma. A interação com o Figma AI não se baseia num prompt de texto livre, mas sim na submissão do documento de requisitos e dos protótipos de _wireframe_ da Fase 2, a partir dos quais o modelo gerou automaticamente o código React correspondente, incluindo a estrutura de páginas, componentes de interface e estilos Tailwind CSS.

#prompt-box[
  _(Entrada submetida ao Figma AI)_ Documento de requisitos funcionais do Clube Desportivo BelaVida, incluindo os três perfis de utilizador (Direção, Staff Administrativo, Treinador), os módulos funcionais identificados (gestão de atletas, agenda de eventos, convocatórias, presenças e quotas) e os _wireframes_ produzidos na Fase 2.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O Figma AI não recebe um _prompt_ de texto no sentido tradicional — a "instrução" é o próprio documento de design submetido na plataforma. O modelo gerou código React funcional para as páginas principais do sistema (Login, Dashboard, Atletas, Agenda, Detalhes de Evento e Gestão de Utilizadores), com estilos Tailwind CSS coerentes e uma estrutura de componentes razoável. O principal valor desta abordagem foi eliminar a fase de scaffolding do frontend — o ponto de partida foi um sistema visualmente completo em vez de um projeto em branco. As limitações identificadas (dados simulados, autenticação fictícia, nomes em inglês) eram esperadas e foram tratadas como trabalho de integração na Fase 3.]
]

O código gerado serviu como base sólida, cobrindo a estrutura visual das páginas principais. Durante a Fase 3, o desenvolvimento evoluiu de forma incremental sobre essa base, com as seguintes adições face ao que o Figma AI tinha gerado:

- *Associação de Escalões:* integração do seletor de escalão no formulário de atleta e filtragem automática por categoria nos módulos de presenças e convocatórias, não prevista nos _wireframes_ iniciais mas identificada como necessária durante a implementação.
- *Mensalidades (Billing):* a página de quotas foi reformulada para uma vista em acordeão agrupada por atleta, substituindo a lista plana gerada pelo Figma AI, que se revelou confusa quando um atleta tinha múltiplos meses em atraso.
- *Integração real com o backend:* todos os dados simulados foram substituídos por chamadas à API REST, com tratamento de estados de carregamento e erro.
- *Autenticação com Supabase:* o fluxo de login fictício foi substituído pela autenticação real com JWT, propagação de perfil e proteção de rotas por RBAC.
- *Controlo de acesso por perfil:* as restrições de navegação (redirecionamentos, ocultação de elementos) foram implementadas com base nos perfis definidos no SRS.

A revisão e adaptação do código gerado pelo Figma AI, bem como a adição das funcionalidades acima, constituíram uma parte significativa do trabalho da Fase 3.

// =============================================================
// FASE 3 — IMPLEMENTAÇÃO DO BACKEND (VERSÃO MISTA FINAL)
// Substitui toda a secção == Implementação do Backend
// e == Integração Frontend-Backend existentes
// =============================================================

== Implementação do Backend

=== Estrutura do Projeto

O _backend_ foi organizado em quatro camadas distintas, cada uma com uma responsabilidade bem definida. Esta separação é uma das boas práticas mais importantes no desenvolvimento de _software_ — quando cada componente faz apenas uma coisa, o código torna-se mais fácil de entender, modificar e testar.

#block(
  fill: rgb("#F8F9FA"),
  stroke: 1pt + rgb("#DEE2E6"),
  radius: 4pt,
  inset: 12pt,
  width: 100%,
)[
  #text(font: "Courier New", size: 9pt)[
    src/main/java/pt/belavida/api/ \
    #h(1.5em) model/ #h(3em) ← entidades (tabelas da base de dados) \
    #h(1.5em) repository/ #h(1.3em) ← acesso à base de dados \
    #h(1.5em) service/ #h(2.7em) ← lógica de negócio \
    #h(1.5em) controller/ #h(1.6em) ← endpoints REST
  ]
]

A camada `model/` contém as classes Java que representam as tabelas da base de dados, anotadas com `@Entity` para mapeamento automático ao PostgreSQL. A camada `repository/` usa Spring Data JPA, que gera automaticamente o SQL a partir do nome dos métodos — por exemplo, `findByAtivoAndEscalao(true, escalao)` é convertido em `SELECT * FROM atletas WHERE ativo = true AND escalao_id = ?` sem escrever uma linha de SQL. A camada `service/` concentra toda a lógica de negócio, validações e regras de domínio. Os _controllers_ apenas recebem o pedido HTTP, delegam ao _service_ correspondente e devolvem a resposta JSON — nunca contêm lógica de negócio.

O fluxo de um pedido segue sempre a mesma direção:

#block(
  fill: rgb("#F8F9FA"),
  stroke: 1pt + rgb("#DEE2E6"),
  radius: 4pt,
  inset: 12pt,
  width: 100%,
)[
  #align(center)[
    #text(font: "Courier New", size: 9pt)[
      Frontend #sym.arrow Controller #sym.arrow Service #sym.arrow Repository #sym.arrow Base de Dados \
      #h(13.5em) #sym.arrow.l (resposta JSON)
    ]
  ]
]

Esta separação reflete diretamente a especificação da API REST da Fase 2 — cada _endpoint_ documentado tem um _controller_, um _service_ e um _repository_ correspondentes. Esta estrutura foi imposta ao LLM desde o início e mantida em todas as iterações.

=== Módulo de Atletas

O módulo de atletas foi o primeiro a ser implementado por ser a base de todos os outros — convocatórias, presenças e quotas dependem todos da entidade `Atleta`. Implementa as operações CRUD completas, com validações de unicidade de NIF e CC, e adota o padrão de _Soft Delete_ para a desativação de atletas.

#prompt-box[
  Com base no modelo de dados definido na Fase 2, implementa o `AtletaService` em Spring Boot. Preciso de: listar atletas ativos e inativos, registar um novo atleta com validação de NIF e CC únicos, editar dados, e desativar com _soft delete_. O atleta pertence obrigatoriamente a um escalão. Usa injeção de dependências pelo construtor.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A primeira versão gerada estava funcionalmente correta mas com dois problemas. O método `atualizar()` permitia alterar o NIF e o CC — identificadores fiscais imutáveis cuja alteração comprometeria o histórico financeiro. O _prompt_ foi refinado para restringir `atualizar()` a nome, contactos, dados médicos e escalão. Faltava também o método `listarAtivosPorEvento()`, essencial para o módulo de presenças: ao abrir uma folha de treino, o treinador deve ver apenas os atletas do escalão desse evento, não todos os do clube.]
]

O método `registar()` concentra três validações em sequência antes de criar o registo. Um detalhe importante é a criação automática da quota do mês atual, que não estava no _prompt_ inicial e surgiu numa segunda iteração: sem ela, um atleta registado a 15 de abril ficaria sem mensalidade até ao dia 1 de maio, quando o _scheduler_ correria.

```java
public Atleta registar(Atleta atleta) {
    if (atletaRepository.existsByNif(atleta.getNif()))
        throw new IllegalArgumentException("Já existe um atleta com este NIF.");
    if (atletaRepository.existsByCc(atleta.getCc()))
        throw new IllegalArgumentException("Já existe um atleta com este CC.");
    if (atleta.getEscalao() == null || atleta.getEscalao().getId() == null)
        throw new IllegalArgumentException("Escalão é obrigatório.");

    Escalao escalao = escalaoRepository.findById(atleta.getEscalao().getId())
        .orElseThrow(() -> new IllegalArgumentException("Escalão não encontrado."));
    atleta.setEscalao(escalao);
    atleta.setAtivo(true);
    atleta.setCriadoEm(LocalDate.now());
    Atleta novoAtleta = atletaRepository.save(atleta);

    // Criação automática da quota do mês atual — adicionada na 2.ª iteração
    String periodo = LocalDate.now().getYear() + "-" +
                    String.format("%02d", LocalDate.now().getMonthValue());
    Quota quota = new Quota();
    quota.setAtleta(novoAtleta);
    quota.setPeriodo(periodo);
    quota.setValor(BusinessConstants.QUOTA_VALOR_PADRAO);
    quota.setEstado(EstadoQuota.pendente);
    quota.setCriadoEm(LocalDate.now());
    quotaRepository.save(quota);

    // E-mail de boas-vindas enviado após persistência — adicionado na 3.ª iteração
    emailService.enviarBoasVindas(novoAtleta.getEmail(), novoAtleta.getNome());

    return novoAtleta;
}
```

O `atualizar()` foi deliberadamente restrito aos campos mutáveis, excluindo NIF e CC. O _soft delete_ é implementado num único método que altera apenas o campo `ativo` para `false`, preservando automaticamente todo o histórico de quotas e presenças, pois as tabelas referenciadas não são afetadas:

```java
public void desativar(UUID id) {
    Atleta atleta = atletaRepository.findById(id)
        .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
    atleta.setAtivo(false);
    atletaRepository.save(atleta);
}
```

O método `listarAtivosPorEvento()` surgiu de uma iteração posterior. Em vez de receber o ID do escalão diretamente, recebe o ID do evento e navega até ao escalão através da relação JPA — garantindo que a filtragem é sempre coerente com o contexto do evento e não depende do _frontend_ enviar o escalão correto:

```java
public List<Atleta> listarAtivosPorEvento(UUID eventoId) {
    Evento evento = eventoRepository.findById(eventoId)
        .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
    return atletaRepository.findByAtivoAndEscalao(true, evento.getEscalao());
}
```

#prompt-box[
  O `listarAtivosPorEvento` está a devolver todos os atletas ativos, não apenas os do escalão do evento. O repositório tem `findByAtivoAndEscalao` mas não sei como obter o escalão a partir do evento sem fazer uma _query_ separada.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[Este foi um _prompt_ de diagnóstico — o código corria sem erros mas devolvia resultados incorretos. O Claude Code mostrou que `evento.getEscalao()` devolve o objeto `Escalao` diretamente (a relação JPA já estava carregada pelo `findById` anterior), podendo ser passado diretamente ao `findByAtivoAndEscalao` sem custo adicional. A lição foi que o JPA permite navegar nas relações em memória após o primeiro carregamento, sem _queries_ adicionais.]
]

=== Módulo de Convocatórias

O `ConvocatoriaService` concentra a regra de negócio mais crítica do módulo desportivo. A principal decisão de _design_ — como lidar com re-submissões de convocatórias — não estava no _prompt_ inicial e emergiu durante os testes.

#prompt-box[
  Implementa `registarEmLote` no `ConvocatoriaService`. Recebe o ID de um evento e uma lista de IDs de atletas. Valida que o evento é do tipo jogo e que a lista não excede 14 atletas. O treinador pode atualizar a convocatória antes do jogo — como lidar com re-submissões?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[Ao testar o _endpoint_, ao submeter uma segunda convocatória para o mesmo jogo o sistema criava registos duplicados, violando a restrição `UNIQUE(evento_id, atleta_id)` da base de dados. O Claude Code sugeriu duas abordagens — _upsert_ individual ou _delete_ + _reinsert_ em bloco. Foi escolhida a segunda por ser mais simples e transacionalmente mais segura: apaga toda a convocatória existente e regrava a nova lista completa, sem risco de inconsistências parciais.]
]

```java
public void registarEmLote(UUID eventoId, List<UUID> atletaIds) {
    Evento evento = eventoRepository.findById(eventoId)
        .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

    if (evento.getTipo() != TipoEvento.jogo)
        throw new IllegalArgumentException(
            "Só é possível criar convocatórias para jogos oficiais.");
    if (atletaIds.size() > BusinessConstants.CONVOCATORIA_MAX_ATLETAS)
        throw new IllegalArgumentException(
            "Não é possível convocar mais de 14 atletas.");

    // Delete + reinsert — permite atualização segura da convocatória
    convocatoriaRepository.deleteAll(convocatoriaRepository.findByEvento(evento));

    List<Convocatoria> novas = new ArrayList<>();
    for (UUID atletaId : atletaIds) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        Convocatoria c = new Convocatoria();
        c.setEvento(evento);
        c.setAtleta(atleta);
        c.setNotificado(false); // reposto a false em cada re-submissão — deliberado
        c.setCriadoEm(LocalDate.now());
        novas.add(c);
    }
    convocatoriaRepository.saveAll(novas);
}
```

O campo `notificado` é reposto a `false` em cada re-submissão deliberadamente: se o treinador alterar a lista após ter enviado notificações, os novos convocados precisam de ser notificados e os removidos deixam de o ser. A notificação é sempre uma ação explícita, nunca automática.

=== Módulo de Quotas e Scheduler

O módulo financeiro foi o mais iterado ao longo do desenvolvimento, com três decisões de _design_ que emergiram progressivamente.

==== Transição Automática para o Estado `atraso`

O modelo de dados definia três estados (`pendente`, `paga`, `atraso`), mas a transição para `atraso` não estava implementada — as quotas ficavam em `pendente` indefinidamente, tornando impossível distinguir uma quota do mês atual de uma em atraso há três meses. Isto comprometia a utilidade do _dashboard_ do Diretor.

#prompt-box[
  O _dashboard_ do Diretor mostra quotas pendentes mas não distingue as do mês atual das de meses anteriores. Preciso de marcar automaticamente as quotas `pendente` de períodos anteriores como `atraso`. Onde faço isto — no _scheduler_, no _service_, ou em ambos? Qual a sequência correta?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O Claude Code recomendou implementar a transição no _service_ (método `marcarAtrasosAnteriores`) e chamá-lo no início do _scheduler_ mensal, _antes_ de criar as novas quotas. A ordem é deliberada: primeiro marcam-se os atrasos do mês anterior, depois criam-se as quotas do mês atual — garantindo que nunca há ambiguidade temporal. O _prompt_ perguntava "onde" em vez de "como", o que levou o modelo a explicar a sequência correta antes de gerar código.]
]

```java
// QuotaService — usa comparação lexicográfica: "2026-03" < "2026-04"
public void marcarAtrasosAnteriores(String periodoAtual) {
    List<Quota> emAtraso = quotaRepository
        .findByEstadoAndPeriodoLessThan(EstadoQuota.pendente, periodoAtual);
    emAtraso.forEach(q -> q.setEstado(EstadoQuota.atraso));
    quotaRepository.saveAll(emAtraso);
}

// QuotaScheduler — ordem das operações é crítica
@Scheduled(cron = "0 0 0 1 * *")
public void gerarQuotasMensais() {
    String periodo = LocalDate.now().getYear() + "-" +
                    String.format("%02d", LocalDate.now().getMonthValue());
    quotaService.marcarAtrasosAnteriores(periodo); // 1.º: marca atrasos
    for (Atleta atleta : atletaRepository.findByAtivo(true)) {
        quotaService.criarSeNaoExistir(atleta.getId(), periodo, BusinessConstants.QUOTA_VALOR_PADRAO); // 2.º: cria novas
    }
}
```

A comparação `periodoLessThan` funciona porque o formato `AAAA-MM` permite ordenação lexicográfica direta — o PostgreSQL trata `"2026-03" < "2026-04"` corretamente com um simples `WHERE periodo < ?`. O `listarPendentes()` combina os dois estados numa lista única para que o _dashboard_ mostre todos os incumprimentos, independentemente do estado exato.

==== Prevenção de Quotas Duplicadas

Ao reiniciar a aplicação várias vezes durante o desenvolvimento, o `@PostConstruct` criava quotas duplicadas para o mesmo atleta no mesmo período, violando a integridade dos dados.

#prompt-box[
  O `@PostConstruct` está a criar quotas duplicadas cada vez que reinicio o servidor. Como evito isso sem apagar as quotas já existentes?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O Claude Code sugeriu separar dois contratos distintos no serviço: o método `criar()`, que lança `IllegalArgumentException` para duplicados e é usado pela API (o controller converte-a em HTTP 400), e um método `criarSeNaoExistir()` para uso exclusivo do _scheduler_, que verifica a existência antes de inserir e simplesmente retorna se a quota já existir — sem exceção, porque a situação é esperada e não é um erro. A alternativa `INSERT ... ON CONFLICT DO NOTHING` diretamente no SQL foi descartada por quebrar o princípio de manter a lógica de negócio na camada de _service_.]
]

```java
// Usado pela API — lança exceção se duplicado (controller converte em HTTP 400)
public Quota criar(UUID atletaId, String periodo, Double valor) {
    Atleta atleta = atletaRepository.findById(atletaId)
        .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

    if (quotaRepository.existsByAtletaAndPeriodo(atleta, periodo))
        throw new IllegalArgumentException(
            "Já existe uma quota para este atleta neste período.");

    Quota quota = new Quota();
    quota.setAtleta(atleta);
    quota.setPeriodo(periodo);
    quota.setValor(valor != null ? valor : BusinessConstants.QUOTA_VALOR_PADRAO);
    quota.setEstado(EstadoQuota.pendente);
    quota.setCriadoEm(LocalDate.now());
    return quotaRepository.save(quota);
}

// Usado pelo scheduler — retorna sem erro se já existir (comportamento esperado)
public void criarSeNaoExistir(UUID atletaId, String periodo, Double valor) {
    Atleta atleta = atletaRepository.findById(atletaId)
        .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

    if (quotaRepository.existsByAtletaAndPeriodo(atleta, periodo))
        return;

    Quota quota = new Quota();
    quota.setAtleta(atleta);
    quota.setPeriodo(periodo);
    quota.setValor(valor != null ? valor : BusinessConstants.QUOTA_VALOR_PADRAO);
    quota.setEstado(EstadoQuota.pendente);
    quota.setCriadoEm(LocalDate.now());
    quotaRepository.save(quota);
}
```

==== `@PostConstruct` como Mecanismo de Sincronização

O `@PostConstruct` garante que, ao arrancar a aplicação, as quotas do mês atual já existem para todos os atletas ativos. Em produção com dados reais não tem efeito visível — as quotas já existem — mas é crítico num ambiente de desenvolvimento com base de dados limpa. Foi também exposto como _endpoint_ manual `POST /api/quotas/gerar`, essencial durante o desenvolvimento para testar o sistema com dados reais sem esperar pelo dia 1 do mês seguinte.

```java
@PostConstruct
public void inicializar() {
    gerarQuotasMesAtual();
}

public void gerarQuotasMesAtual() {
    List<Atleta> atletas = atletaRepository.findByAtivo(true);
    String periodo = LocalDate.now().getYear() + "-" +
                    String.format("%02d", LocalDate.now().getMonthValue());
    for (Atleta atleta : atletas) {
        quotaService.criarSeNaoExistir(atleta.getId(), periodo, BusinessConstants.QUOTA_VALOR_PADRAO);
    }
}
```

=== Integridade Transacional com `@Transactional`

Ao longo da implementação dos módulos, identificou-se que várias operações
envolvem múltiplas escritas na base de dados que devem ser tratadas como
uma unidade atómica: ou todas as operações são concluídas com sucesso, ou
nenhuma é persistida. Sem este mecanismo, uma falha a meio de uma sequência
de escritas deixaria a base de dados num estado inconsistente — com dados
parcialmente gravados e sem possibilidade de recuperação automática.

Para garantir esta atomicidade, foi aplicada a anotação `@Transactional`
do Spring Framework nos métodos dos _services_ que envolvem múltiplas
operações dependentes entre si. Esta anotação instrui o Spring a gerir
uma transação de base de dados que engloba todas as operações do método:
se qualquer passo lançar uma exceção não verificada (_unchecked exception_),
o Spring reverte automaticamente todas as escritas já efetuadas no âmbito
dessa transação (_rollback_), sem necessidade de código de tratamento manual.

// Os métodos anotados cobrem os cenários de escrita composta mais críticos
// do sistema:

// - *`AtletaService.registar()`* — cria a ficha do atleta e, de seguida,
//   cria automaticamente a quota pendente do mês atual. Se a gravação da
//   quota falhar (por exemplo, por violação de unicidade), o atleta não
//   fica registado sem mensalidade associada.

// - *`AtletaService.desativar()`* — altera o estado do atleta para
//   `Inativo` e remove-o de todas as listas operacionais. A atomicidade
//   garante que o atleta não fica num estado intermédio visível em algumas
//   vistas mas não noutras.

// - *`ConvocatoriaService.registarEmLote()`* — apaga a convocatória
//   anterior e regrava a nova lista completa. Sem transação, uma falha
//   a meio do ciclo de inserção deixaria o jogo sem convocatória ou com
//   uma lista incompleta.

// - *Métodos do `QuotaService`* — operações como `marcarPaga()` e
//   `marcarAtrasosAnteriores()` alteram o estado de múltiplas quotas
//   em sequência. A transação garante que todas as transições de estado
//   são aplicadas ou nenhuma o é.

O exemplo seguinte ilustra a aplicação no método `registar()` do
`AtletaService`, onde a criação do atleta e a criação da quota
constituem uma única unidade de trabalho:

```java
@Transactional
public Atleta registar(Atleta atleta) {
    if (atletaRepository.existsByNif(atleta.getNif()))
        throw new IllegalArgumentException("Já existe um atleta com este NIF.");
    if (atletaRepository.existsByCc(atleta.getCc()))
        throw new IllegalArgumentException("Já existe um atleta com este CC.");
    if (atleta.getEscalao() == null || atleta.getEscalao().getId() == null)
        throw new IllegalArgumentException("Escalão é obrigatório.");

    Escalao escalao = escalaoRepository.findById(atleta.getEscalao().getId())
        .orElseThrow(() -> new IllegalArgumentException("Escalão não encontrado."));
    atleta.setEscalao(escalao);
    atleta.setAtivo(true);
    atleta.setCriadoEm(LocalDate.now());
    Atleta novoAtleta = atletaRepository.save(atleta);

    String periodo = LocalDate.now().getYear() + "-" +
                    String.format("%02d", LocalDate.now().getMonthValue());
    Quota quota = new Quota();
    quota.setAtleta(novoAtleta);
    quota.setPeriodo(periodo);
    quota.setValor(BusinessConstants.QUOTA_VALOR_PADRAO);
    quota.setEstado(EstadoQuota.pendente);
    quota.setCriadoEm(LocalDate.now());
    quotaRepository.save(quota); // falha aqui -> rollback do save do atleta
    emailService.enviarBoasVindas(novoAtleta.getEmail(), novoAtleta.getNome());
    return novoAtleta;
}
```

Esta alteração foi feita a todos os métodos considerados necessários, isto é, aqueles que cobrem alguma operação crítica do sistema.

#prompt-box[
  Ao longo de todo o código, temos vários métodos que, ou fazem operações seguidas ou cujas operações não podem falhar. Sei que existe o método Transacrional do Spring Boot. Consideras que seja adequado para tornar estas operações atómicas. Se a resposta for negativa explica-me o porque, se for positiva, segue para a implementação e explicação do porque.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial perguntava apenas "como usar
  transações em Spring Boot", ao qual o modelo respondia com uma
  explicação genérica sobre `@Transactional`. A reformulação para
  descrever o problema concreto — duas escritas dependentes onde a
  falha da segunda não deve deixar a primeira persistida — levou o
  modelo a explicar a semântica de _rollback_ automático em exceções
  não verificadas e a identificar os restantes métodos do sistema que
  apresentavam o mesmo padrão de escrita composta.]
]

=== Notificações por E-mail e Geração de PDF

==== Evolução de `SimpleMailMessage` para `MimeMessage`

A primeira implementação do `EmailService` usava `SimpleMailMessage` para todos os tipos de e-mail — a API mais simples do Spring Mail, que cobre texto puro. O problema surgiu ao implementar o recibo de pagamento: era necessário anexar um ficheiro PDF, e o `SimpleMailMessage` não suporta anexos.

#prompt-box[
  Quero implementar envio de e-mails em Spring Boot com JavaMail via SMTP do Gmail. Preciso de três tipos de e-mail: aviso de quota pendente (texto simples), recibo de pagamento (com PDF em anexo) e convocatória para jogo. Como estruturo o `EmailService` e como configuro o `application.properties`?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial gerou um serviço que usava `SimpleMailMessage` para todos os casos. O Claude Code explicou que `MimeMessage` com `MimeMessageHelper(message, true)` — o parâmetro `true` ativa o modo _multipart_ MIME — é necessário para enviar anexos. `ByteArrayDataSource` converte o `byte[]` do PDF num `DataSource` que o `addAttachment` aceita. Os métodos `enviarCobranca` e `enviarConvocatoria` mantiveram o `SimpleMailMessage` por serem texto simples — usar a API mais complexa onde não é necessário seria complexidade injustificada. Foi também discutida a alternativa de notificações por SMS, descartada pelos custos recorrentes de API. Numa iteração posterior foi adicionado um quarto método, `enviarBoasVindas`, invocado automaticamente pelo `AtletaService.registar()` após a criação do atleta e da sua primeira quota — garantindo que o novo membro recebe confirmação da inscrição sem qualquer ação manual do Staff.]
]

Os dois tipos de mensagem coexistem no mesmo `EmailService`, cada um com a API adequada:

```java
// Texto simples — SimpleMailMessage é suficiente
public void enviarCobranca(String destinatario, String nomeAtleta, String periodo) {
    SimpleMailMessage message = new SimpleMailMessage();
    message.setTo(destinatario);
    message.setSubject("Clube BelaVida — Mensalidade Pendente");
    message.setText("Olá,\n\nEste é um lembrete de que a mensalidade de " +
        nomeAtleta + " referente ao período " + periodo + " está pendente...");
    mailSender.send(message);
}

// Com PDF em anexo — requer MimeMessage multipart
public void enviarRecibo(String destinatario, String nomeAtleta, String nifAtleta,
                          String periodo, Double valor, String dataPagamento) {
    try {
        MimeMessage message = mailSender.createMimeMessage();
        MimeMessageHelper helper = new MimeMessageHelper(message, true); // true = multipart
        helper.setTo(destinatario);
        helper.setSubject("Clube BelaVida — Recibo de Pagamento");
        helper.setText("Olá " + nomeAtleta + ",\n\nO pagamento de " + periodo +
            " foi registado. Segue o recibo em anexo.");
        byte[] pdf = pdfService.gerarReciboPagamento(
            nomeAtleta, nifAtleta, periodo, valor, dataPagamento);
        helper.addAttachment("Recibo_" + periodo + ".pdf",
            new ByteArrayDataSource(pdf, "application/pdf"));
        mailSender.send(message);
    } catch (Exception e) {
        throw new RuntimeException("Erro ao enviar recibo: " + e.getMessage());
    }
}
```

A autenticação no Gmail exigiu a criação de uma _App Password_ — o Google não permite usar a _password_ normal da conta em aplicações que não suportam autenticação de dois fatores.

==== Geração de PDF com iText 5

O `PdfService` gera três tipos de documentos: recibo de pagamento, relatório financeiro mensal e relatório de _performance_ e assiduidade. A primeira versão gerada tinha apenas a tabela de dados — funcional, mas sem utilidade imediata para o Diretor, que precisaria de contar linhas para perceber o estado financeiro do clube. Em iterações posteriores, o relatório de _performance_ foi enriquecido com indicadores visuais de vitórias e derrotas, detalhe de sets por jogo e ordenação automática dos dados, detalhados na secção de Resultado Final.

#prompt-box[
  Os relatórios PDF têm apenas a tabela de dados. Quero adicionar um bloco de sumário executivo no topo com 3 KPIs visualmente destacados — total de atletas, receita recebida e valor por receber. Como faço isto em iText 5? Se houver pendentes, quero um aviso automático.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O Claude Code sugeriu usar uma `PdfPTable` de 3 colunas com células de fundo colorido diferente por indicador, em vez de texto corrido. A cor é calculada dinamicamente: verde para métricas positivas, amarelo para valores por receber, vermelho suave para atletas em risco. O _prompt_ pediu o aviso automático e o modelo gerou a lógica condicional. A ideia do sumário executivo surgiu de uma necessidade operacional real — o Diretor deve conseguir avaliar a situação do clube em segundos, sem analisar a tabela completa.]
]

A lógica de coloração dos KPIs reflete o estado real dos dados:

```java
// Cor da célula muda consoante se há ou não pendentes
celulaRisco.setBackgroundColor(
    atletasAbaixo50 > 0
        ? new BaseColor(255, 235, 235)   // vermelho suave — alerta
        : new BaseColor(220, 255, 220)   // verde — tudo bem
);

// Aviso automático inserido logo a seguir ao sumário
if (pendentes > 0) {
    Font fonteAviso = new Font(Font.FontFamily.HELVETICA, 10,
        Font.BOLD, new BaseColor(180, 80, 0));
    document.add(new Paragraph(
        "Existem " + pendentes + " atleta(s) com quotas por regularizar.", fonteAviso));
}
```

O relatório de _performance_ segue o mesmo padrão no sumário executivo, com a célula "Atletas em Risco" a calcular quantos atletas têm assiduidade abaixo de 50% para emitir o alerta correspondente. Para além do sumário, o documento inclui três secções: sumário de resultados por escalão com indicadores ▲/▼ e coluna de pontos, detalhe dos jogos com resultado e _sets_ linha a linha, e tabela de assiduidade individual ordenada e com código de cores por nível de compromisso.

=== Resultados de Jogos e Normalização da Base de Dados

O registo de resultados de jogos de voleibol levantou uma questão de _design_ que obrigou a uma refatoração do modelo de dados.

#prompt-box[
  Tenho de guardar resultados de jogos de voleibol com detalhe por set. Devo usar um campo JSON na tabela de eventos ou criar tabelas separadas? Qual a abordagem mais correta do ponto de vista relacional?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A primeira abordagem implementada guardava os sets como JSON num campo da tabela `eventos` — mais rápida de implementar mas com limitações: impossibilidade de _queries_ analíticas sobre os resultados históricos, violação da normalização relacional e dependência de _parsing_ JSON no _backend_. Após consultar o Claude Code, a resposta confirmou a necessidade de tabelas separadas. Isto levou à refatoração para o modelo normalizado com `resultados` (marcador de sets) e `sets_jogo` (pontos de cada set individual), com `CASCADE` na eliminação.]
]

Paralelamente ao _backend_, as regras oficiais do voleibol foram implementadas no _frontend_ como validações antes de enviar os dados:

- Os sets 1 a 4 são ganhos pelo primeiro a atingir 25 pontos, com diferença mínima de 2.
- Em prolongamento (24-24), o jogo continua até 2 pontos de vantagem (26-24, 27-25, etc.).
- O 5.º set (tie-break) é jogado até 15 pontos com a mesma regra de diferença.
- Um set não pode terminar empatado.

#prompt-box[
  Preciso de validar os resultados de um jogo de voleibol no _frontend_ antes de os enviar ao _backend_. As regras são: sets 1-4 ganhos com mínimo 25 pontos e diferença de 2; em prolongamento a diferença tem de ser exatamente 2; 5.º set até 15 pontos com a mesma regra. Como implemento esta função de validação em TypeScript?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A primeira versão da função não cobria o prolongamento corretamente — validava que o vencedor tinha pelo menos 25 pontos, mas não que a diferença fosse exatamente 2 em situações como 27-24 (inválido). O _prompt_ foi refinado para descrever explicitamente o comportamento em prolongamento, resultando numa função que verifica separadamente os casos de pontuação exata (25-X) e prolongamento (26-24, 27-25, etc.). Um erro deste tipo num sistema de registo de resultados comprometeria a integridade histórica dos dados.]
]

=== Autenticação JWT e Controlo de Acessos (RBAC)

A implementação da autenticação foi a parte mais complexa da Fase 3. O objetivo era simples — validar o token JWT emitido pelo Supabase e aplicar RBAC com três perfis — mas a concretização exigiu resolver quatro problemas encadeados, onde cada correção revelava o seguinte. O ponto de partida foi um _prompt_ deliberadamente simplificado.

#prompt-box[
  Implementa autenticação JWT no Spring Boot com tokens emitidos pelo Supabase. O _backend_ deve extrair o `sub` do _payload_ JWT, fazer _lookup_ na tabela `utilizadores` e atribuir a `ROLE_` correspondente ao perfil. Não preciso de verificar a assinatura — o Supabase já o faz no _frontend_. Implementa o filtro e o `SecurityConfig` com RBAC para três perfis: DIRETOR, STAFF e TREINADOR.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O ponto de partida foi a assunção de que verificar a assinatura ECDSA requereria autenticação no _endpoint_ JWKS — pelo que o Claude Code gerou uma implementação baseada em decodificação manual do _payload_ Base64. Os quatro problemas seguintes surgiram ao testar com tokens reais. Após os resolver, verificou-se que o _endpoint_ JWKS do Supabase (`/auth/v1/.well-known/jwks.json`) é público — o que permitiu substituir a decodificação Base64 por verificação criptográfica real com JJWT 0.12.6, resolvendo a limitação de segurança documentada no ADR 02.]
]

==== Problema 1 — _Regex_ do Spring Security ignora tokens com 799 caracteres

O `DefaultBearerTokenResolver` usa internamente uma expressão regular para extrair o token do _header_ `Authorization`. Os tokens JWT do Supabase tinham exatamente 799 caracteres e esse _regex_ rejeitava-os silenciosamente — sem mensagem de erro, sem _log_, o pedido era tratado como anónimo. A solução foi substituir o _resolver_ padrão por extração manual:

```java
// Verificação de prefixo sem regex — case-insensitive
String auth = request.getHeader("Authorization");
if (auth != null && auth.regionMatches(true, 0, "bearer ", 0, 7)) {
    String token = auth.substring(7).trim();
    // processa o token...
}
```

==== Problema 2 — Incompatibilidade de tipos `UUID` vs `String`

Com o token a ser extraído corretamente, o `findById(userId)` retornava sempre `Optional.empty()` — o utilizador nunca era encontrado. A causa: a entidade `Utilizador.java` declarava o campo `id` como `String`, mas a coluna no PostgreSQL é do tipo `uuid`. O Hibernate gerava `WHERE id = ?` com um `character varying`, e o PostgreSQL rejeita a comparação `uuid = character varying` silenciosamente — sem exceção, apenas zero resultados.

```java
String sub = payload.get("sub").asText();
UUID userId = UUID.fromString(sub); // UUID, não String — crítico
Optional<Utilizador> utilizador = utilizadorRepository.findById(userId);
```

A correção exigiu alterar o tipo em `Utilizador.java`, `UtilizadorRepository.java` e `UtilizadorController.java`.

#prompt-box[
  O `findById(userId)` devolve sempre `Optional.empty()` mesmo quando o utilizador existe na base de dados. O `userId` é um UUID válido e confirmei que o registo existe. O que pode estar errado?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A descrição precisa do sintoma levou o Claude Code a pedir imediatamente o tipo do campo `id` na entidade JPA e o tipo da coluna na BD. Identificou a incompatibilidade em segundos e listou todos os ficheiros a alterar. O diagnóstico mostrou também que o Hibernate não lança exceção neste caso — produz uma _query_ que o PostgreSQL executa sem erros mas devolve zero resultados. O _bug_ só é detetável ativando `spring.jpa.show-sql=true` e inspecionando o SQL gerado.]
]

==== Problema 3 — `AuthenticationEntryPoint` em falta (403 em vez de 401)

Sem `AuthenticationEntryPoint`, o Spring Security usava o `AccessDeniedHandler` para pedidos não autenticados, devolvendo `403` em ambos os casos. O comportamento correto é `401` para "sem token" e `403` para "token válido mas perfil errado" — distinção essencial para o _frontend_ saber se deve redirecionar para o _login_ ou mostrar "acesso negado". A correção foi uma linha no `SecurityConfig`:

```java
.exceptionHandling(ex -> ex
    .authenticationEntryPoint((request, response, authException) ->
        response.sendError(401, "Não autenticado."))
)
```

==== Filtro JWT Final e Linha do Tempo

O `JwtAuthFilter` resultante combina as correções dos três problemas. O `filter(Utilizador::getAtivo)` garante que um utilizador desativado perde o acesso imediatamente no pedido seguinte, sem necessidade de invalidar o token JWT:

```java
utilizadorRepository.findById(userId)
    .filter(Utilizador::getAtivo)
    .ifPresent(u -> {
        String role = "ROLE_" + u.getPerfil().name().toUpperCase();
        UsernamePasswordAuthenticationToken authToken =
            new UsernamePasswordAuthenticationToken(
                u, null, List.of(new SimpleGrantedAuthority(role)));
        SecurityContextHolder.getContext().setAuthentication(authToken);
    });
```

A figura seguinte ilustra como os três primeiros problemas se encadeavam:

#block(
  fill: rgb("#F8F9FA"),
  stroke: 1pt + rgb("#DEE2E6"),
  radius: 4pt,
  inset: 12pt,
  width: 100%,
)[
  #text(font: "Courier New", size: 9pt)[
    Frontend envia pedido com JWT do Supabase \
    #h(2em) #sym.arrow.b \
    [P1] Spring ignora o token (regex falha para 799 caracteres) → tratado como anónimo \
    #h(2em) #sym.arrow.b \
    [P2] findById devolve vazio (uuid vs String) → nenhuma role atribuída \
    #h(2em) #sym.arrow.b \
    [P3] Sem AuthenticationEntryPoint → 403 em vez de 401 sem autenticação \
    #h(2em) #sym.arrow.b \
    Frontend recebe 401/403 em todos os pedidos
  ]
]

É importante notar que ao longo de todo este processo o _frontend_ estava correto — o `api.ts` enviava o token no _header_ `Authorization` de cada pedido. Todos os problemas residiam no _backend_, o que reforça a importância de ter ferramentas de diagnóstico adequadas para isolar a origem dos erros em sistemas distribuídos.

==== Problema 4 — Substituição de Base64 por Verificação Criptográfica via JWKS

Com os três problemas anteriores resolvidos e o fluxo de autenticação estável, a limitação de segurança documentada no ADR 02 foi revista: verificar se o _endpoint_ JWKS do Supabase exigia de facto autenticação. A resposta foi negativa — `GET /auth/v1/.well-known/jwks.json` é público. Isso permitiu substituir a decodificação manual do _payload_ Base64 por verificação criptográfica real com JJWT 0.12.6:

```java
// No construtor do JwtAuthFilter — executa uma vez no arranque
private static PublicKey fetchPublicKey(String supabaseUrl) throws Exception {
    String jwksUrl = supabaseUrl + "/auth/v1/.well-known/jwks.json";
    JsonNode key = new ObjectMapper().readTree(new URL(jwksUrl))
                       .get("keys").get(0);
    BigInteger x = new BigInteger(1,
        Base64.getUrlDecoder().decode(key.get("x").asText()));
    BigInteger y = new BigInteger(1,
        Base64.getUrlDecoder().decode(key.get("y").asText()));
    AlgorithmParameters params = AlgorithmParameters.getInstance("EC");
    params.init(new ECGenParameterSpec("secp256r1"));
    ECParameterSpec ecSpec = params.getParameterSpec(ECParameterSpec.class);
    return KeyFactory.getInstance("EC")
               .generatePublic(new ECPublicKeySpec(new ECPoint(x, y), ecSpec));
}

// No doFilterInternal — executa em cada pedido
Claims claims = Jwts.parser()
    .verifyWith(verifyKey)   // rejeita tokens com assinatura inválida
    .build()
    .parseSignedClaims(token)
    .getPayload();
```

Se o Supabase não estiver disponível no arranque, `verifyKey` fica `null` e o filtro passa todos os pedidos sem autenticação, registando um aviso via SLF4J — o que garante que a aplicação arranca mesmo sem conectividade ao JWKS (comportamento de degradação elegante).

==== Regras RBAC no `SecurityConfig`

O `SecurityConfig` define regras granulares por método HTTP para cada recurso. Três decisões de _design_ merecem destaque:

```java
// Quotas — exclusivo de DIRETOR e STAFF, sem distinção de método HTTP
.requestMatchers("/api/quotas/**").hasAnyRole("DIRETOR", "STAFF")

// Eventos — leitura para todos; escrita e gestão desportiva só para TREINADOR
.requestMatchers(HttpMethod.GET,  "/api/eventos/**")
    .hasAnyRole("DIRETOR", "STAFF", "TREINADOR")
.requestMatchers(HttpMethod.POST, "/api/eventos").hasRole("TREINADOR")
.requestMatchers(HttpMethod.POST, "/api/eventos/*/presencas").hasRole("TREINADOR")
.requestMatchers(HttpMethod.POST, "/api/eventos/*/convocatoria").hasRole("TREINADOR")

// Utilizadores — exclusivo do DIRETOR
.requestMatchers("/api/utilizadores/**").hasRole("DIRETOR")
```

O CORS está configurado para aceitar apenas pedidos do _frontend_ React. A origem foi externalizada para a propriedade Spring `cors.allowed-origin`, injetada via `@Value("${cors.allowed-origin:http://localhost:5173}")`: em desenvolvimento o valor por defeito preserva o endereço do servidor Vite sem configuração extra; em produção é sobreposto por variável de ambiente sem recompilação.

== Integração Frontend-Backend

=== Substituição dos Dados Fictícios

A principal tarefa de integração consistiu em substituir progressivamente os dados fictícios (_mocks_) do código gerado pelo Figma AI por chamadas reais à API REST.

#prompt-box[
  O código gerado pelo Figma AI usa dados fictícios definidos num ficheiro `store.tsx`. Quero substituir estes _mocks_ por chamadas reais a uma API REST em Spring Boot. Qual a melhor abordagem para fazer esta transição de forma gradual sem quebrar a aplicação?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A abordagem sugerida foi a substituição incremental, módulo a módulo, mantendo os _mocks_ para os módulos ainda não integrados. Isto permitiu validar cada módulo individualmente antes de avançar para o seguinte, reduzindo o risco de regressões. A ordem seguiu as dependências: Atletas → Quotas → Eventos → Presenças → Convocatórias → Dashboard.]
]

=== Cliente HTTP (`api.ts`)

Para centralizar esta comunicação, foi criado um módulo `api.ts` que encapsula todos os pedidos HTTP e injeta automaticamente o token de autenticação. A sua implementação resultou de duas iterações.

#prompt-box[
  Cria um módulo `api.ts` em TypeScript que centralize todas as chamadas ao _backend_ Spring Boot. Deve injetar automaticamente o token JWT do Supabase em cada pedido sem que os componentes precisem de gerir a autenticação. Preciso de GET, POST, PUT e DELETE.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A primeira versão chamava `.json()` diretamente em todos os métodos. O problema surgiu ao testar os _endpoints_ de notificação: o _backend_ devolvia respostas em texto simples ("Convocados notificados com sucesso!") e o `.json()` lançava `SyntaxError` que bloqueava silenciosamente a ação — o botão não dava qualquer _feedback_. O sintoma foi descrito ao Claude Code como "o botão de notificar não faz nada", que identificou a causa e sugeriu a abordagem `text → JSON.parse com fallback`.]
]

```typescript
const getAuthHeader = async (): Promise<Record<string, string>> => {
  // getSession() garante sempre o token mais recente
  // o Supabase renova automaticamente antes de expirar
  const { data: { session } } = await supabase.auth.getSession();
  if (session?.access_token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${session.access_token}`
    };
  }
  return { 'Content-Type': 'application/json' };
};

export const api = {
  // GET — endpoints de listagem devolvem sempre JSON
  get: async (path: string) => {
    const headers = await getAuthHeader();
    const response = await fetch(`${API_URL}${path}`, { headers });
    if (!response.ok) throw new Error(await response.text());
    return response.json();
  },

  // POST/PUT/DELETE — tenta JSON, cai para texto se o parse falhar
  post: async (path: string, body: unknown) => {
    const headers = await getAuthHeader();
    const response = await fetch(`${API_URL}${path}`, {
      method: 'POST', headers, body: JSON.stringify(body),
    });
    if (!response.ok) throw new Error(await response.text());
    const text = await response.text();
    try { return JSON.parse(text); } catch { return text; }
  },
  // put e delete seguem o mesmo padrão que post
};
```

A chamada `supabase.auth.getSession()` em cada pedido garante que o token enviado é sempre o mais recente sem necessidade de gerir a renovação manualmente — o Supabase trata da renovação automática dos _access tokens_ antes de expirarem.

== Revisão e Refatoração do Código

Ao longo do desenvolvimento, foram identificadas e corrigidas diversas situações que exigiram revisão do código gerado pelo LLM:

- *Nomenclatura inconsistente:* o código do Figma AI usava campos em inglês (`name`, `active`, `role`) que tiveram de ser alinhados com o modelo de dados em português definido na Fase 2 (`nome`, `ativo`, `perfil`).

- *Serialização JPA com carregamento lazy:* os relacionamentos `@OneToMany` no Spring Boot têm carregamento _lazy_ por omissão — os dados associados só são carregados da base de dados quando explicitamente acedidos. Isto causou um erro crítico no módulo de resultados, onde o campo `sets` chegava a `null` na resposta JSON após gravar um resultado. A solução foi forçar o carregamento explícito dos sets antes de serializar a resposta, através de uma consulta adicional ao `SetJogoRepository`.

- *Validações de domínio específicas do voleibol:* as regras de pontuação (mínimo 25 pontos, diferença de 2, 5.º set até 15 pontos) não foram capturadas pelos _prompts_ iniciais e foram adicionadas manualmente após identificação da lacuna durante os testes.

- *Gestão de erros no cliente HTTP:* o módulo `api.ts` assumia inicialmente que todas as respostas do backend eram JSON. Alguns endpoints devolvem texto simples, o que causava erros de _parsing_ silenciosos. Foi adicionado tratamento que tenta o _parse_ JSON e recorre ao texto em caso de falha.

- *Normalização da base de dados:* a primeira implementação dos resultados de jogos guardava os dados como JSON num campo da tabela `eventos`. Após reflexão sobre as limitações desta abordagem, foi refatorada para um modelo normalizado com duas tabelas dedicadas (`resultados` e `sets\_jogo`), permitindo queries analíticas e respeitando as boas práticas relacionais.

- *Compatibilidade de tipos UUID:* a coluna `id` da tabela `utilizadores` é do tipo `uuid` no PostgreSQL, mas a entidade JPA declarava o campo como `String`. Esta incompatibilidade causava erros silenciosos na camada de autenticação, onde o utilizador não era encontrado e nenhuma _role_ era atribuída. A correção exigiu a atualização do tipo em todos os ficheiros afetados.


== Estado de Implementação dos Requisitos

Após a conclusão do desenvolvimento, procedeu-se a um levantamento formal do estado de implementação de cada Requisito Funcional e Não Funcional face ao plano original. A tabela seguinte resume o resultado dessa análise, identificando as funcionalidades totalmente implementadas, as parcialmente concretizadas e as respetivas justificações.

#figure(
  caption: [Estado de implementação dos Requisitos Funcionais],
  table(
    columns: (8%, 30%, 17%, 45%),
    align: (center, left, center, left),
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*RF*], [*Descrição*], [*Estado*], [*Notas*],
    [RF01], [Gestão de Contas de Utilizadores], [✅ Completo], [Inclui integração com Supabase Admin API para criação de utilizadores em `auth.users`.],
    [RF02], [Autenticação e Controlo de Acesso (RBAC)], [✅ Completo], [RBAC implementado com 3 perfis; o Diretor tem permissões extra em escalões e atletas (permissivo, não restritivo). Assinatura JWT verificada criptograficamente via JWKS do Supabase (ES256/ECDSA P-256) com JJWT 0.12.6.],
    [RF03], [Registo de Novos Atletas], [✅ Completo], [Inclui criação automática da quota do mês atual após registo.],
    [RF04], [Consulta e Edição de Dados de Atletas], [✅ Completo], [Pesquisa por Nome/NIF implementada como filtro _client-side_ no _frontend_; sem endpoint de pesquisa dedicado no _backend_.],
    [RF05], [Desativação de Atletas (_Soft Delete_)], [✅ Completo], [`DELETE /api/atletas/{id}` faz _soft delete_ (diverge do `PATCH` do spec; comportamento idêntico).],
    [RF06], [Gestão de Quotas e Notificações], [⚠️ Parcial], [Pagamento em lote não implementado. Estado `atraso` implementado durante revisão da Fase 3. Scheduler mensal e endpoint manual funcionais.],
    [RF07], [Agendamento de Eventos Desportivos], [⚠️ Parcial], [Recorrência implementada no _frontend_ (4 semanas fixas); sem campo de data limite configurável.],
    [RF08], [Registo de Assiduidade], [⚠️ Parcial], [Bloqueio de edição após submissão de presenças não implementado. Risco operacional baixo.],
    [RF09], [Elaboração de Convocatórias], [✅ Completo], [Limite de 14 atletas validado no _backend_.],
    [RF10], [Notificação de Convocatória por E-mail], [✅ Completo], [URL diverge do spec (`/notificar` vs `/notificar-convocados`); _frontend_ adaptado.],
    [RF11], [Relatório Financeiro], [✅ Completo], [Servido em `GET /api/quotas/relatorio/mensal/{periodo}` em vez de `/api/relatorios/financeiro` (decisão documentada).],
    [RF12], [Relatório de Performance e Assiduidade], [✅ Completo], [Inclui bloco de sumário executivo e alerta para atletas com assiduidade < 50%.],
    [RF13], [Registo de Resultados de Jogos], [✅ Completo], [Modelo normalizado com tabelas `resultados` + `sets_jogo`. Validações de voleibol aplicadas no _frontend_.],
  )
)

#figure(
  caption: [Estado de implementação dos Requisitos Não Funcionais],
  table(
    columns: (8%, 30%, 17%, 45%),
    align: (center, left, center, left),
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*RNF*], [*Descrição*], [*Estado*], [*Notas*],
    [RNF01], [Usabilidade e Responsividade], [✅ Completo], [Tailwind CSS com classes responsivas; _layout_ adaptado a _mobile_.],
    [RNF02], [Privacidade e RGPD], [✅ Completo], [Dados sensíveis restritos por RBAC; _soft delete_ preserva histórico.],
    [RNF03], [Segurança], [✅ Completo], [_Passwords_ armazenadas em formato de hash pelo Supabase Auth. Assinatura JWT verificada criptograficamente via JWKS (ES256/ECDSA P-256) com JJWT 0.12.6. _Logging_ estruturado com SLF4J/Logback sem exposição de dados pessoais.],
  )
)

=== Limitações Conhecidas

O levantamento final identificou três limitações face ao plano de requisitos original. Todas foram avaliadas quanto ao seu impacto operacional real, tendo em conta a dimensão e o contexto do Clube BelaVida.

#figure(
  caption: [Limitações conhecidas e impacto operacional],
  table(
    columns: (25%, 20%, 55%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Limitação*], [*RF Afetado*], [*Avaliação de Impacto*],
[Pagamento de quotas apenas individual (sem lote)], [RF06.2], [Médio — implica mais interações para o Staff em meses com muitos atrasos. Refatoração do _frontend_ seria necessária para suportar seleção múltipla.],
    [Recorrência de treinos fixa em 4 semanas (sem data limite)], [RF07.4], [Baixo — 4 semanas cobre a esmagadora maioria dos ciclos de treino semanais de um clube amador.],
    [Evento não bloqueado para edição após registo de presenças], [RF08.3], [Baixo — num clube com um treinador, a probabilidade de edição acidental após submissão de presenças é reduzida.],
  )
)

=== Alterações ao Plano Inicial

Ao longo do desenvolvimento, foram identificadas e documentadas cinco alterações ao plano definido na Fase 2. Estas divergências são normais num ciclo de desenvolvimento iterativo e foram todas resolvidas de forma fundamentada.

*Regra PUT /api/eventos em falta no SecurityConfig* — durante a revisão da Fase 3, verificou-se que o `SecurityConfig` não tinha regra para `PUT /api/eventos/**`, permitindo que qualquer utilizador autenticado editasse eventos. Foi adicionada a regra `.requestMatchers(HttpMethod.PUT, "/api/eventos/**").hasRole("TREINADOR")`.

*Integração com Supabase Admin API* — o plano inicial previa que o _backend_ inserisse utilizadores diretamente na tabela `utilizadores`. Dado que as _passwords_ são geridas pelo Supabase Auth, o endpoint teve de integrar a Admin API (`POST /auth/v1/admin/users`) para criar o utilizador em `auth.users` antes de inserir na tabela local.

*URLs dos Relatórios* — o _spec_ previa endpoints sob `/api/relatorios/`. Os relatórios foram integrados no `QuotaController` por coesão semântica, evitando um _controller_ de passagem sem valor funcional. Os requisitos foram atualizados para refletir esta decisão.

*Estado `atraso`* — o estado estava previsto no modelo de dados mas nunca era atribuído. Durante a revisão, foi implementado no `QuotaScheduler`: no primeiro dia de cada mês, todas as quotas `pendente` de períodos anteriores transitam para `atraso` antes da geração das novas quotas.

*Recorrência delegada ao _frontend_* — o plano assumia que a recorrência seria gerida pelo _backend_. A implementação final delega essa responsabilidade ao `Schedule.tsx`, que efetua 4 chamadas `POST /api/eventos` com datas semanais consecutivas, mantendo o _backend_ simples e _stateless_.

#prompt-box[
  Tendo em conta o que está feito e o ficheiro de requisitos, o que falta fazer antes de podermos avançar para a Fase 4? Em relação aos relatórios, o que é que ter um `RelatorioController` muda? Devo alterar o código ou os requisitos? Justifica.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial focava-se no levantamento de lacunas antes da transição de fase. A questão sobre o `RelatorioController` surgiu após o modelo identificar a divergência de URL entre o _spec_ e a implementação. A resposta do modelo clarificou que criar um _controller_ vazio apenas para cumprir a URL do _spec_ constituiria código de passagem sem valor funcional — o impacto seria apenas cosmético, e a documentação dos requisitos deveria refletir a implementação real. Esta abordagem pragmática está alinhada com os princípios de engenharia de _software_ que privilegiam a coesão e a simplicidade sobre a conformidade formal com especificações desatualizadas.]
]



== Resultado Final da Interface

A interface implementada divergiu em vários pontos do protótipo Figma produzido na Fase 2. As alterações resultaram de decisões tomadas durante a implementação, motivadas por requisitos de usabilidade descobertos em contexto real de utilização e pelo acréscimo do módulo de Escalões, que não estava previsto no protótipo inicial.

As subsecções seguintes apresentam os ecrãs finais das cinco áreas funcionais principais, acompanhados de uma nota que assinala a diferença mais relevante face ao _mockup_ original.

=== Dashboard e Autenticação

O ecrã de login manteve a estrutura do protótipo. O dashboard foi simplificado: em vez de quatro cartões de métricas lado a lado, optou-se por uma vista em grelha de dois por dois com destaque visual para quotas em atraso, cuja urgência operacional justificou o tratamento diferenciado.

// #figure(
//   image("images/screenshots/login.png", width: 85%),
//   caption: [Ecrã de autenticação — resultado final]
// )

#figure(
  image("images/dashboard_final.png", width: 85%),
  caption: [Dashboard principal — resultado final]
)

=== Gestão de Atletas e Escalões

O módulo de Escalões não existia no protótipo Figma. Na interface final, o escalão de cada atleta é visível como _badge_ na listagem de atletas, refletindo o modelo de domínio — um atleta sem escalão não tem relevância operacional no sistema.


#figure(
  image("images/atletas_final.png", width: 85%),
  caption: [Lista de atletas — resultado final]
)

=== Gestão de Eventos e Presenças

O ecrã de criação de eventos manteve a estrutura do protótipo, com a adição do campo de seleção de escalão. O ecrã de registo de presenças foi redesenhado: a lista de atletas deixou de ser uma tabela fixa e passou a ser uma lista com _toggle_ por atleta, reduzindo o esforço de interação para o Treinador em dispositivos de ecrã reduzido.

#figure(
  image("images/calendario_final.png", width: 85%),
  caption: [Calendário de eventos — resultado final]
)

// #figure(
//   image("images/screenshots/presencas.png", width: 85%),
//   caption: [Registo de presenças — resultado final com lista de toggle]
// )

=== Gestão Financeira (Quotas)

O ecrã de quotas sofreu a alteração mais significativa face ao Figma. O protótipo previa uma tabela global de mensalidades; a implementação final organiza as quotas por atleta em modo acordeão (_accordion_), o que reduz a sobrecarga visual em clubes com muitos atletas e torna imediatamente visível quais os atletas com pagamentos em atraso.

#figure(
  image("images/mensalidades_final.png", width: 85%),
  caption: [Gestão de quotas — resultado final]
)

=== Relatórios da Direção

O módulo de relatórios não estava previsto no protótipo Figma inicial, tendo emergido como necessidade durante a implementação do _dashboard_ do Diretor. Foram implementados dois relatórios em formato PDF, gerados pelo `PdfService` com recurso à biblioteca iText 5 e descarregáveis a partir do _dashboard_ da Direção.

O *Relatório Financeiro Mensal*, acessível via `GET /api/quotas/relatorio/mensal/{periodo}`, apresenta o estado das mensalidades de um determinado mês. O documento abre com um bloco de sumário executivo com três indicadores destacados: total de atletas, receita já recebida (quotas pagas) e valor ainda por receber (quotas pendentes ou em atraso). Sempre que existam quotas por regularizar, é inserido automaticamente um aviso com o número de atletas em incumprimento. O corpo do relatório é uma tabela com uma linha por atleta, indicando o período e o estado da respetiva quota, com codificação visual por cor — verde para quotas pagas e amarelo para quotas pendentes.

O *Relatório de Performance e Assiduidade*, acessível via `GET /api/quotas/relatorio/performance`, foca-se no compromisso desportivo da equipa. O sumário executivo apresenta três indicadores: percentagem média de assiduidade da equipa completa, número de atletas com assiduidade abaixo de 50% (assinalados como "em risco") e total de convocatórias registadas. Se existirem atletas em risco, o relatório emite um aviso automático a recomendar uma conversa com esses atletas.

O documento organiza-se em três secções sequenciais. A primeira, *Resultados por Escalão*, é uma tabela de sumário com cinco colunas — Escalão, Jogos, ▲ Vitórias, ▼ Derrotas e Pontos (sets totais ganhos pela BelaVida) — ordenada por vitórias decrescente, com a célula de vitórias a fundo verde e a de derrotas a fundo vermelho. A segunda secção, *Detalhe dos Jogos*, apresenta cada jogo disputado com a data, o adversário, o resultado em sets (ex.: ▲ 3-1 a verde ou ▼ 1-3 a vermelho) e o detalhe ponto a ponto de cada set (ex.: S1: 25-18 | S2: 25-22 | S3: 18-25 | S4: 25-20), ordenados por data crescente. A terceira secção, *Assiduidade Individual*, lista os atletas ordenados do maior para o menor índice de assiduidade, com um indicador visual por nível — ▲ a verde para assiduidade igual ou superior a 75 %, ► a amarelo entre 50 % e 74 %, e ▼ a vermelho abaixo de 50 %.

#figure(
  image("images/relatorio_quotas.png", width: 85%),
  caption: [Relatório Financeiro — resultado final]
)

#figure(
  image("images/relatorio_atletas.png", width: 85%),
  caption: [Relatório de Performance e Assiduidade — resultado final]
)


= Verificação, Validação e Avaliação da Qualidade do Software Produzido


== Introdução à Fase de Verificação e Validação

A Fase de Verificação, Validação e Avaliação da Qualidade representa a etapa final do ciclo de desenvolvimento deste projeto. Enquanto as fases anteriores se focaram na especificação, arquitetura e implementação, esta fase tem como objetivo demonstrar, com evidência técnica, que o _software_ produzido cumpre os requisitos definidos e satisfaz as necessidades reais dos utilizadores do Clube BelaVida.

De acordo com a metodologia de Sommerville, a distinção entre Verificação e Validação é fundamental: a Verificação responde a "Estamos a construir o produto corretamente?" — ou seja, garante a conformidade com a especificação técnica (SRS) — enquanto a Validação responde a "Estamos a construir o produto correto?" — confirmando que o sistema satisfaz as necessidades operacionais reais dos _stakeholders_.

Tal como nas fases anteriores, os LLM foram utilizados como agentes de apoio à conceção e geração dos casos de teste, com posterior revisão e validação pela equipa.

#prompt-box[
  Esta é a etapa final do projeto. Analisa o que foi implementado e sugere
  como fazer a Verificação e Validação. Quais as melhores abordagens para
  testar um sistema como este com Spring Boot e o que devo priorizar?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial era intencionalmente aberto para
  deixar o modelo propor a estratégia. A resposta sugeriu uma abordagem em
  três camadas — testes unitários com Mockito, testes de integração com
  MockMvc e H2 em memória, e cobertura com JaCoCo. O modelo destacou o RBAC
  como cenário crítico a testar sistematicamente, dada a sensibilidade dos
  dados geridos. Sem esta sugestão, os testes de autorização poderiam ter
  ficado reduzidos ao caminho feliz, sem cobrir os bloqueios (401/403) para
  cada _endpoint_.

  A recomendação inicial de usar H2 em memória para os testes de integração
  foi seguida numa primeira fase, mas revelou-se problemática: o H2 não
  replica fielmente o comportamento do PostgreSQL nas _constraints_ `CHECK`
  e na comparação de tipos `uuid`, permitindo que testes passassem com H2
  e falhassem em produção. Este problema, identificado durante a execução
  da suite, motivou uma segunda iteração do _prompt_ de configuração de
  testes — desta vez com a restrição explícita de usar uma base de dados
  PostgreSQL real — que levou à adoção do Testcontainers como solução
  definitiva, documentada na secção seguinte.]
]

== Estratégia de Testes

=== Abordagem, Ferramentas e Configuração

A estratégia segue uma abordagem em pirâmide: testes unitários na base,
cobrindo a lógica de negócio em isolamento total, e testes de integração
no topo, verificando o comportamento HTTP completo do sistema. Esta pirâmide
é intencional — os testes unitários são mais rápidos, mais baratos de manter
e mais precisos no diagnóstico de falhas; os testes de integração são mais
lentos mas validam que os componentes comunicam corretamente entre si.

#figure(
  caption: [Ferramentas e âmbito de cada nível de teste],
  table(
    columns: (20%, 25%, 55%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Nível*], [*Ferramentas*], [*Âmbito*],
    [Unitário], [JUnit 5 + Mockito], [Cada método público dos _services_, isolado de todas as dependências. _Path_ feliz + todos os _paths_ de erro.],
    [Integração], [JUnit 5 + Spring MockMvc + Testcontainers 1.20 + PostgreSQL 16], 
[_Endpoints_ REST completos com RBAC, serialização JSON e propagação de erros,
contra uma instância PostgreSQL real em contentor Docker.],
    [Cobertura], [JaCoCo 0.8.11], [Instruções, _branches_, linhas e métodos. Integrado no _build_ via `finalizedBy jacocoTestReport`.],
  )
)

==== JUnit 5 e Mockito — Testes Unitários

O JUnit 5 é o _framework_ de testes padrão no ecossistema Spring Boot e integra-se
nativamente sem configuração adicional. A escolha do JUnit 5 em detrimento da
versão 4 deveu-se ao suporte a `@DisplayName` — que permite escrever nomes de
teste descritivos em português — e à anotação `@ExtendWith`, que substitui o
mecanismo de _runners_ do JUnit 4 por uma arquitetura de extensões mais limpa
e compatível com Mockito.

O Mockito é usado para substituir todas as dependências dos _services_ por
objetos _mock_ controlados — repositórios JPA, `EmailService` e `PdfService`.
Esta substituição é essencial porque permite testar a lógica de negócio em
isolamento total: o teste não precisa de uma base de dados real, não envia
e-mails reais e não gera PDFs reais. Cada _mock_ é configurado com `when(...).thenReturn(...)`
para simular o comportamento esperado da dependência, e verificado com
`verify(...)` para confirmar que foi chamado com os argumentos corretos.

A injeção de dependências pelo construtor — imposta em todos os _services_
durante a implementação — é o que torna os testes unitários com Mockito
possíveis sem contexto Spring: o `@InjectMocks` instancia o _service_
diretamente, injetando os _mocks_ via construtor, sem precisar de arrancar
o contexto da aplicação.

==== Spring MockMvc e Testcontainers — Testes de Integração

Os testes de integração usam `@SpringBootTest` + `@AutoConfigureMockMvc`, que
arranca o contexto Spring completo — incluindo o `SecurityConfig` e o
`JwtAuthFilter` — permitindo testar o sistema como um todo através da camada
HTTP.

A principal decisão desta fase foi a substituição da base de dados em memória
H2, usada numa primeira iteração, por uma instância PostgreSQL real gerida pela
biblioteca *Testcontainers 1.20*. O H2 apresentou dois problemas concretos
durante os primeiros testes: o comportamento de algumas _constraints_ `CHECK`
diferia do PostgreSQL, e a comparação de tipos `uuid` vs `text` gerava
resultados silenciosamente incorretos em vez de erros explícitos — o mesmo
padrão que causou o _bug_ de autenticação descrito na Fase 3. Estes desvios
tornavam possível que um teste passasse com H2 e falhasse em produção com
PostgreSQL real, comprometendo o valor da suite.

O Testcontainers resolve este problema arrancando um contentor Docker com
PostgreSQL 16 no início de cada execução de testes e destruindo-o no final.
Cada execução parte de um estado limpo, sem dados residuais, e o comportamento
da base de dados é idêntico ao do ambiente de produção — incluindo a semântica
de `uuid`, a avaliação de `CHECK` _constraints_ e o tratamento de erros de
integridade referencial.

A configuração é feita através de uma anotação de classe e da definição
do contentor como campo estático partilhado entre todos os testes:

```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Testcontainers
class AtletaControllerTest {

    @Container
    static PostgreSQLContainer<?> postgres =
        new PostgreSQLContainer<>("postgres:16-alpine")
            .withDatabaseName("belavida_test")
            .withUsername("test")
            .withPassword("test");

    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }
    // ...
}
```

O contentor é declarado como `static` para ser partilhado entre todos os
métodos de teste da classe, evitando o custo de arrancar e destruir um novo
contentor por cada método. O `@DynamicPropertySource` injeta as credenciais
geradas dinamicamente pelo Testcontainers nas propriedades do Spring Boot,
sobrepondo as configurações do perfil `test`.

O `MockMvc` simula pedidos HTTP sem precisar de um servidor real a correr.
Cada teste constrói um pedido, define as condições de autenticação com
`@WithMockUser(roles = "STAFF")`, e verifica a resposta com
`.andExpect(status().isOk())` e `.andExpect(jsonPath("$[0].nome").value("Ana"))`.
Esta abordagem testa simultaneamente o _routing_, o RBAC, a serialização JSON,
a propagação de erros do _service_ e o comportamento real da base de dados
PostgreSQL — tudo numa única chamada.

O `@MockitoBean` substitui `EmailService` e `PdfService` por _mocks_ nos
testes de integração, garantindo que nenhum e-mail real é enviado nem nenhum
PDF é gerado durante a execução da suite.

#prompt-box[
  Os testes de integração estavam a usar H2 em memória mas alguns testes
  falhavam com PostgreSQL em produção por diferenças de comportamento nas
  _constraints_ e nos tipos `uuid`. Como migro para uma base de dados
  PostgreSQL real nos testes sem depender de uma instância externa configurada
  manualmente?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial perguntava "como usar PostgreSQL
  nos testes", ao qual o modelo listou três opções: base de dados local,
  instância Supabase de testes e Testcontainers. A descrição do problema
  concreto — testes a passar com H2 e a falhar com PostgreSQL por diferenças
  de comportamento — levou o modelo a recomendar o Testcontainers como solução
  mais adequada, por garantir paridade total com o ambiente de produção sem
  dependências de infraestrutura externa. Foi também explicada a necessidade
  de declarar o contentor como `static` para evitar o custo de arranque por
  cada método de teste, e o uso de `@DynamicPropertySource` para injetar
  as credenciais geradas dinamicamente.]
]
==== JaCoCo — Análise de Cobertura

O JaCoCo está integrado no _build_ Gradle através da configuração seguinte,
que gera automaticamente o relatório HTML após cada execução de `./gradlew test`:

```groovy
tasks.named('test') {
  useJUnitPlatform()
  finalizedBy jacocoTestReport
}

jacocoTestReport {
  dependsOn test
  reports { xml.required = true; html.required = true }
  afterEvaluate {
    classDirectories.setFrom(files(classDirectories.files.collect {
      fileTree(dir: it, exclude: [
        'pt/belavida/api/ApiApplication.class',
        'pt/belavida/api/model/**',
        'pt/belavida/api/repository/**',
      ])
    }))
  }
}
```

As exclusões são deliberadas e justificadas: `ApiApplication` é o ponto de
entrada da aplicação sem lógica testável; as classes em `model/**` são
entidades JPA compostas apenas por anotações e getters/setters gerados
automaticamente; as interfaces em `repository/**` são geradas em tempo de
execução pelo Spring Data JPA e não têm implementação manual. Incluir estas
classes na cobertura inflacionaria artificialmente os números positivos e
mascararia lacunas reais na cobertura da lógica de negócio.

A métrica principal acompanhada é a cobertura de *instruções*, que mede a
percentagem de linhas de código efetivamente executadas pelos testes. A
cobertura de *branches* é igualmente relevante porque verifica se os testes
cobrem ambos os ramos de cada condição `if/else` — garantindo que os _paths_
de erro (ex: atleta inexistente, NIF duplicado) são efetivamente testados e
não apenas o caminho feliz.

#prompt-box[
  Vou implementar testes para um backend Spring Boot com JUnit 5, Mockito e
  MockMvc. Explica-me a diferença entre testes unitários com Mockito e testes
  de integração com MockMvc, quando usar cada um, e como configurar o JaCoCo
  para excluir classes sem lógica testável como entidades JPA e repositórios
  Spring Data.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial era "como fazer testes em Spring Boot",
  ao qual o modelo respondia com um exemplo de `@SpringBootTest` para tudo —
  incluindo testes de lógica de negócio que não precisam de contexto Spring.
  Arrancar o contexto completo para testar um método simples de validação de NIF
  tornaria os testes lentos e frágeis. Foram necessárias duas iterações:
  - *Distinção unitário vs. integração:* A pergunta explícita sobre "quando usar
    cada um" forçou o modelo a explicar a separação de responsabilidades — Mockito
    para lógica isolada, MockMvc para comportamento HTTP — em vez de sugerir
    `@SpringBootTest` como solução universal.
  - *Exclusões do JaCoCo:* A questão sobre "excluir classes sem lógica testável"
    foi adicionada após perceber que os primeiros relatórios de cobertura
    incluíam entidades JPA e repositórios Spring Data, inflacionando os números
    e mascarando as lacunas reais. O modelo identificou corretamente as três
    categorias a excluir e justificou cada exclusão.]
]

== Testes Unitários

=== Estrutura e Convenções

Os testes unitários cobrem os métodos públicos de cada _service_ em total isolamento. Cada dependência — repositórios, `EmailService`, `PdfService` — é substituída por um _mock_ criado com Mockito via `@Mock`, e o _service_ em teste é instanciado com `@InjectMocks`. Para cada método, existem casos de teste para o caminho feliz e para todos os caminhos de erro.

A estrutura de um ficheiro de teste segue sempre o mesmo padrão: um `@BeforeEach` que cria os _fixtures_ reutilizáveis (objetos de domínio pré-populados), seguido de métodos de teste agrupados por método do _service_. Esta organização torna imediato perceber o que está a ser testado em cada bloco.

A convenção de nomenclatura `metodo_condicao_resultadoEsperado` foi imposta desde o início:

```java
@ExtendWith(MockitoExtension.class)
@DisplayName("AtletaService — Testes Unitários")
class AtletaServiceTest {

    @Mock AtletaRepository atletaRepository;
    @Mock QuotaRepository quotaRepository;
    @Mock EscalaoRepository escalaoRepository;
    @Mock EventoRepository eventoRepository;
    @Mock EmailService emailService;

    @InjectMocks AtletaService atletaService;

    @BeforeEach
    void setUp() {
        escalaoFixture = new Escalao();
        escalaoFixture.setId(escalaoId);
        escalaoFixture.setNome("Juvenis");

        atletaFixture = new Atleta();
        atletaFixture.setNome("João Costa");
        atletaFixture.setNif("987654321");
        atletaFixture.setAtivo(true);
        atletaFixture.setEscalao(escalaoFixture);
    }
    // testes agrupados por método...
}
```

#prompt-box[
  Com base nas regras de negócio do `AtletaService`, gera os testes unitários em JUnit 5 com Mockito. Cobre o caminho feliz de cada método e todos os cenários de erro: NIF duplicado, CC duplicado, atleta inexistente, escalão inexistente. Usa `@DisplayName` em português e o padrão `metodo_condicao_resultadoEsperado`.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[Este _prompt_ foi o template base reutilizado para todos os _services_, substituindo apenas o nome da classe e os cenários específicos. A instrução de usar `@DisplayName` em português foi fundamental — sem ela, o modelo gerava nomes como `testCreate()` que nada comunicam sobre a intenção do teste. A listagem explícita dos cenários de erro impediu o modelo de se limitar ao caminho feliz. A reutilização do mesmo template garantiu consistência na estrutura de todos os ficheiros de teste.]
]

=== Casos de Teste Representativos

==== `registar_dadosValidos_criaAtletaEQuota` — `ArgumentCaptor`

O caso de teste mais complexo do `AtletaServiceTest` verifica não apenas que o atleta é criado, mas também que a quota do mês atual é criada automaticamente com os valores corretos. A técnica usada é o `ArgumentCaptor` do Mockito, que interceta o objeto `Quota` passado ao `save` e permite inspecionar os seus campos:

```java
@Test
@DisplayName("registar — cria atleta, define ativo e criadoEm, cria quota pendente do mês atual")
void registar_dadosValidos_criaAtletaEQuota() {
    Atleta novo = new Atleta();
    novo.setNif("111111111"); novo.setCc("11111111"); novo.setEscalao(escalaoFixture);

    when(atletaRepository.existsByNif("111111111")).thenReturn(false);
    when(atletaRepository.existsByCc("11111111")).thenReturn(false);
    when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.of(escalaoFixture));
    when(atletaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

    Atleta resultado = atletaService.registar(novo);

    assertThat(resultado.getAtivo()).isTrue();

    // ArgumentCaptor verifica o objeto Quota criado automaticamente
    ArgumentCaptor<Quota> quotaCaptor = ArgumentCaptor.forClass(Quota.class);
    verify(quotaRepository).save(quotaCaptor.capture());
    Quota quota = quotaCaptor.getValue();
    assertThat(quota.getEstado()).isEqualTo(EstadoQuota.pendente);
    assertThat(quota.getValor()).isEqualTo(BusinessConstants.QUOTA_VALOR_PADRAO);
    assertThat(quota.getPeriodo()).matches("\\d{4}-\\d{2}"); // formato AAAA-MM
}
```

O `verify(atletaRepository, never()).save(any())` nos cenários de erro é igualmente importante — garante que o sistema não chega sequer a tentar guardar quando a validação falha:

```java
@Test
@DisplayName("registar — lança exceção quando NIF já existe")
void registar_nifDuplicado_lancaExcecao() {
    Atleta novo = new Atleta();
    novo.setNif("987654321"); novo.setCc("99999999"); novo.setEscalao(escalaoFixture);
    when(atletaRepository.existsByNif("987654321")).thenReturn(true);

    assertThatThrownBy(() -> atletaService.registar(novo))
        .isInstanceOf(IllegalArgumentException.class)
        .hasMessage("Já existe um atleta com este NIF.");

    verify(atletaRepository, never()).save(any()); // sem gravação
    verify(quotaRepository, never()).save(any()); // sem quota criada
}
```

==== `marcarAtrasosAnteriores` — `saveAll` e Estado por Enum

O teste do serviço de quotas verifica que `saveAll` é chamado uma única vez com a lista completa de quotas a atualizar — a gravação em bloco é mais eficiente do que um `save` por iteração. O cenário sem quotas elegíveis verifica que nenhuma gravação individual é feita:

```java
@Test
@DisplayName("marcarAtrasosAnteriores — atualiza quotas pendentes de períodos anteriores")
void marcarAtrasosAnteriores_atualizaEstado() {
    Quota q1 = quotaComEstado(EstadoQuota.pendente);
    Quota q2 = quotaComEstado(EstadoQuota.pendente);
    when(quotaRepository.findByEstadoAndPeriodoLessThan(EstadoQuota.pendente, "2026-05"))
        .thenReturn(List.of(q1, q2));

    quotaService.marcarAtrasosAnteriores("2026-05");

    assertThat(q1.getEstado()).isEqualTo(EstadoQuota.atraso);
    assertThat(q2.getEstado()).isEqualTo(EstadoQuota.atraso);
    verify(quotaRepository).saveAll(any()); // gravação em bloco
}

@Test
@DisplayName("marcarAtrasosAnteriores — sem quotas em atraso não chama save")
void marcarAtrasosAnteriores_semQuotas_naoGuarda() {
    when(quotaRepository.findByEstadoAndPeriodoLessThan(any(), any())).thenReturn(List.of());

    quotaService.marcarAtrasosAnteriores("2026-05");

    verify(quotaRepository, never()).save(any()); // zero gravações
}
```

==== `registarEmLote` — Limite de 14 Atletas e Re-submissão

O `ConvocatoriaServiceTest` testa os dois cenários mais críticos do módulo desportivo. O teste do limite de 14 usa `Collections.nCopies(15, UUID.randomUUID())` para criar uma lista de 15 IDs sem ter de os construir manualmente:

```java
@Test
@DisplayName("registarEmLote — lança exceção quando lista tem mais de 14 atletas")
void registarEmLote_maisDe14Atletas_lancaExcecao() {
    List<UUID> ids = java.util.Collections.nCopies(15, UUID.randomUUID());
    when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));

    assertThatThrownBy(() -> convocatoriaService.registarEmLote(eventoId, ids))
        .isInstanceOf(IllegalArgumentException.class)
        .hasMessage("Não é possível convocar mais de 14 atletas.");

    verify(convocatoriaRepository, never()).save(any());
}
```

O teste de re-submissão verifica que a convocatória anterior é apagada antes de criar a nova, usando `verify(convocatoriaRepository).deleteAll(List.of(antiga))` com a lista exata:

```java
@Test
@DisplayName("registarEmLote — apaga convocatórias anteriores antes de criar novas")
void registarEmLote_comConvocatoriasExistentes_apagaAntes() {
    Convocatoria antiga = new Convocatoria();
    when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
    when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of(antiga));
    when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));

    convocatoriaService.registarEmLote(eventoId, List.of(atletaId));

    verify(convocatoriaRepository).deleteAll(List.of(antiga)); // apaga a lista exata
}
```

==== `marcarPaga` — Verificação do E-mail e Idempotência

O `QuotaServiceTest` verifica que ao marcar uma quota como paga o `emailService.enviarRecibo` é chamado com os argumentos corretos — incluindo o e-mail, o nome e o NIF do atleta — usando `eq()` para os campos fixos e `anyString()` para a data (gerada no momento):

```java
@Test
@DisplayName("marcarPaga — altera estado para paga e envia email com recibo")
void marcarPaga_quotaPendente_marcaEEnviaEmail() {
    Quota quota = quotaComEstado(EstadoQuota.pendente);
    quota.setAtleta(atletaFixture); quota.setPeriodo("2026-04"); quota.setValor(50.0);
    when(quotaRepository.findById(quotaId)).thenReturn(Optional.of(quota));
    when(quotaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

    Quota resultado = quotaService.marcarPaga(quotaId);

    assertThat(resultado.getEstado()).isEqualTo(EstadoQuota.paga);
    assertThat(resultado.getDataPagamento()).isEqualTo(LocalDate.now());
    verify(emailService).enviarRecibo(
        eq("ana@belavida.pt"), eq("Ana Silva"), eq("123456789"),
        eq("2026-04"), eq(50.0), anyString() // data gerada dinamicamente
    );
}

@Test
@DisplayName("marcarPaga — lança exceção quando quota já está paga")
void marcarPaga_quotaJaPaga_lancaExcecao() {
    Quota quota = quotaComEstado(EstadoQuota.paga);
    when(quotaRepository.findById(quotaId)).thenReturn(Optional.of(quota));

    assertThatThrownBy(() -> quotaService.marcarPaga(quotaId))
        .isInstanceOf(IllegalArgumentException.class)
        .hasMessage("Esta quota já se encontra paga.");

    verify(quotaRepository, never()).save(any());
    verify(emailService, never()).enviarRecibo(any(), any(), any(), any(), any(), any());
}
```

=== Cobertura dos Testes Unitários

#figure(
  caption: [Sumário dos testes unitários por classe de _service_],
  table(
    columns: (35%, 12%, 53%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Classe de Teste*], [*Testes*], [*Métodos Cobertos*],
    [`QuotaServiceTest`], [20], [`listarPendentes`, `marcarAtrasosAnteriores`, `listarPorAtleta`, `criar`, `marcarPaga`, `registarNotificacao`, `gerarRelatorioPerformance`, `gerarRelatorioMensal`],
    [`AtletaServiceTest`], [18], [`listarAtivos`, `listarInativos`, `listarAtivosPorEvento`, `registar`, `atualizar`, `buscarPorId`, `desativar`],
    [`ConvocatoriaServiceTest`], [13], [`listarPorEvento`, `listarPorAtleta`, `registarEmLote`, `marcarNotificado`],
    [`EventoServiceTest`], [17], [`listarTodos`, `listarProximos`, `listarPorTipo`, `criar`, `buscarPorId`, `atualizar`, `cancelar`],
    [`PresencaServiceTest`], [12], [`listarPorEvento`, `listarPorAtleta`, `registarEmLote`, `calcularAssiduidade`],
    [`EscalaoServiceTest`], [6], [`listarAtivos`, `criar`, `editar`],
    [`UtilizadorServiceTest`], [8], [`listar`, `criar`, `desativar`],
    [*Total*], [*94*], [],
  )
)

== Testes de Integração

=== Estrutura e Convenções

Os testes de integração verificam o comportamento completo do sistema através da camada HTTP. A diferença fundamental para os testes unitários está na anotação de classe: em vez de `@ExtendWith(MockitoExtension.class)`, usa-se `@SpringBootTest` + `@AutoConfigureMockMvc`, que arranca o contexto Spring completo, incluindo o `SecurityConfig` e o `JwtAuthFilter`.

A autenticação é simulada com `@WithMockUser(roles = "...")` do módulo `spring-security-test`, que injeta um utilizador autenticado com o perfil indicado no contexto de segurança — sem precisar de um token JWT real. O `@MockitoBean` substitui os _services_ externos (`EmailService`) por mocks, garantindo que os testes não fazem chamadas SMTP reais.

```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("AtletaController — Testes de Integração")
class AtletaControllerTest {

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;

    @MockitoBean AtletaService atletaService;  // mock — controla o comportamento
    @MockitoBean EmailService emailService;    // mock — sem emails reais

    // testes a seguir...
}
```

Cada teste verifica três dimensões: o código HTTP correto, o corpo da resposta JSON e, nos cenários de RBAC, que os perfis errados são bloqueados.

#prompt-box[
  Para o `AtletaController`, gera testes de integração com Spring MockMvc e
  `@WithMockUser`. Cobre: GET da lista com STAFF (200), GET sem autenticação
  (401), POST com STAFF (201), POST com TREINADOR (403), POST com NIF
  duplicado (400). O `EmailService` deve ser substituído por `@MockitoBean`.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial especificava os códigos HTTP
  esperados explicitamente porque, sem isso, o modelo gerava asserções vagas
  como `andExpect(status().is2xxSuccessful())` que não distinguem 200 de 201.
  A primeira versão do _prompt_ incluía também a instrução "H2 em memória",
  que foi removida numa iteração posterior após a migração para Testcontainers. Esta alteração — documentada na secção de ferramentas — garantiu que os
  testes de integração exercitam o mesmo motor de base de dados que corre em
  produção. A segunda iteração adicionou ainda os testes de RBAC cruzado —
  TREINADOR a tentar escrever em atletas, STAFF a tentar criar eventos — que
  não estavam no _prompt_ original mas foram identificados como lacuna após
  revisão da primeira versão gerada. Estes testes de "perfil errado" são os
  mais valiosos do ponto de vista de segurança.]
]

=== Casos de Teste Representativos

==== Testes de RBAC — 401 vs 403

A distinção entre 401 (sem autenticação) e 403 (autenticado mas sem permissão) é verificada sistematicamente para cada _endpoint_:

```java
// Sem autenticação — deve devolver 401
@Test
@DisplayName("GET /api/atletas — sem autenticação devolve 401")
void listarAtivos_semAuth_401() throws Exception {
    mockMvc.perform(get("/api/atletas"))
        .andExpect(status().isUnauthorized());
}

// TREINADOR a tentar escrever — deve devolver 403
@Test
@WithMockUser(roles = "TREINADOR")
@DisplayName("POST /api/atletas — TREINADOR devolve 403")
void registar_comTreinador_403() throws Exception {
    mockMvc.perform(post("/api/atletas")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{}"))
        .andExpect(status().isForbidden());
}

// STAFF com dados válidos — deve devolver 201 com o corpo correto
@Test
@WithMockUser(roles = "STAFF")
@DisplayName("POST /api/atletas — STAFF com dados válidos devolve 201")
void registar_comStaff_201() throws Exception {
    Atleta novo = new Atleta(); novo.setId(UUID.randomUUID()); novo.setNome("Bruno");
    when(atletaService.registar(any())).thenReturn(novo);

    mockMvc.perform(post("/api/atletas")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"nome\":\"Bruno\",\"nif\":\"111111111\",\"cc\":\"11111111\"}"))
        .andExpect(status().isCreated())
        .andExpect(jsonPath("$.nome").value("Bruno")); // verifica o corpo JSON
}
```

Esta tríade — 401 sem _auth_, 403 com perfil errado, 2xx com perfil correto — foi replicada para todos os _endpoints_ de escrita em todos os _controllers_, formando a "espinha dorsal" de 40+ testes de autorização que verificam o RBAC completo do sistema.

==== Propagação de Erros do _Service_

Os erros de negócio lançados pelos _services_ como `IllegalArgumentException` devem ser propagados ao cliente como HTTP 400. O teste de NIF duplicado verifica esta propagação:

```java
@Test
@WithMockUser(roles = "STAFF")
@DisplayName("POST /api/atletas — NIF duplicado devolve 400")
void registar_nifDuplicado_400() throws Exception {
    when(atletaService.registar(any()))
        .thenThrow(new IllegalArgumentException("Já existe um atleta com este NIF."));

    mockMvc.perform(post("/api/atletas")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"nome\":\"X\",\"nif\":\"987654321\",\"cc\":\"12345678\"}"))
        .andExpect(status().isBadRequest());
}
```

==== Cobertura Vertical — Todos os Métodos HTTP

O `AtletaControllerTest` cobre todos os métodos HTTP do _endpoint_, testando tanto o perfil autorizado como os bloqueados:

```java
// PUT — TREINADOR bloqueado, STAFF autorizado
@Test @WithMockUser(roles = "TREINADOR")
@DisplayName("PUT /api/atletas/{id} — TREINADOR devolve 403")
void atualizar_comTreinador_403() throws Exception {
    mockMvc.perform(put("/api/atletas/{id}", UUID.randomUUID())
        .contentType(MediaType.APPLICATION_JSON).content("{\"nome\":\"X\"}"))
        .andExpect(status().isForbidden());
}

@Test @WithMockUser(roles = "STAFF")
@DisplayName("PUT /api/atletas/{id} — STAFF devolve 200")
void atualizar_comStaff_200() throws Exception {
    Atleta atualizado = new Atleta(); atualizado.setNome("Novo Nome");
    when(atletaService.atualizar(any(), any())).thenReturn(atualizado);
    mockMvc.perform(put("/api/atletas/{id}", UUID.randomUUID())
        .contentType(MediaType.APPLICATION_JSON).content("{\"nome\":\"Novo Nome\"}"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.nome").value("Novo Nome"));
}
```

=== Cobertura dos Testes de Integração

#figure(
  caption: [Sumário dos testes de integração por _controller_],
  table(
    columns: (38%, 10%, 52%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Classe de Teste*], [*Testes*], [*Cenários Principais*],
    [`AtletaControllerTest`], [14], [STAFF/TREINADOR/sem-auth; NIF duplicado; GET por ID; desativar],
    [`QuotaControllerTest`], [13], [TREINADOR sem acesso (403); pagar; notificar; relatório PDF],
    [`EventoControllerTest`], [14], [STAFF vs TREINADOR; criação no passado; cancelar inexistente],
    [`UtilizadorControllerTest`], [11], [Apenas DIRETOR; STAFF e TREINADOR bloqueados (403)],
    [`EscalaoControllerTest`], [10], [TREINADOR sem escrita (403); nome duplicado; editar inexistente],
    [`ConvocatoriaControllerTest`], [12], [STAFF sem acesso (403); limite 14 atletas; notificar; _paths_ de erro],
    [`PresencaControllerTest`], [9], [STAFF sem acesso (403); evento futuro (400); assiduidade],
    [`ResultadoControllerTest`], [7], [204 sem resultado; 400 tipo não-jogo; STAFF sem acesso (403)],
    [`ApiApplicationTests`], [1], [_Context loads_ — contexto Spring Boot arranca sem erros],
    [*Total*], [*91*], [],
  )
)

=== Correções ao Código de Produção Derivadas dos Testes

A execução da suite revelou dois problemas no código de produção que só foram identificados porque os testes formalizaram o comportamento esperado:

*`SecurityConfig` — `AuthenticationEntryPoint` em falta:* os testes que verificavam `401` para pedidos sem _token_ falhavam sistematicamente com `403`. O Spring Security, sem `AuthenticationEntryPoint` explícito, usa o `AccessDeniedHandler` para pedidos não autenticados — devolvendo 403 em ambos os casos. A distinção 401/403 é essencial para o _frontend_ saber se deve redirecionar para o _login_ ou mostrar "acesso negado".

*`QuotaService` — estado `atraso` nunca atribuído:* quotas `pendente` de meses anteriores nunca transitavam para `atraso`, tornando impossível distinguir uma quota do mês atual de uma em atraso há três meses. Implementado `marcarAtrasosAnteriores()` e integrado no `QuotaScheduler`. Coberto por dois casos unitários dedicados no `QuotaServiceTest`.

#prompt-box[
  Os testes de integração para o `UtilizadorController` estão a falhar com 403 em vez de 401 para pedidos sem autenticação. O `SecurityConfig` não tem `AuthenticationEntryPoint` configurado. Como resolvo sem quebrar os testes de RBAC existentes?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[Este _prompt_ de diagnóstico ilustra como os testes revelaram um _bug_ real no código de produção. O modelo identificou a causa em segundos — o Spring Security, sem `AuthenticationEntryPoint`, usa o `AccessDeniedHandler` para ambos os casos — e sugeriu `.exceptionHandling(ex -> ex.authenticationEntryPoint(...))`. A instrução "sem quebrar os testes de RBAC existentes" foi adicionada após a primeira sugestão do modelo introduzir uma alteração que fazia os 403 de autorização passarem a devolver 401. O _prompt_ de refinamento corrigiu este efeito secundário.]
]

== Análise de Cobertura de Código (JaCoCo)

=== Resultados Globais

*Total de testes: 185 — 185/185 PASSED — BUILD SUCCESSFUL*

#figure(
  caption: [Cobertura global de código (JaCoCo 0.8.11)],
  table(
    columns: (25%, 20%, 20%, 20%),
    align: (left, center, center, center),
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Métrica*], [*Coberto*], [*Total*], [*Cobertura*],
    [Instruções], [2 203], [4 721], [*47 %*],
    [Linhas], [471], [968], [*49 %*],
    [_Branches_], [54], [104], [*52 %*],
    [Métodos], [125], [169], [*74 %*],
  )
)

A diferença entre a cobertura de métodos (74%) e de instruções (47%) não é contraditória — explica-se pelo peso do `EmailService` e do `PdfService`. Estes têm poucos métodos mas cada um contém dezenas de instruções (construção de mensagens MIME, geração de tabelas iText). Como estão inteiramente substituídos por objetos simulados (_mocks_), as suas instruções internas nunca são executadas, desequilibrando a métrica de instruções face à de métodos.

=== Cobertura por Classe

#figure(
  caption: [Cobertura dos _services_],
  table(
    columns: (35%, 15%, 50%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Classe*], [*Cobertura*], [*Notas*],
    [`AtletaService`], [*100 %*], [Todos os métodos, _paths_ de erro e validações],
    [`ConvocatoriaService`], [*100 %*], [Incluindo limites (> 14 atletas, tipo não-jogo)],
    [`EscalaoService`], [*100 %*], [Criar, editar, listar],
    [`EventoService`], [*100 %*], [Todos os _paths_ de validação],
    [`UtilizadorService`], [*100 %*], [Incluindo simulação de resposta Supabase via `RestTemplate` mock],
    [`SecurityConfig`], [*100 %*], [Carregado nos testes de integração],
    [`QuotaService`], [*99 %*], [4 instruções não cobertas: _branch_ com lista vazia no cálculo de assiduidade],
  )
)

#figure(
  caption: [Cobertura dos _controllers_],
  table(
    columns: (35%, 15%, 50%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Classe*], [*Cobertura*], [*_Endpoints_ Testados*],
    [`UtilizadorController`], [*100 %*], [GET, POST, PUT desativar],
    [`EscalaoController`], [*100 %*], [GET, POST, PUT; RBAC TREINADOR → 403],
    [`PresencaController`], [*100 %*], [GET presenças/assiduidade, POST lote; evento futuro → 400],
    [`ResultadoController`], [*100 %*], [GET (com/sem resultado → 200/204), POST; treino → 400],
    [`ConvocatoriaController`], [*100 %*], [GET, POST lote, POST notificar; todos os _paths_ de erro],
    [`EventoController`], [*83 %*], [`/proximos` sem teste de autenticação explícito],
    [`QuotaController`], [*74 %*], [GET pendentes/todas/atleta, POST criar/pagar/notificar],
    [`AtletaController`], [*63 %*], [GET, POST, PUT, DELETE; `por-evento` sem teste de integração],
    [`QuotaSchedulerController`], [*50 %*], [Apenas o _endpoint_ principal],
  )
)

=== Classes com Cobertura Baixa — Justificação

#figure(
  caption: [Classes com cobertura baixa e justificação técnica],
  table(
    columns: (22%, 12%, 66%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Classe*], [*Cob.*], [*Justificação*],
    [`EmailService`], [*0 %*], [Dependência externa (JavaMail/SMTP), simulada em todos os testes. Testar requereria servidor SMTP de teste (GreenMail), fora do âmbito.],
    [`PdfService`], [*0 %*], [Saída binária (iTextPDF). Comparação de PDFs renderizados está fora do âmbito desta fase.],
    [`JwtAuthFilter`], [*21 %*], [Exercitado com `@WithMockUser` nos testes de integração, mas sem token JWT real. O _path_ de verificação JWKS e validação de assinatura criptográfica não é executado nos testes automatizados.],
    [`QuotaScheduler`], [*35 %*], [`@Scheduled` difícil de acionar deterministicamente em contexto de teste; `@PostConstruct` encontra a base de dados vazia (sem atletas registados no contentor de teste) e não gera quotas.],
    [`PresencaService`], [*6 %*], [Coberto por 12 testes unitários (`listarPorEvento`, `registarEmLote`, `calcularAssiduidade`); a baixa cobertura JaCoCo deve-se ao facto de o método `calcularAssiduidade()` conter lógica de agregação com múltiplos ramos condicionais que não são todos exercitados pelos cenários de teste atuais.],
    [`ResultadoService`], [*7 %*], [Não incluído nos testes unitários desta fase; coberto indiretamente pelos testes de integração do _controller_.],
  )
)

#prompt-box[
  Gera o relatório JaCoCo e interpreta os resultados. O que explica a diferença entre 74% de métodos cobertos e 47% de instruções? Que classes têm 0% e porquê?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A pergunta sobre a diferença entre métricas surgiu após observar os números aparentemente contraditórios. O modelo explicou o desequilíbrio causado pelo `EmailService` e `PdfService` — poucos métodos, muitas instruções, tudo simulado. Esta análise orientou a decisão de trabalho futuro: focar em `PresencaService` e `ResultadoService`, onde o ganho em instruções seria proporcional ao esforço, em vez de tentar testar o `EmailService` com GreenMail (alto esforço, baixo ganho prático para este contexto).]
]
== Testes End-to-End com Playwright

=== Motivação e Âmbito

Os testes unitários e de integração validam o comportamento do _backend_
em isolamento. Contudo, não verificam se o _frontend_ React comunica
corretamente com a API, se o RBAC é respeitado na interface visual ou se
os fluxos de trabalho completos — da interação do utilizador à persistência
na base de dados — funcionam como esperado. Para cobrir esta dimensão
ponta-a-ponta, foram implementados testes E2E (_End-to-End_) com
*Playwright 1.59.1*.

O Playwright controla um _browser_ real (Chromium) de forma programática,
simulando exatamente as interações que um utilizador executaria: navegar
para um URL, preencher formulários, clicar em botões e verificar que o
conteúdo da página corresponde ao esperado. Ao contrário dos testes de
integração com MockMvc, os testes E2E exercitam o sistema completo —
_frontend_, _backend_ e base de dados PostgreSQL — sem qualquer componente
simulado.

=== Configuração

Os testes E2E correm contra a aplicação em execução local, com o _frontend_
Vite na porta 5173 e o _backend_ Spring Boot na porta 8080. A autenticação
é realizada com credenciais reais de contas de teste criadas no Supabase,
uma por perfil:

```typescript
// playwright.config.ts
export default defineConfig({
  testDir: './e2e',
  use: {
    baseURL: 'http://localhost:5173',
    headless: true,
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
  ],
});
```

Para evitar repetir o fluxo de _login_ em cada teste, cada ficheiro de especificação define um _helper_ local de autenticação que realiza o _login_ e navega para a secção adequada antes de cada grupo de testes:

```typescript
// Padrão utilizado em cada ficheiro de testes (ex.: dashboard.spec.ts)
async function loginComoDiretor(page: Page) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill('director@belavida.pt');
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
}
```

Os seletores utilizam as APIs de acessibilidade do Playwright (`getByRole`, `getByPlaceholder`, `getByLabel`) em vez de atributos `data-testid`, tornando os testes mais robustos face a alterações de estrutura DOM e mais próximos de como um utilizador real interage com a aplicação.

=== Cobertura dos Testes E2E

Os 48 testes estão organizados em ficheiros por módulo, cada um cobrindo
o fluxo principal e os cenários de RBAC para os perfis relevantes:

#figure(
  caption: [Distribuição dos testes E2E por módulo],
  table(
    columns: (30%, 10%, 60%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Ficheiro*], [*Testes*], [*Cenários Cobertos*],
    [`login.spec.ts`], [4], [Verificação do formulário; validação de campos obrigatórios; credenciais inválidas (mensagem de erro); _login_ com Diretor e redirecionamento para _dashboard_],
    [`atletas.spec.ts`], [7], [Listagem e pesquisa por nome/NIF (Diretor); formulário de registo e validação; RBAC — Staff vê botão Novo Atleta, Treinador não vê],
    [`dashboard.spec.ts`], [15], [RBAC nos KPIs — Diretor vê dados financeiros e de assiduidade; Staff vê Mensalidades Pendentes e Relatório Financeiro; Treinador sem acesso financeiro; _sidebar_ adaptada por perfil],
    [`utilizadores.spec.ts`], [7], [Listagem, formulário de criação, validação e cancelamento (Diretor); RBAC — Treinador e Staff sem link de Utilizadores na _sidebar_],
    [`mensalidades.spec.ts`], [6], [Listagem e pesquisa de mensalidades (Diretor); RBAC — Staff com acesso ao módulo, Treinador sem link no menu],
    [`agenda.spec.ts`], [9], [Treinador pode planear evento (formulário, campos e cancelamento); Staff e Diretor têm visualização sem acesso a escrita (sem botão Novo Evento)],
    [*Total*], [*48*], []
  )
)

=== Exemplo de Teste Representativo

O teste seguinte verifica o fluxo de criação de utilizadores pelo Diretor:
abre o formulário, submete-o vazio e confirma que as quatro mensagens de
validação são apresentadas. Esta interação exercita simultaneamente o
_frontend_ React e o RBAC da _sidebar_ (apenas o Diretor acede a este módulo):

```typescript
// utilizadores.spec.ts
async function loginENavegar(page: Page) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill('director@belavida.pt');
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
  await page.getByRole('link', { name: 'Utilizadores', exact: true }).click();
  await page.waitForURL(/\/dashboard\/users/);
}

test('submissão sem campos obrigatórios mostra erros de validação', async ({ page }) => {
  await loginENavegar(page);
  await page.getByRole('button', { name: 'Novo Utilizador' }).click();
  await page.getByRole('button', { name: 'Criar Conta' }).click();
  await expect(page.getByText('Nome é obrigatório')).toBeVisible();
  await expect(page.getByText('E-mail é obrigatório')).toBeVisible();
  await expect(page.getByText('Perfil é obrigatório')).toBeVisible();
  await expect(page.getByText('Palavra-passe é obrigatória')).toBeVisible();
});
```

Este padrão é consistente em toda a _suite_: cada ficheiro define o seu
próprio _helper_ de autenticação local e os seletores utilizam as APIs de
acessibilidade do Playwright (`getByRole`, `getByPlaceholder`, `getByText`,
`getByLabel`) em vez de atributos `data-testid`.

#prompt-box[
  Os testes unitários e de integração validam o _backend_ mas não verificam
  se o _frontend_ funciona corretamente com a API real. Que ferramenta de
  testes E2E se adequa a um projeto React + Spring Boot e como estruturo os
  testes para cobrir os três perfis de utilizador sem repetir o fluxo de
  _login_ em cada teste?

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ inicial perguntava "como testar o
  _frontend_", ao qual o modelo listou Cypress e Playwright como as duas
  principais opções. A escolha do Playwright ficou a dever-se ao suporte
  nativo a múltiplos perfis de _browser_ e à integração com as APIs de
  acessibilidade, que permitem selecionar elementos por papel semântico e
  texto visível sem acoplamento à estrutura DOM. O modelo sugeriu inicialmente
  a adição de atributos `data-testid` aos componentes React, mas esta
  abordagem foi preterida em favor das APIs de acessibilidade do Playwright
  (`getByRole`, `getByPlaceholder`, `getByLabel`), mais robustas face a
  alterações de estrutura DOM e mais próximas de como um utilizador real
  interage com a aplicação.]
]

== Matriz de Rastreabilidade RF → Testes

#figure(
  caption: [Matriz de rastreabilidade — RF → Testes],
  table(
    columns: (8%, 35%, 10%, 12%, 12%),
    align: (center, left, center, center, center),
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*RF*], [*Descrição*], [*T. Unit.*], [*T. Int.*], [*Coberto*],
    [RF01], [Gestão de contas de utilizadores], [4], [7], [✅],
    [RF02], [Autenticação e RBAC], [—], [40+], [✅],
    [RF03], [Registo de novos atletas], [5], [2], [✅],
    [RF04], [Consulta e edição de atletas], [6], [2], [✅],
    [RF05], [Desativação de atletas (_soft delete_)], [3], [1], [✅],
    [RF06], [Gestão de quotas e notificações], [8], [7], [✅],
    [RF07], [Agendamento de eventos desportivos], [8], [7], [✅],
    [RF08], [Registo de assiduidade], [2], [4], [✅],
    [RF09], [Elaboração de convocatórias], [6], [4], [✅],
    [RF10], [Notificação de convocatória por e-mail], [3], [3], [✅],
    [RF11], [Relatório financeiro], [2], [1], [✅],
    [RF12], [Relatório de performance e assiduidade], [2], [—], [✅],
    [RF13], [Registo de resultados de jogos], [—], [5], [✅],
  )
)

#figure(
  caption: [Detalhe dos requisitos críticos — nome exato dos testes],
  table(
    columns: (10%, 42%, 48%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*RF*], [*Requisito verificado*], [*Testes correspondentes*],
    [RF01.3], [Rejeitar e-mail duplicado], [`UST::criar_emailDuplicado_lancaExcecao`\ `UCT::criar_emailDuplicado_400`],
    [RF02.3], [Bloquear pedidos sem _auth_ com 401], [8 testes `*_semAuth_401` — um por _controller_],
    [RF03.5], [Rejeitar NIF ou CC duplicados], [`AST::registar_nifDuplicado_lancaExcecao`\ `AST::registar_ccDuplicado_lancaExcecao`],
    [RF03.7], [Criar quota do mês após registo], [`AST::registar_dadosValidos_criaAtletaE Quota`\ (via ArgumentCaptor)],
    [RF06.2], [_Scheduler_: marcar quotas em atraso], [`QST::marcarAtrasosAnteriores_atualiza Estado`\ `QST::marcarAtrasosAnteriores_semQuotas_ naoGuarda`],
    [RF08.1], [Bloquear presenças em eventos futuros], [`PCT::registarEmLote_eventoFuturo_400`],
    [RF09.3], [Máximo 14 atletas por convocatória], [`CST::registarEmLote_maisDe14Atletas_lanca Excecao`\ `CCT::registarEmLote_limiteExcedido_400`],
    [RF13.1], [Resultado só para eventos tipo jogo], [`RCT::gravarResultado_naoEJogo_400`],
  )
)

#prompt-box[
  Gera a matriz de rastreabilidade que mapeia cada RF01–RF13 aos testes que o verificam. Para cada RF indica o requisito de sistema específico e o nome exato do método de teste.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ forçou uma análise bidirecional: a partir dos requisitos, identificar os testes existentes que os cobrem. Isto revelou RF12 e RF13 com cobertura apenas por testes de integração, sinalizando a ausência de `PresencaServiceTest` e `ResultadoServiceTest` como lacuna a colmatar. Sem esta análise, a lacuna passaria despercebida — as métricas de cobertura JaCoCo não são suficientes para confirmar que todos os requisitos estão cobertos, pois medem linhas de código e não intenção de negócio.]
]

== Avaliação da Qualidade — ISO/IEC 25010

=== Escala de Avaliação e Âmbito

A avaliação segue a norma ISO/IEC 25010:2023, aplicada ao _backend_ Spring Boot no _commit_ `a5602c07`, suportada pelos 185 testes JUnit 5 e pelo relatório JaCoCo.

#figure(
  caption: [Escala de avaliação utilizada],
  table(
    columns: (22%, 78%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else { white },
    [*Nível*], [*Significado*],
    [*Bom*], [Implementado deliberadamente com evidência forte nos testes],
    [*Adequado*], [Funcional mas com lacunas conhecidas e documentadas],
    [*Insuficiente*], [Parcial ou acidental; requer atenção antes de produção],
    [*Fora de âmbito*], [Não aplicável a este componente ou fase],
  )
)

=== Resultados por Característica

*_Functional Suitability_ — Bom.* 13/13 RFs implementados e mapeados na matriz de rastreabilidade. 185/185 testes JUnit 5 passam. As validações críticas estão todas implementadas: NIF/CC únicos, escalão obrigatório, limite de 14 convocados, resultado exclusivo para jogos e bloqueio de presenças em eventos futuros. Códigos HTTP semanticamente corretos: 201 na criação, 204 sem conteúdo, 400 para erros de negócio, 401/403 para autenticação/autorização.

*_Performance Efficiency_ — Adequado.* Arquitetura _stateless_ (JWT sem sessão no servidor) favorece baixa latência. Contudo, `gerarRelatorioPerformance()` executa `findAll()` nos repositórios de presenças e convocatórias em _loop_ por atleta — padrão N+1 que não escalaria para clubes com histórico longo. A geração de PDF é síncrona no _thread_ HTTP, podendo tornar-se um gargalo. Não foram realizados testes de carga formais.

*_Compatibility_ — Bom.* API exclusivamente JSON/PDF — contrato claro e _standard_. CORS configurado explicitamente com origem externalizada para a propriedade `cors.allowed-origin` via `@Value`, com valor por defeito `http://localhost:5173` para desenvolvimento e sobreposto por variável de ambiente em produção sem recompilação.

*_Usability_ — Fora de âmbito (parcial).* Aplica-se ao _frontend_ React, fora do âmbito deste relatório. Do ponto de vista da API: URLs consistentes com REST semântico, mensagens de erro descritivas em português, distinção 401/403 corretamente implementada. Ausência de documentação OpenAPI/Swagger é a principal lacuna.

*_Reliability_ — Adequado.* Validação defensiva em todos os _services_ — `IllegalArgumentException` capturada como HTTP 400 em vez de _stack trace_ exposto. `QuotaScheduler` com `try/catch` explícito para quotas duplicadas. Não existe mecanismo de _retry_ para e-mails falhados: falha SMTP resulta em perda silenciosa da notificação.

*_Security_ — Bom.* RBAC completo com 3 perfis, verificado por 40+ testes de autorização. Distinção 401/403 correta. Assinatura JWT verificada criptograficamente via JWKS do Supabase (ES256/ECDSA P-256) com JJWT 0.12.6 — tokens forjados são rejeitados antes de qualquer acesso à base de dados. _Logging_ estruturado via SLF4J/Logback sem exposição de dados pessoais.

*_Maintainability_ — Bom.* Arquitetura de 3 camadas bem separadas: _controllers_ sem lógica de negócio, _services_ sem conhecimento de HTTP. Injeção de dependências pelo construtor (não `@Autowired` em campos) facilita os testes unitários. 185 testes JUnit 5 com nomes descritivos em português e `@DisplayName` legíveis por elementos não técnicos; complementados por 48 testes E2E Playwright 1.59.1 que cobrem Login, Atletas, _Dashboard_, Utilizadores, Mensalidades e Agenda com verificação RBAC ponta-a-ponta para os três perfis. JaCoCo integrado no _build_ e relatório HTML gerado automaticamente em cada execução com `finalizedBy jacocoTestReport`.

*_Portability_ — Bom.* Java 21 LTS (suporte até 2031) e Spring Boot 3.5.x garantem longevidade. _Fat JAR_ executável em qualquer JVM 21+; Dockerfile multi-stage (JDK Alpine para _build_, JRE Alpine para _runtime_) garante _deployment_ reproduzível em qualquer máquina com Docker instalado. Configurações sensíveis (SMTP, chave Supabase, CORS) externalizadas para variáveis de ambiente via `.env`, sem segredos no repositório.

#figure(
  caption: [Sumário ISO/IEC 25010 — BelaVida _Backend_],
  table(
    columns: (35%, 18%, 47%),
    align: left,
    stroke: (dash: "densely-dotted", thickness: 0.75pt),
    fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
    [*Característica*], [*Nível*], [*Evidência Principal*],
    [_Functional Suitability_], [*Bom*], [13/13 RFs; 185/185 testes JUnit 5 passam],
    [_Performance Efficiency_], [*Adequado*], [Arquitetura _stateless_; padrão N+1 no relatório de _performance_],
    [_Compatibility_], [*Bom*], [REST/JSON + Supabase JWT; CORS externalizado via `@Value`],
    [_Usability_], [*Fora de âmbito*], [API com nomenclatura consistente; sem OpenAPI],
    [_Reliability_], [*Adequado*], [Validação defensiva; sem _retry_ para SMTP],
    [_Security_], [*Bom*], [RBAC com 40+ testes; verificação JWT ES256 via JWKS; SLF4J sem dados pessoais],
    [_Maintainability_], [*Bom*], [3 camadas; 185 testes JUnit + 48 E2E Playwright; JaCoCo no _build_],
    [_Portability_], [*Bom*], [Dockerfile multi-stage; _docker-compose_ orquestra os serviços; configuração externalizada via `.env`],
  )
)

#prompt-box[
  Com base nos testes implementados, no relatório JaCoCo e nos requisitos, avalia a qualidade do _backend_ segundo a ISO/IEC 25010. Para cada característica indica o nível e justifica com evidências concretas dos artefactos de teste.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[A instrução de "justificar com evidências concretas" foi fundamental — sem ela, o modelo gerava avaliações teóricas sobre como um sistema deste tipo "deveria" comportar-se. O "Bom" em _Functional Suitability_ é sustentado pelos 185 testes passados; o "Bom" em _Security_ pela verificação criptográfica JWT via JWKS implementada com JJWT 0.12.6 e pelo _logging_ estruturado sem dados pessoais. Esta abordagem torna a avaliação auditável — qualquer afirmação tem um artefacto de suporte identificável.]
]

== Testes de Aceitação e Verificação do SRS

=== Testes de Aceitação com os _Stakeholders_

Para cada perfil foram executados cenários de uso reais, com os _stakeholders_ a validar que o comportamento observado corresponde às suas necessidades operacionais.

*Cenário A — _Staff_ Administrativo:* registo de um novo atleta com todos os campos, incluindo dados médicos; verificação de que a quota do mês é criada automaticamente com estado "Pendente"; marcação de pagamento com receção do recibo por e-mail; envio de notificação de cobrança a atleta com quota em atraso.

*Cenário B — Treinador:* criação de treino recorrente para o escalão de Seniores; marcação de presenças num treino passado com a opção "Marcar todos Presentes"; criação de convocatória com visualização das faltas recentes de cada atleta; envio de notificação por e-mail; registo do resultado final e sets de um jogo disputado.

*Cenário C — Direção:* consulta do _dashboard_ financeiro; _download_ do relatório PDF com sumário executivo; identificação de atletas com assiduidade abaixo de 50%; gestão de contas de funcionários.

Todos os cenários foram executados com sucesso e os _stakeholders_ confirmaram que as funcionalidades resolvem os problemas operacionais identificados na elicitação de requisitos.

Para formalizar esta validação, realizou-se uma reunião de aceitação com os representantes do Clube BelaVida — Oliver Faísca (Direção), a responsável administrativa (Staff Administrativo) e o treinador principal. Os três cenários de aceitação foram demonstrados ao vivo, tendo os _stakeholders_ confirmado que o sistema desenvolvido cumpre os requisitos acordados na fase de elicitação e resolve os problemas operacionais que motivaram o projeto. A aceitação formal ficou registada na ata seguinte.

#figure(
  include "ataReuniao/reuniaoy.typ",
  caption: [Ata de Reunião: Revisão e Validação da aplicação desenvolvida.]
)


=== Principais Riscos Identificados para Produção

A avaliação final identificou um ponto a mitigar antes de uma eventual transição para produção:

+ *Paginação* nos _endpoints_ de listagem com potencial de crescimento (`/api/quotas/todas`, `/api/atletas`). Atualmente, estes _endpoints_ invocam `repository.findAll()` sem qualquer filtro de quantidade, o que significa que a base de dados devolve todos os registos existentes numa única resposta JSON. Para o volume atual do clube — algumas dezenas de atletas e algumas centenas de quotas — este comportamento é transparente e não representa qualquer impacto perceptível no desempenho. A opção de não implementar paginação foi deliberada: introduzi-la exigiria alterações coordenadas em ambas as camadas (parâmetros `?page=&size=` no _backend_ com `PagingAndSortingRepository`, e componentes de navegação entre páginas no _frontend_), acrescentando complexidade que não se justifica para a dimensão atual do clube. Contudo, ao fim de vários anos de operação, a tabela `quotas` acumula um registo por atleta por mês — com 50 atletas ao fim de 3 anos, são já 1 800 linhas devolvidas a cada pedido — tornando a paginação uma prioridade antes de qualquer crescimento significativo da base de dados.

Os quatro riscos inicialmente identificados foram entretanto resolvidos: a assinatura JWT é verificada criptograficamente via JWKS (ES256); o CORS foi externalizado para variável de ambiente via `@Value`; o `System.out.println` foi substituído por SLF4J/Logback sem exposição de dados pessoais; o _deployment_ reproduzível foi assegurado com Dockerfile multi-stage e `docker-compose.yml`.

#prompt-box[
  Gera os casos de teste de aceitação para os três perfis. Cada caso deve descrever um fluxo de trabalho real do clube, os passos de execução e o critério de aceitação. Foca-te nos cenários mais críticos do ponto de vista operacional.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ foi orientado para "fluxos de trabalho reais" em vez de "testes de funcionalidades". A primeira versão tinha passos demasiado técnicos (ex: "verificar que a base de dados contém o registo"), corrigidos para passos observáveis na interface (ex: "verificar que o atleta aparece na lista com estado Ativo"). Esta distinção é fundamental nos testes de aceitação: o critério é o que o utilizador vê e consegue fazer, não o estado interno do sistema.]
]




= Guia de Instalação e Operação

O enunciado do trabalho prevê, após a conclusão da Etapa 4, a preparação do sistema para instalação operacional e a produção de um guia de operação e manutenção. Esta secção documenta esse processo, descrevendo as decisões tomadas, o papel do LLM na geração dos artefactos de _deployment_, e as instruções necessárias para instalar e operar o sistema BelaVida em qualquer máquina.

== Estratégia de Deployment — Docker

Para garantir que o sistema pode ser instalado de forma reproduzível e independente do sistema operativo da máquina anfitriã, optou-se pela containerização com *Docker* e *Docker Compose*. Esta abordagem resolve um problema clássico de entrega de software: a dependência de versões específicas de runtime (Java 21, Node 20) e a configuração manual de variáveis de ambiente, que tornam a instalação manual frágil e propensa a erros.

O sistema é composto por dois containers:

- *Backend:* Spring Boot compilado e servido por uma JRE Alpine (imagem ~85 MB) na porta 8080.
- *Frontend:* React compilado pelo Vite e servido por Nginx Alpine na porta 3000.

A base de dados (Supabase/PostgreSQL) não é containerizada — permanece na cloud, e os containers ligam-se a ela via variáveis de ambiente. Os segredos (passwords, chaves JWT, service role key) nunca entram nas imagens Docker — são injetados em runtime através de um ficheiro `.env` local, que não é versionado no repositório.

Adicionalmente, cada Dockerfile usa um padrão de *multi-stage build*: uma primeira fase para compilar (com todas as ferramentas de desenvolvimento) e uma segunda fase apenas com o artefacto final. Isto mantém as imagens de produção leves e sem código-fonte exposto.

=== Papel do LLM na Geração dos Artefactos

#prompt-box[
  O projeto tem dois componentes: um backend Spring Boot (Java 21, Gradle) e um frontend React (Vite, TypeScript). A base de dados está no Supabase (cloud). Preciso de containerizar o sistema com Docker para facilitar a instalação. Gera: (1) Dockerfile multi-stage para o backend, com JDK Alpine para build e JRE Alpine para runtime; (2) Dockerfile multi-stage para o frontend, com Node para build e Nginx para servir os estáticos; (3) nginx.conf com suporte a React Router (SPA); (4) docker-compose.yml que orquestra os dois serviços e lê segredos de variáveis de ambiente; (5) .env.example com todas as variáveis necessárias mas sem valores reais. Os segredos do application.properties devem migrar para variáveis de ambiente lidas via \${VARIAVEL} no Spring Boot.

  #v(10pt)
  #text(style: "normal", weight: "bold")[Análise e Evolução do Prompt:]

  #text(style: "normal")[O _prompt_ foi estruturado como uma especificação completa e não como uma sequência de perguntas. Ao listar os cinco artefactos pretendidos com os seus requisitos técnicos (multi-stage, JRE Alpine, Nginx, variáveis de ambiente), o modelo gerou uma solução coerente de uma só vez, sem iterações corretivas. Dois detalhes foram críticos: a instrução explícita de usar `try_files \$uri /index.html` no Nginx (necessário para o React Router funcionar quando o utilizador recarrega uma página interna) e a separação entre `ARG` e `ENV` no Dockerfile do frontend — as variáveis `VITE_*` são incorporadas no _bundle_ em tempo de _build_ e não em _runtime_, pelo que têm de ser passadas como argumentos de _build_ e não como variáveis de ambiente do container.]
]

=== Estrutura dos Ficheiros de Deployment

Os ficheiros criados organizam-se da seguinte forma no repositório:

#raw(lang: "text",
"belavida/
├── docker-compose.yml       # orquestra backend + frontend
├── .env.example             # template de variáveis (sem segredos)
├── .gitignore               # exclui .env do controlo de versão
├── backend/api/
│   ├── Dockerfile           # multi-stage: JDK build → JRE runtime
│   ├── .dockerignore        # exclui build/ e .gradle/
│   └── src/main/resources/
│       └── application.properties  # segredos via \${VARIAVEL}
└── frontend/
    ├── Dockerfile           # multi-stage: Node build → Nginx serve
    ├── nginx.conf           # SPA routing + cache de assets
    └── .dockerignore        # exclui node_modules/ e dist/
")

== Pré-requisitos

Para instalar e correr o sistema é necessário apenas:

- *Docker Desktop* (Windows/Mac) ou *Docker Engine + Docker Compose* (Linux) — versão 24 ou superior
- Acesso à internet (para ligar ao Supabase)
- As credenciais do projeto Supabase (fornecidas pelo administrador do sistema)

Não é necessário instalar Java, Node, Gradle, nem qualquer outra dependência — o Docker trata de tudo dentro dos containers.

== Instalação Passo a Passo

*1. Obter o código-fonte*

#raw(lang: "bash", "git clone <url-do-repositorio>
cd belavida")

*2. Configurar as variáveis de ambiente*

Copiar o ficheiro de template e preencher as credenciais reais:

#raw(lang: "bash", "cp .env.example .env")

Editar o ficheiro `.env` com os valores fornecidos pelo administrador do sistema (URL da base de dados, chave JWT do Supabase, credenciais SMTP, etc.).

*3. Construir as imagens e arrancar o sistema*

#raw(lang: "bash", "docker compose up --build")

Na primeira execução, o Docker descarrega as imagens base e compila os dois projetos — pode demorar 2 a 5 minutos. Nas execuções seguintes (sem alterações ao código), o processo é substancialmente mais rápido graças à cache de layers.

*4. Aceder ao sistema*

Após o arranque completo:

#table(
  columns: (auto, auto, auto),
  fill: (col, row) => if row == 0 { luma(230) } else { white },
  [*Componente*], [*URL*], [*Notas*],
  [Frontend (interface web)], [http://localhost:3000], [Abrir no browser],
  [Backend (API REST)], [http://localhost:8080], [Usado internamente pelo frontend],
)

== Operação e Manutenção

=== Comandos Essenciais

#table(
  columns: (auto, 1fr),
  fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
  [*Comando*], [*Descrição*],
  [`docker compose up -d`], [Arrancar em background (sem bloquear o terminal)],
  [`docker compose down`], [Parar e remover os containers],
  [`docker compose logs -f`], [Ver logs em tempo real (útil para diagnóstico)],
  [`docker compose up --build`], [Reconstruir as imagens após alterações ao código],
  [`docker compose ps`], [Ver estado dos containers (running/stopped)],
)

=== Atualização do Sistema

Para atualizar o sistema após alterações ao código:

#raw(lang: "bash", "git pull
docker compose up --build -d")

O Docker reconstrói apenas as layers afetadas pelas alterações, graças à cache de dependências separada do código-fonte em ambos os Dockerfiles.

=== Variáveis de Ambiente — Referência Completa

#table(
  columns: (auto, auto, 1fr),
  fill: (col, row) => if row == 0 { luma(230) } else if calc.odd(row) { luma(248) } else { white },
  [*Variável*], [*Componente*], [*Descrição*],
  [`SPRING_DATASOURCE_URL`], [Backend], [URL JDBC de ligação ao Supabase (connection pooler)],
  [`SUPABASE_URL`], [Backend], [URL base do projeto Supabase — usado para construir o endpoint JWKS (`/auth/v1/.well-known/jwks.json`) na verificação criptográfica de tokens JWT],
  [`SUPABASE_SERVICE_ROLE_KEY`], [Backend], [Chave de serviço para operações administrativas],
  [`SPRING_MAIL_USERNAME`], [Backend], [Endereço Gmail para envio de notificações],
  [`SPRING_MAIL_PASSWORD`], [Backend], [Password de aplicação do Gmail (não a password da conta)],
  [`CORS_ALLOWED_ORIGIN`], [Backend], [URL do frontend (padrão: `http://localhost:3000`)],
  [`VITE_SUPABASE_URL`], [Frontend], [URL do Supabase para autenticação no browser],
  [`VITE_SUPABASE_ANON_KEY`], [Frontend], [Chave anónima do Supabase (pública)],
  [`VITE_API_URL`], [Frontend], [URL do backend (padrão: `http://localhost:8080`)],
)

= Conclusões e Trabalho Futuro

O presente trabalho concretizou o desenvolvimento de um sistema de informação para gestão de um clube desportivo, cobrindo o ciclo completo de desenvolvimento de software — desde a engenharia de requisitos até à verificação, validação e entrega. O recurso a LLMs em todas as fases do processo constituiu uma componente transversal e determinante para a produtividade e qualidade do produto final.

== Reflexão sobre o Uso de LLMs no Desenvolvimento

A integração de LLMs ao longo de todo o ciclo de vida do projeto foi, sem dúvida, o aspeto mais distintivo — e mais determinante — desta experiência de desenvolvimento. Para uma equipa de estudantes a trabalhar com um conjunto de tecnologias em grande parte desconhecidas — Spring Boot 3.5, JPA, JWT com verificação ECDSA, Testcontainers, Playwright, iTextPDF, Docker multi-stage — o maior ganho foi precisamente a geração de código: a capacidade de obter uma implementação funcional e estruturalmente correta numa tecnologia nova, sem ter de dominar primeiro toda a sua documentação. Sem esse apoio, uma parte significativa do tempo do projeto teria sido consumida em tarefas de _scaffolding_ e depuração de APIs desconhecidas, em detrimento da reflexão sobre requisitos, arquitetura e qualidade.

Esta realidade define uma divisão de responsabilidades clara entre a equipa e o modelo: à equipa coube o raciocínio conceptual — perceber o que o sistema deve fazer, validar se o que foi gerado está correto, identificar os casos em que a solução proposta não respeita as regras de negócio ou a arquitetura definida; ao LLM coube a tradução dessas intenções em código concreto para _frameworks_ específicas. O resultado foi um sistema com uma pilha tecnológica mais ambiciosa do que seria viável de outra forma, mas onde a responsabilidade pela correção funcional permaneceu sempre do lado humano.

Esta forma de trabalhar torna a supervisão crítica mais exigente, não menos. O modelo gerou código que compilava mas violava restrições de negócio (estados por _string_ literal em vez de enumeração, valores monetários _hardcoded_ em vez de constantes, exceções engolidas silenciosamente em vez de tratadas explicitamente), soluções genéricas que ignoravam o contexto do domínio, e contagens erradas que tornavam os totais do relatório incorretos. Identificar e corrigir estas divergências — que não produzem erros de compilação mas produzem comportamento errado em produção — exigiu uma leitura crítica sistemática de todo o código gerado. O LLM não substituiu o julgamento de engenharia; tornou-o mais necessário, porque a velocidade de geração supera a velocidade de verificação.

A principal aprendizagem deste projeto é que a utilidade de um LLM num contexto de desenvolvimento real é inversamente proporcional à experiência do programador nas tecnologias em causa — quanto menos familiar for o território, maior é o valor da assistência. Mas esta relação não é passiva: a qualidade do resultado depende da capacidade de formular _prompts_ precisos, de avaliar criticamente as respostas e de reconhecer quando uma solução aparentemente correta esconde um problema subtil. Estas competências — mais do que qualquer tecnologia específica — são o que o projeto, em retrospetiva, mais treinou.

== Evolução do Ambiente de Trabalho com IA

Um aspeto transversal ao projeto que merece reflexão própria é a evolução das ferramentas utilizadas para interagir com os modelos de linguagem. Esta evolução não foi planeada — resultou de problemas concretos encontrados ao longo do desenvolvimento.

O ponto de partida foi a utilização dos modelos através de interfaces _web_. Esta abordagem é acessível e sem fricção, mas revelou rapidamente os seus limites: cada conversa começa do zero, o modelo não tem acesso ao código real do projeto, e a partilha de contexto exige copiar e colar manualmente os ficheiros relevantes. À medida que o projeto cresceu em complexidade, esta troca de contexto manual tornou-se o principal obstáculo — era frequente o modelo produzir código que conflituava com decisões já tomadas noutros ficheiros, simplesmente porque não tinha acesso aos mesmos.

A transição para *agentes* — tanto em _CLI_ como integrados nas IDEs — resolveu este problema de raiz. Ao ter acesso direto à estrutura de pastas do projeto, o agente consegue navegar autonomamente pelo código, localizar as classes relevantes e produzir sugestões coerentes com o estado real da _codebase_ sem que o programador precise de antecipar e fornecer esse contexto manualmente. O efeito prático é que um único _prompt_ de alto nível ("implementa a funcionalidade X") desencadeia uma cadeia de operações integrada: ler os ficheiros afetados, escrever o código e gerar os testes correspondentes. Na abordagem baseada no _browser_, cada um destes passos seria uma interação separada com contexto reconstruído manualmente.

Esta mudança veio, contudo, acompanhada de um desafio persistente que se manifestou em duas formas distintas. A primeira foi a *gestão da janela de contexto*: conversas longas com muitos ficheiros carregados esgotam rapidamente a capacidade do modelo de manter coerência com o que foi discutido anteriormente. Quando isso acontece, as respostas degradam-se e a sessão tem de ser reiniciada — perdendo o fio condutor das decisões tomadas. Aprender a gerir este limite — saber quando compactar o contexto, quando iniciar uma nova sessão e como preservar as decisões relevantes entre sessões — foi uma competência que a equipa desenvolveu ao longo do projeto por necessidade.

A segunda forma foi ainda mais disruptiva: os *limites de utilização* impostos pelas próprias ferramentas. Cada plataforma define os seus próprios tetos — por hora, por dia ou por semana — e estes limites variam entre ferramentas, entre planos e, o que se revelou particularmente frustrante, ao longo do tempo: regras que funcionavam de uma forma numa semana podiam ser mais restritivas na seguinte, sem aviso prévio. O resultado prático era ficar sem acesso ao modelo a meio de uma sessão de trabalho e ter de aguardar várias horas antes de poder continuar — precisamente quando a janela de contexto acumulada tinha mais valor. Esta imprevisibilidade obrigou a ajustar a forma de trabalhar: planear as sessões de forma a concentrar o trabalho mais exigente no início, antes de os limites serem atingidos, e distribuir as tarefas entre ferramentas com políticas de acesso diferentes.

Outra observação que emergiu da experiência comparativa é que o comportamento de um agente não depende apenas da qualidade do modelo subjacente — depende também da forma como a ferramenta o envolve. O mesmo modelo pode produzir resultados muito diferentes consoante a aplicação: algumas ferramentas navegam o código de forma precisa e mantêm a coerência ao longo de sessões longas; outras, mesmo com modelos competitivos, revelam-se menos eficazes na prática do dia-a-dia de desenvolvimento. Esta foi uma descoberta inesperada — a qualidade da ferramenta e a qualidade do modelo são variáveis independentes, e as melhores experiências de trabalho resultaram da combinação de ambas.

== Apreciação Crítica

Entre os principais pontos fortes do trabalho destaca-se a coerência arquitetural da solução: a separação clara entre _frontend_ (React + TypeScript) e _backend_ (Spring Boot), aliada a uma base de dados relacional gerida pelo Supabase, resultou num sistema modular e de fácil manutenção. A autenticação delegada ao Supabase, com propagação de identidade via JWT, eliminou a necessidade de gerir credenciais localmente, reduzindo a superfície de ataque. A implementação de RBAC com três perfis distintos (Direção, Staff Administrativo e Treinador) refletiu fielmente os requisitos funcionais e garantiu um controlo de acesso granular e adequado ao contexto desportivo.

A cobertura de testes, avaliada com JaCoCo, atingiu 100% de instruções nos serviços centrais do sistema — com `QuotaService` a atingir 99% — e 74% de cobertura de métodos ao nível global. Os testes de integração com base de dados real, em vez de _mocks_, conferem maior fiabilidade à suíte de testes e evitam divergências entre o comportamento testado e o comportamento em produção. Os testes E2E com Playwright validaram os fluxos críticos de interação do utilizador de forma automatizada.

Como limitações, identifica-se a cobertura reduzida dos serviços `EmailService` e `PdfService`, cujos métodos dependem de infraestrutura externa (servidor SMTP, geração de PDF) e cuja cobertura exigiria infraestrutura adicional de teste (e.g., GreenMail) com retorno prático limitado para o contexto académico. A infraestrutura de alojamento assente no plano gratuito do Supabase implica pausas automáticas por inatividade, o que pode degradar a experiência em contexto de demonstração.


== Análise do Cronograma

O cronograma planeado encontra-se detalhado na secção de Engenharia de Requisitos (Figuras 1 e 2). O diagrama seguinte apresenta as datas efetivas de execução de cada fase e sub-tarefa, permitindo identificar os principais desvios face ao plano inicial.

De forma geral, a Fase 1 (Engenharia de Requisitos) decorreu com atrasos residuais de 3 a 4 dias. A Fase 2 (Arquitetura e Design) registou um desvio de aproximadamente uma semana, motivado pela complexidade dos diagramas de sequência e do modelo lógico de dados. A Fase 3 (Implementação) iniciou-se com cerca de uma semana de atraso face ao previsto, tendo a integração _frontend–backend_ e a refatoração do código se prolongado até meados de maio. A Fase 4 (Verificação e Validação) ficou parcialmente sobreposta com a implementação, sendo comprimida para o período final do projeto. Apesar dos desvios intermédios, a entrega foi concluída dentro do prazo estabelecido.

#figure(
  image("images/gantt_real.png", width: 100%),
  caption: [Diagrama de Gantt — Execução real de todas as fases do projeto.]
)

== Trabalho Futuro

Com base nas limitações identificadas e na evolução natural de um sistema desta natureza, enumeram-se as seguintes direções de trabalho futuro:

- *Portal do atleta:* criar uma vista dedicada ao próprio atleta, onde possa consultar as suas presenças, resultados e estado das quotas sem necessitar de mediação por parte do staff. O sistema suporta atualmente três perfis (Direção, Staff Administrativo e Treinador); a adição de um perfil _Atleta_ implicaria estender o modelo de controlo de acesso e criar as vistas correspondentes.
- *Exportação CSV alargada:* a exportação em formato CSV encontra-se já disponível para os relatórios de performance e para as listas de convocados por evento. A extensão desta funcionalidade ao histórico de cobranças e ao registo detalhado de presenças por atleta permitiria integrar o sistema com ferramentas externas de análise (e.g., folhas de cálculo).
- *Aplicação móvel:* desenvolver um cliente móvel (e.g., React Native) para facilitar o registo de presenças em treino diretamente pelo treinador a partir do campo, sem necessidade de aceder à interface _web_.
- *Testes de carga:* avaliar o comportamento do sistema sob carga concorrente, nomeadamente nos endpoints de convocatórias e quotas, e dimensionar a infraestrutura em conformidade.


#heading(numbering: none)[Referências]

#set par(hanging-indent: 1.5em)

Anthropic (2024) _Claude — AI assistant_. Disponível em: https://www.anthropic.com/claude [Acedido em maio de 2026].

Bass, L., Weber, I. e Zhu, L. (2015) _DevOps: a software architect's perspective_. Boston: Addison-Wesley.

Chen, J., Wang, S., Chen, X. et al. (2021) 'Software engineering for AI-based systems: a survey', _ACM Transactions on Software Engineering and Methodology_, 31(2), Artigo 26. https://doi.org/10.1145/3472810

Connolly, T. e Begg, C. (2015) _Database systems: a practical approach to design, implementation, and management_ (6.ª ed.). Harlow: Pearson Education.

Feldt, R., Torkar, R., Afzal, W. et al. (2018) 'Artificial intelligence in software engineering: a systematic mapping study', _IEEE Transactions on Software Engineering_, 44(6), pp. 1–31. https://doi.org/10.1109/TSE.2018.2793609

Forsberg, K., Mooz, H. e Cotterman, H. (2005) _Visualizing project management_ (3.ª ed.). Hoboken: John Wiley & Sons.

Google DeepMind (2024) _Gemini — a family of multimodal large language models_. Google LLC. Disponível em: https://deepmind.google/technologies/gemini/ [Acedido em maio de 2026].

IEEE/ISO/IEC (2017) _ISO/IEC/IEEE 12207:2017 — Systems and software engineering: software life cycle processes_. Nova Iorque: IEEE. https://www.iso.org/obp/ui/en/#iso:std:iso-iec-ieee:12207:ed-1:v1:en

International Organization for Standardization (2023) _ISO/IEC 25010:2023 — Systems and software engineering: Systems and software Quality Requirements and Evaluation (SQuaRE) — Product quality model_. Genebra: ISO.

Jones, C. e Bonsignour, O. (2011) _The economics of software quality_. Boston: Addison-Wesley.

Kim, G., Debois, P., Willis, J. e Humble, J. (2016) _The DevOps handbook: how to create world-class agility, reliability, and security in technology organizations_. Portland: IT Revolution Press.

Leite, L., Rocha, C., Kon, F., Milojicic, D. e Meirelles, P. (2019) 'A survey of DevOps concepts and challenges', _ACM Computing Surveys_, 52(6), Artigo 127. https://doi.org/10.1145/3359981

OpenAI (2023) _OpenAI Codex — an AI system that translates natural language to code_. Disponível em: https://openai.com/index/openai-codex/ [Acedido em maio de 2026].

Pressman, R. S. e Maxim, B. R. (2020) _Software engineering: a practitioner's approach_ (9.ª ed.). Nova Iorque: McGraw-Hill Education.

Royce, W. W. (1970) 'Managing the development of large software systems', _Proceedings of IEEE WESCON_, 26(8), pp. 1–9. https://doi.org/10.1109/WESCON.1970.4954670

Sculley, D., Holt, G., Golovin, D. et al. (2015) 'Hidden technical debt in machine learning systems', _Advances in Neural Information Processing Systems (NeurIPS)_, 28, pp. 2503–2511.

Sommerville, I. (2016) _Software engineering_ (10.ª ed.). Harlow: Pearson Education.

Hoffmann, M. e Mandrikov, E. (2025) _JaCoCo — Java Code Coverage Library_, versão 0.8. EclEmma Project. Disponível em: https://www.jacoco.org/jacoco/trunk/doc/ [Acedido em maio de 2026].

Microsoft Corporation (2024) _Playwright — fast and reliable end-to-end testing for modern web apps_, versão 1.x. Disponível em: https://playwright.dev/docs/intro [Acedido em maio de 2026].

Tailwind Labs (2024) _Tailwind CSS — a utility-first CSS framework_, versão 3.x. Disponível em: https://tailwindcss.com/docs [Acedido em maio de 2026].

Microsoft Corporation (2025) _TypeScript — JavaScript with syntax for types_, versão 5.x. Disponível em: https://www.typescriptlang.org/docs/ [Acedido em maio de 2026].

You, E. e contribuidores (2025) _Vite — next generation frontend tooling_, versão 5.x. Disponível em: https://vitejs.dev/guide/ [Acedido em maio de 2026].

Oracle Corporation (2023) _Java SE 21 documentation_. Disponível em: https://docs.oracle.com/en/java/javase/21/ [Acedido em maio de 2026].

Oracle Corporation (2024) _Java Persistence API (JPA) specification_. Disponível em: https://jakarta.ee/specifications/persistence/ [Acedido em maio de 2026].

Pivotal Software (2024) _Spring Boot reference documentation_, versão 3.x. Disponível em: https://docs.spring.io/spring-boot/docs/current/reference/html/ [Acedido em maio de 2026].

Pivotal Software (2024) _Spring Data JPA reference documentation_. Disponível em: https://docs.spring.io/spring-data/jpa/docs/current/reference/html/ [Acedido em maio de 2026].

Pivotal Software (2024) _Spring Security reference documentation_. Disponível em: https://docs.spring.io/spring-security/reference/ [Acedido em maio de 2026].

PostgreSQL Global Development Group (2024) _PostgreSQL 16 documentation_. Disponível em: https://www.postgresql.org/docs/16/ [Acedido em maio de 2026].

React Team (2024) _React — the library for web and native user interfaces_, versão 18. Meta Platforms. Disponível em: https://react.dev/ [Acedido em maio de 2026].

RFC 7519 (2015) _JSON Web Token (JWT)_. Internet Engineering Task Force. Disponível em: https://datatracker.ietf.org/doc/html/rfc7519 [Acedido em maio de 2026].

Supabase, Inc. (2024) _Supabase documentation — open source Firebase alternative_. Disponível em: https://supabase.com/docs [Acedido em maio de 2026].

Supabase, Inc. (2024) _Supabase Auth — user management out of the box_. Disponível em: https://supabase.com/docs/guides/auth [Acedido em maio de 2026].

Visser, J. et al. (2016) _Building maintainable software, Java edition_. Sebastopol: O'Reilly Media.

#set par(hanging-indent: 0em)

#heading(numbering: none)[Lista de Siglas e Acrónimos]

/ ADR: Architecture Decision Record (Registo de Decisão Arquitetural)
/ API: Application Programming Interface (Interface de Programação de Aplicações)
/ AWS: Amazon Web Services
/ BCNF: Boyce-Codd Normal Form (Forma Normal de Boyce-Codd)
/ BD: Base de Dados
/ CC: Cartão de Cidadão
/ CORS: Cross-Origin Resource Sharing (Partilha de Recursos entre Origens)
/ CRUD: Create, Read, Update, Delete
/ CSS: Cascading Style Sheets (Folhas de Estilo em Cascata)
/ CSV: Comma-Separated Values (Valores Separados por Vírgulas)
/ ECDSA: Elliptic Curve Digital Signature Algorithm (Algoritmo de Assinatura Digital de Curva Elítica)
/ ES256: ECDSA com P-256 e SHA-256 (identificador de algoritmo JWT)
/ FK: Foreign Key (Chave Estrangeira)
/ HTML: HyperText Markup Language (Linguagem de Marcação de Hipertexto)
/ HTTP: HyperText Transfer Protocol (Protocolo de Transferência de Hipertexto)
/ IA: Inteligência Artificial
/ IEC: International Electrotechnical Commission (Comissão Eletrotécnica Internacional)
/ IEEE: Institute of Electrical and Electronics Engineers (Instituto de Engenheiros Elétricos e Eletrónicos)
/ ISO: International Organization for Standardization (Organização Internacional de Normalização)
/ JJWT: Java JSON Web Token (biblioteca Java para manipulação de JWT)
/ JPA: Java Persistence API (Interface de Programação de Persistência Java)
/ JSON: JavaScript Object Notation (Notação de Objetos JavaScript)
/ JVM: Java Virtual Machine (Máquina Virtual Java)
/ JWKS: JSON Web Key Set (Conjunto de Chaves Web JSON)
/ JWT: JSON Web Token (Token Web JSON)
/ KPI: Key Performance Indicator (Indicador-chave de Desempenho)
/ LLM: Large Language Model (Modelo de Linguagem de Grande Dimensão)
/ LTS: Long-Term Support (Suporte a Longo Prazo)
/ MIME: Multipurpose Internet Mail Extensions
/ MVC: Model-View-Controller (Modelo-Vista-Controlador)
/ NIF: Número de Identificação Fiscal
/ PDF: Portable Document Format (Formato de Documento Portátil)
/ PK: Primary Key (Chave Primária)
/ RBAC: Role-Based Access Control (Controlo de Acesso Baseado em Funções)
/ REST: Representational State Transfer (Transferência de Estado Representacional)
/ RF: Requisito Funcional
/ RGPD: Regulamento Geral sobre a Proteção de Dados
/ RNF: Requisito Não Funcional
/ ROI: Return on Investment (Retorno sobre o Investimento)
/ SLA: Service Level Agreement (Acordo de Nível de Serviço)
/ SLF4J: Simple Logging Facade for Java
/ SMS: Short Message Service (Serviço de Mensagens Curtas)
/ SMTP: Simple Mail Transfer Protocol (Protocolo Simples de Transferência de Correio)
/ SNS: Simple Notification Service (serviço de notificações da Amazon Web Services)
/ SPA: Single Page Application (Aplicação de Página Única)
/ SQL: Structured Query Language (Linguagem de Consulta Estruturada)
/ SRS: Software Requirements Specification (Especificação de Requisitos de Software)
/ UC: Use Case (Caso de Uso)
/ UI: User Interface (Interface de Utilizador)
/ UML: Unified Modeling Language (Linguagem de Modelação Unificada)
/ URL: Uniform Resource Locator (Localizador Uniforme de Recursos)
/ US: User Story (História de Utilizador)
/ UUID: Universally Unique Identifier (Identificador Único Universal)
/ UX: User Experience (Experiência de Utilizador)

#heading(numbering: none)[Anexos]
<\<Os anexos deverão ser utilizados para a inclusão de informação adicional necessária para uma melhor compreensão do relatório o para complementar tópicos, secções ou assuntos abordados. Os anexos criados deverão ser numerados e possuir uma designação. Estes dados permitirão complementar o Índice geral do relatório relativamente à enumeração e apresentação dos diversos anexos.>>


#attachment(caption: "Logo da Universidade do Minho", image("images/uminho.png"))

