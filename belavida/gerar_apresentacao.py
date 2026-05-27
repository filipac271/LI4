from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
from pptx.util import Cm
import copy

# ─── Paleta de cores ────────────────────────────────────────────────
VERDE_ESCURO  = RGBColor(0x1A, 0x6B, 0x45)   # cor primária BelaVida
VERDE_CLARO   = RGBColor(0xD1, 0xFA, 0xE5)   # fundo suave
CINZA_ESCURO  = RGBColor(0x1E, 0x29, 0x3B)   # títulos
CINZA_MED     = RGBColor(0x47, 0x55, 0x69)   # corpo texto
BRANCO        = RGBColor(0xFF, 0xFF, 0xFF)
AMARELO       = RGBColor(0xF5, 0x9E, 0x0B)   # destaques
AZUL_CLARO    = RGBColor(0xDB, 0xEA, 0xFE)   # caixas de código

prs = Presentation()
prs.slide_width  = Inches(13.33)
prs.slide_height = Inches(7.5)

BLANK = prs.slide_layouts[6]   # layout em branco

# ─── Helpers ────────────────────────────────────────────────────────
def add_rect(slide, l, t, w, h, fill=None, line=None, line_w=Pt(0)):
    shape = slide.shapes.add_shape(1, Inches(l), Inches(t), Inches(w), Inches(h))
    shape.line.width = line_w
    if fill:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill
    else:
        shape.fill.background()
    if line:
        shape.line.color.rgb = line
        shape.line.width = line_w if line_w else Pt(1)
    else:
        shape.line.fill.background()
    return shape

def add_text_box(slide, text, l, t, w, h, size=18, bold=False,
                 color=CINZA_ESCURO, align=PP_ALIGN.LEFT,
                 wrap=True, italic=False):
    txb = slide.shapes.add_textbox(Inches(l), Inches(t), Inches(w), Inches(h))
    txb.word_wrap = wrap
    tf = txb.text_frame
    tf.word_wrap = wrap
    p = tf.paragraphs[0]
    p.alignment = align
    run = p.add_run()
    run.text = text
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    run.font.color.rgb = color
    return txb

def add_para(tf, text, size=16, bold=False, color=CINZA_MED,
             align=PP_ALIGN.LEFT, space_before=Pt(4), italic=False):
    p = tf.add_paragraph()
    p.alignment = align
    p.space_before = space_before
    run = p.add_run()
    run.text = text
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    run.font.color.rgb = color
    return p

def header_bar(slide, title, subtitle=None):
    """Barra verde no topo com título."""
    add_rect(slide, 0, 0, 13.33, 1.25, fill=VERDE_ESCURO)
    add_text_box(slide, title, 0.4, 0.12, 10, 0.65,
                 size=28, bold=True, color=BRANCO, align=PP_ALIGN.LEFT)
    if subtitle:
        add_text_box(slide, subtitle, 0.4, 0.72, 10, 0.42,
                     size=15, color=RGBColor(0xA7, 0xF3, 0xD0), align=PP_ALIGN.LEFT)

def badge(slide, text, l, t, w=1.6, h=0.35,
          bg=VERDE_CLARO, fg=VERDE_ESCURO):
    r = add_rect(slide, l, t, w, h, fill=bg, line=VERDE_ESCURO, line_w=Pt(1))
    add_text_box(slide, text, l+0.05, t+0.02, w-0.1, h-0.04,
                 size=11, bold=True, color=fg, align=PP_ALIGN.CENTER)

def fase_tag(slide, label, l, t):
    badge(slide, label, l, t, w=2.0, h=0.38,
          bg=VERDE_ESCURO, fg=BRANCO)

def code_box(slide, lines, l, t, w, h):
    add_rect(slide, l, t, w, h, fill=AZUL_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
    txb = slide.shapes.add_textbox(Inches(l+0.15), Inches(t+0.1),
                                   Inches(w-0.3), Inches(h-0.2))
    txb.word_wrap = False
    tf = txb.text_frame
    tf.word_wrap = False
    for i, line in enumerate(lines):
        if i == 0:
            p = tf.paragraphs[0]
        else:
            p = tf.add_paragraph()
        run = p.add_run()
        run.text = line
        run.font.size = Pt(10.5)
        run.font.color.rgb = CINZA_ESCURO
        run.font.name = "Courier New"

def bullet_box(slide, items, l, t, w, h, size=15, icon="▸"):
    txb = slide.shapes.add_textbox(Inches(l), Inches(t), Inches(w), Inches(h))
    txb.word_wrap = True
    tf = txb.text_frame
    tf.word_wrap = True
    for i, item in enumerate(items):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.space_before = Pt(6)
        run = p.add_run()
        run.text = f"{icon}  {item}"
        run.font.size = Pt(size)
        run.font.color.rgb = CINZA_MED

# ════════════════════════════════════════════════════════════════════
# SLIDE 1 — Título
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
# fundo verde suave
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF0, 0xFD, 0xF4))

# bloco central
add_rect(s, 1.5, 1.6, 10.33, 4.0, fill=VERDE_ESCURO)

add_text_box(s, "Clube BelaVida", 2, 2.0, 9.33, 1.0,
             size=42, bold=True, color=BRANCO, align=PP_ALIGN.CENTER)
add_text_box(s, "Sistema de Gestão Desportiva", 2, 3.0, 9.33, 0.6,
             size=22, color=RGBColor(0xA7, 0xF3, 0xD0), align=PP_ALIGN.CENTER)
add_text_box(s, "LI4 — Engenharia de Software Assistida por LLM", 2, 3.65, 9.33, 0.5,
             size=15, italic=True, color=RGBColor(0xD1, 0xFA, 0xE5), align=PP_ALIGN.CENTER)
add_text_box(s,
    "Carolina Martins · Cátia Eira · Diogo Ribeiro · Filipa Gonçalves · Filipa Santos",
    2, 4.3, 9.33, 0.45, size=13, color=RGBColor(0xBB, 0xF7, 0xD0), align=PP_ALIGN.CENTER)
add_text_box(s, "Junho 2026", 2, 4.85, 9.33, 0.35,
             size=12, color=RGBColor(0x99, 0xF6, 0xE4), align=PP_ALIGN.CENTER)

# ════════════════════════════════════════════════════════════════════
# SLIDE 2 — O Problema e a Solução
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "O Clube BelaVida e o seu problema",
           "Gestão manual → caos operacional")

# coluna esquerda — problema
add_rect(s, 0.35, 1.45, 5.9, 5.6, fill=RGBColor(0xFF, 0xF1, 0xF1),
         line=RGBColor(0xFC, 0xA5, 0xA5), line_w=Pt(1))
add_text_box(s, "❌  Antes do sistema", 0.55, 1.55, 5.5, 0.45,
             size=14, bold=True, color=RGBColor(0xB9, 0x1C, 0x1C))
items_prob = [
    "Fichas de inscrição em papel — perdidas",
    "Quotas em folhas de Excel dispersas",
    "WhatsApp para convocar — caótico",
    "Treinador sem histórico de presenças",
    "Sem distinção por escalão",
]
bullet_box(s, items_prob, 0.55, 2.1, 5.5, 4.8, size=14, icon="✗")

# coluna direita — solução
add_rect(s, 6.85, 1.45, 6.1, 5.6, fill=VERDE_CLARO,
         line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "✓  Solução implementada", 7.05, 1.55, 5.7, 0.45,
             size=14, bold=True, color=VERDE_ESCURO)
items_sol = [
    "React + Spring Boot + PostgreSQL",
    "Autenticação JWT via Supabase",
    "RBAC: Direção / Staff / Treinador",
    "Módulos: Atletas · Quotas · Agenda",
    "185 testes — 185/185 PASSED",
]
bullet_box(s, items_sol, 7.05, 2.1, 5.7, 4.8, size=14, icon="✓")

# ════════════════════════════════════════════════════════════════════
# SLIDE 3 — O Fio Condutor: RF03
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "O fio condutor: RF03 — Registo de Atletas",
           "Vamos seguir este requisito por todas as 4 fases")

# RF03 destacado
add_rect(s, 0.35, 1.45, 12.63, 1.6, fill=VERDE_CLARO,
         line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "RF03 — Registo de Atleta", 0.55, 1.52, 12.0, 0.38,
             size=14, bold=True, color=VERDE_ESCURO)

# campos do requisito em linha
campos = [
    ("Ator", "Staff Administrativo"),
    ("Campos obrigatórios", "Nome · CC · NIF · Email · Escalão · Contacto Emergência"),
    ("Regras de negócio", "NIF único · CC único · Estado Ativo automático · Quota do mês criada"),
]
y = 1.98
for lbl, val in campos:
    add_text_box(s, lbl.upper(), 0.55, y, 12.0, 0.2, size=9, bold=True, color=CINZA_MED)
    add_text_box(s, val, 0.55, y+0.2, 12.0, 0.3, size=12, color=CINZA_ESCURO)
    y += 0.5

# timeline horizontal
add_rect(s, 0.5, 4.5, 12.33, 0.08, fill=VERDE_ESCURO)

fases = [
    ("1. Requisitos", 0.5,  "Elicitação LLM\nUS01 → RF03"),
    ("2. Arquitetura", 3.5, "Entidade Atleta\nBD Supabase · API"),
    ("3. Implementação", 6.5, "AtletaService\n@Transactional"),
    ("4. Verificação", 9.5,  "5 testes unit.\n+ integração + E2E"),
]
for label, lx, desc in fases:
    # ponto
    add_rect(s, lx+1.15, 4.3, 0.4, 0.4,
             fill=VERDE_ESCURO, line=BRANCO, line_w=Pt(2))
    add_text_box(s, label, lx, 3.45, 2.5, 0.7,
                 size=13, bold=True, color=CINZA_ESCURO, align=PP_ALIGN.CENTER)
    add_text_box(s, desc, lx, 4.75, 2.5, 0.9,
                 size=11, color=CINZA_MED, align=PP_ALIGN.CENTER)

add_text_box(s,
    "Este requisito nasceu numa entrevista simulada com LLM, tornou-se uma User Story,\n"
    "foi modelado na BD, implementado com @Transactional e validado por testes em 3 camadas.",
    1.0, 6.0, 11.33, 0.9, size=13, italic=True,
    color=CINZA_MED, align=PP_ALIGN.CENTER)

# ════════════════════════════════════════════════════════════════════
# SLIDE 4 — Fase 1: Requisitos
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "Fase 1 — Requisitos", "Simulação com LLM → US01 → RF03")
fase_tag(s, "📋 Fase 1: Requisitos", 10.8, 1.35)

# coluna esq — simulação LLM
add_rect(s, 0.35, 1.45, 5.8, 5.55, fill=AZUL_CLARO,
         line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "💬  Simulação com LLM — Staff (irmã)", 0.55, 1.55, 5.4, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
add_text_box(s,
    '"Quando um atleta novo chega, preenche\n'
    'uma ficha de papel. As fichas perdem-se,\n'
    'a letra é ilegível...\n\n'
    'Precisava de inserir os dados no sistema\n'
    'e acabar com o papel."',
    0.55, 2.1, 5.4, 2.5, size=12, italic=True, color=CINZA_MED)

add_text_box(s, "→ Gerou a User Story US01:", 0.55, 4.7, 5.4, 0.4,
             size=12, bold=True, color=CINZA_ESCURO)
add_text_box(s,
    '"Como Staff, quero registar os dados\n'
    'de um novo atleta para abandonar o papel."',
    0.55, 5.15, 5.4, 0.9, size=12, italic=True, color=CINZA_MED)

# coluna dir — RF03 tabela
add_rect(s, 6.6, 1.45, 6.35, 5.55, fill=VERDE_CLARO,
         line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "📋  RF03 — Requisito Funcional", 6.8, 1.55, 6.0, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
rf03_items = [
    "Ator: Staff Administrativo",
    "Formulário: Nome · CC · NIF · Email",
    "            Contacto Emerg. · Dados Médicos",
    "Validação: NIF único, CC único",
    "Validação: Escalão obrigatório",
    "Estado automático: 'Ativo'",
    "Fonte: Simulação 1 (LLM)",
]
bullet_box(s, rf03_items, 6.8, 2.1, 5.9, 4.5, size=12.5, icon="•")

# ════════════════════════════════════════════════════════════════════
# SLIDE 5 — Fase 2: Arquitetura + Modelo de Dados
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "Fase 2 — Arquitetura", "Decisões arquiteturais + entidade Atleta no Supabase")
fase_tag(s, "🏗 Fase 2: Arquitetura", 10.5, 1.35)

# ADRs
add_rect(s, 0.35, 1.45, 4.0, 5.55, fill=VERDE_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "4 ADRs tomados", 0.55, 1.55, 3.6, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
adrs = [
    "ADR01: SPA + REST API",
    "  (React + Spring Boot)",
    "ADR02: Supabase Auth (JWT)",
    "ADR03: Single Table",
    "  Inheritance para Evento",
    "ADR04: E-mail via SMTP",
]
bullet_box(s, adrs, 0.55, 2.1, 3.6, 4.0, size=12.5, icon="•")

# entidade Atleta na BD
add_rect(s, 4.65, 1.45, 8.3, 5.55, fill=AZUL_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "🗄  Entidade atletas (Supabase / PostgreSQL)", 4.85, 1.55, 7.9, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
code_box(s, [
    "-- migração aplicada directamente no Supabase",
    "create table public.atletas (",
    "  id          uuid primary key default gen_random_uuid(),",
    "  escalao_id  uuid references escaloes(id)  NOT NULL,",
    "  nome        text                           NOT NULL,",
    "  cc          text                 UNIQUE    NOT NULL,",
    "  nif         text                 UNIQUE    NOT NULL,",
    "  email       text                           NOT NULL,",
    "  contacto_emergencia text                   NOT NULL,",
    "  dados_medicos       text,              -- opcional",
    "  ativo       boolean DEFAULT true           NOT NULL,",
    "  criado_em   timestamptz DEFAULT now()",
    ");",
], 4.85, 2.1, 7.9, 4.65)

# ════════════════════════════════════════════════════════════════════
# SLIDE 6 — Fase 3: Implementação
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "Fase 3 — Implementação", "AtletaService.registar() — 3 iterações com LLM")
fase_tag(s, "⚙️  Fase 3: Implementação", 10.2, 1.35)

# iterações
add_rect(s, 0.35, 1.45, 4.2, 5.55, fill=VERDE_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "3 iterações com LLM", 0.55, 1.55, 3.8, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
iters = [
    "1ª — Validar NIF + CC únicos,",
    "      criar atleta com estado Ativo",
    "2ª — Criar quota do mês atual",
    "      automaticamente",
    "      + @Transactional (rollback",
    "      se quota falhar)",
    "3ª — Enviar e-mail de boas-vindas",
    "      após persistência",
]
bullet_box(s, iters, 0.55, 2.1, 3.8, 4.5, size=12, icon="→")

# código final
add_rect(s, 4.75, 1.45, 8.2, 5.55, fill=AZUL_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "💻  AtletaService.registar()", 4.95, 1.55, 7.8, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
code_box(s, [
    "@Transactional",
    "public Atleta registar(Atleta atleta) {",
    "  // 1.ª iteração — validações",
    "  if (atletaRepo.existsByNif(atleta.getNif()))",
    "    throw new IllegalArgumentException(",
    '        "Já existe um atleta com este NIF.");',
    "  if (atleta.getEscalao() == null)",
    '    throw new IllegalArgumentException("Escalão obrigatório.");',
    "",
    "  atleta.setAtivo(true);",
    "  Atleta novo = atletaRepo.save(atleta);",
    "",
    "  // 2.ª iteração — quota automática",
    "  quotaRepo.save(novaQuotaPendente(novo)); // rollback se falhar",
    "",
    "  // 3.ª iteração — boas-vindas",
    "  emailService.enviarBoasVindas(novo.getEmail(), novo.getNome());",
    "  return novo;",
    "}",
], 4.95, 2.1, 7.8, 4.65)

# ════════════════════════════════════════════════════════════════════
# SLIDE 7 — Fase 4: Verificação
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "Fase 4 — Verificação", "RF03 coberto em 3 camadas de teste")
fase_tag(s, "🧪  Fase 4: Verificação", 10.3, 1.35)

# unitários
add_rect(s, 0.35, 1.45, 3.85, 5.55, fill=VERDE_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "🔬  Testes Unitários", 0.55, 1.55, 3.5, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
code_box(s, [
    "// NIF duplicado → exceção",
    "registar_nifDuplicado_lancaExcecao()",
    "",
    "// Quota criada automaticamente",
    "// (ArgumentCaptor verifica)",
    "registar_dadosValidos_criaAtleta",
    "  EQuota()",
    "",
    "// Email enviado após persistência",
    "// verify(emailService)",
    "  .enviarBoasVindas(...)",
], 0.55, 2.1, 3.6, 4.65)

# integração
add_rect(s, 4.45, 1.45, 4.15, 5.55, fill=AZUL_CLARO, line=VERDE_ESCURO, line_w=Pt(1))
add_text_box(s, "🔗  Integração (MockMvc)", 4.65, 1.55, 3.8, 0.45,
             size=13, bold=True, color=VERDE_ESCURO)
code_box(s, [
    "// POST com STAFF → 201",
    "registar_comStaff_201()",
    "",
    "// POST com TREINADOR → 403",
    "registar_comTreinador_403()",
    "",
    "// POST sem auth → 401",
    "registar_semAuth_401()",
    "",
    "// NIF duplicado → 400",
    "registar_nifDuplicado_400()",
], 4.65, 2.1, 3.8, 4.65)

# E2E + JaCoCo
add_rect(s, 8.85, 1.45, 4.1, 5.55, fill=RGBColor(0xFF, 0xF7, 0xE0),
         line=AMARELO, line_w=Pt(1))
add_text_box(s, "🎭  E2E + JaCoCo", 9.05, 1.55, 3.7, 0.45,
             size=13, bold=True, color=RGBColor(0x92, 0x40, 0x00))

e2e_items = [
    "Playwright valida form",
    "de registo no browser",
    "real com conta de teste",
    "",
    "JaCoCo:",
    "AtletaService → 100%",
    "instruções cobertas",
    "",
    "Total: 185 / 185",
    "testes PASSED ✅",
]
bullet_box(s, e2e_items, 9.05, 2.1, 3.7, 4.65, size=12.5, icon="•")

# ════════════════════════════════════════════════════════════════════
# SLIDE 8 — Sistema Final (screenshots)
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF8, 0xFA, 0xFC))
header_bar(s, "O Sistema Final", "Interface real — RF03 visível em produção")

# 3 caixas com descrição dos ecrãs (sem images para não depender de paths)
screens = [
    ("📝 Registo de Atleta",
     "Formulário com todos os campos do RF03.\nEscalão obrigatório. Validação NIF/CC.\nEstado Ativo criado automaticamente.",
     0.35),
    ("📋 Lista de Atletas",
     "Separação Ativos / Histórico (soft delete).\nBadge de escalão visível.\nPesquisa por nome.",
     4.6),
    ("📊 Dashboard Diretor",
     "KPIs em tempo real.\nAtletas · Quotas · Eventos.\nRelatório financeiro e assiduidade.",
     8.85),
]
for title, desc, lx in screens:
    add_rect(s, lx, 1.45, 4.0, 5.55, fill=VERDE_CLARO,
             line=VERDE_ESCURO, line_w=Pt(1))
    add_text_box(s, title, lx+0.15, 1.58, 3.7, 0.5,
                 size=14, bold=True, color=VERDE_ESCURO)
    # placeholder para screenshot
    add_rect(s, lx+0.15, 2.15, 3.7, 3.2, fill=RGBColor(0xD1, 0xFA, 0xE5),
             line=VERDE_ESCURO, line_w=Pt(1))
    add_text_box(s, "[screenshot]", lx+0.15, 3.4, 3.7, 0.7,
                 size=18, color=VERDE_ESCURO, align=PP_ALIGN.CENTER, italic=True)
    add_text_box(s, desc, lx+0.15, 5.45, 3.7, 1.45,
                 size=11, color=CINZA_MED)

# ════════════════════════════════════════════════════════════════════
# SLIDE 9 — Conclusão
# ════════════════════════════════════════════════════════════════════
s = prs.slides.add_slide(BLANK)
add_rect(s, 0, 0, 13.33, 7.5, fill=RGBColor(0xF0, 0xFD, 0xF4))
add_rect(s, 0, 0, 13.33, 1.25, fill=VERDE_ESCURO)
add_text_box(s, "Conclusões", 0.4, 0.12, 12, 0.65,
             size=30, bold=True, color=BRANCO)
add_text_box(s, "O que aprendemos a usar LLMs no desenvolvimento de software",
             0.4, 0.72, 12, 0.42, size=15,
             color=RGBColor(0xA7, 0xF3, 0xD0))

# 3 colunas de conclusão
cols = [
    ("🚀  O que funcionou bem",
     VERDE_CLARO, VERDE_ESCURO,
     [
         "LLM acelerou scaffolding",
         "em tecnologias novas",
         "Prompts precisos →",
         "código mais correto",
         "Testes revelaram bugs",
         "reais no código gerado",
     ]),
    ("⚠️  O que exigiu supervisão",
     RGBColor(0xFF, 0xF7, 0xE0), RGBColor(0x92, 0x40, 0x00),
     [
         "Código que compilava",
         "mas violava negócio",
         "Gestão da janela",
         "de contexto longa",
         "Limites de utilização",
         "imprevisíveis",
     ]),
    ("💡  A grande lição",
     AZUL_CLARO, VERDE_ESCURO,
     [
         "LLM não substitui",
         "julgamento de engenharia",
         "Velocidade de geração",
         "> velocidade de verificação",
         "Supervisão crítica é",
         "mais necessária, não menos",
     ]),
]
for i, (title, bg, fg, items) in enumerate(cols):
    lx = 0.35 + i * 4.3
    add_rect(s, lx, 1.45, 4.0, 5.55, fill=bg,
             line=VERDE_ESCURO, line_w=Pt(1))
    add_text_box(s, title, lx+0.15, 1.58, 3.7, 0.5,
                 size=13, bold=True, color=fg)
    bullet_box(s, items, lx+0.15, 2.2, 3.7, 4.5, size=13, icon="→")

out = "/home/filipa/LI4/belavida/apresentacao_belavida.pptx"
prs.save(out)
print(f"Ficheiro gerado: {out}")
