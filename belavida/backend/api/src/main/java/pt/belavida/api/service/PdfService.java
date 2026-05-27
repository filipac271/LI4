package pt.belavida.api.service;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import com.itextpdf.text.pdf.draw.LineSeparator;
import org.springframework.stereotype.Service;
import pt.belavida.api.BusinessConstants;
import java.io.ByteArrayOutputStream;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public class PdfService {

    private static final BaseColor COR_VERDE  = new BaseColor(0, 100, 60);
    private static final BaseColor COR_AVISO  = new BaseColor(180, 80, 0);

    private static final Font FONTE_TITULO         = new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD,   COR_VERDE);
    private static final Font FONTE_SUBTITULO      = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD,   BaseColor.DARK_GRAY);
    private static final Font FONTE_CABECALHO_TAB  = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD,   BaseColor.WHITE);
    private static final Font FONTE_TEXTO          = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, BaseColor.BLACK);
    private static final Font FONTE_RODAPE         = new Font(Font.FontFamily.HELVETICA,  9, Font.ITALIC, BaseColor.GRAY);
    private static final Font FONTE_SUMARIO_TEXTO  = new Font(Font.FontFamily.HELVETICA, 11, Font.NORMAL, BaseColor.BLACK);
    private static final Font FONTE_SUMARIO_VALOR  = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD,   COR_VERDE);
    private static final Font FONTE_SUMARIO_ALERTA = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD,   new BaseColor(200, 100, 0));

    // ------------------------------------------------------------------ public API

    public byte[] gerarReciboPagamento(String nomeAtleta, String nifAtleta,
                                        String periodo, Double valor, String dataPagamento) {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document document = abrirDocumento(out);

            Font fonteCampo = new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD,   BaseColor.BLACK);
            Font fonteValor = new Font(Font.FontFamily.HELVETICA, 11, Font.NORMAL, BaseColor.BLACK);
            Font fonteSubRec = new Font(Font.FontFamily.HELVETICA, 12, Font.NORMAL, BaseColor.DARK_GRAY);

            Paragraph titulo = centrado(new Paragraph("Clube BelaVida", FONTE_TITULO));
            document.add(titulo);

            Paragraph subtitulo = centrado(new Paragraph("Recibo de Pagamento de Mensalidade", fonteSubRec));
            subtitulo.setSpacingAfter(20);
            document.add(subtitulo);

            LineSeparator sep = criarSeparador();
            document.add(new Chunk(sep));
            document.add(Chunk.NEWLINE);
            document.add(Chunk.NEWLINE);

            PdfPTable table = new PdfPTable(2);
            table.setWidthPercentage(100);
            table.setSpacingBefore(10);
            table.setSpacingAfter(20);

            adicionarLinhaTabela(table, "Atleta:", nomeAtleta, fonteCampo, fonteValor);
            adicionarLinhaTabela(table, "NIF:", nifAtleta, fonteCampo, fonteValor);
            adicionarLinhaTabela(table, "Período:", periodo, fonteCampo, fonteValor);
            adicionarLinhaTabela(table, "Valor Pago:", String.format("%.2f €", valor), fonteCampo, fonteValor);
            adicionarLinhaTabela(table, "Data de Pagamento:", dataPagamento, fonteCampo, fonteValor);
            document.add(table);

            document.add(new Chunk(sep));
            document.add(Chunk.NEWLINE);
            document.add(centrado(new Paragraph(
                "Este recibo foi gerado automaticamente pelo sistema de gestão do Clube BelaVida.",
                FONTE_RODAPE)));

            document.close();
            return out.toByteArray();
        } catch (Exception e) {
            throw new RuntimeException("Erro ao gerar PDF: " + e.getMessage());
        }
    }

    public byte[] gerarRelatorioMensal(String periodo,
                                        List<Map<String, Object>> atletasFinanceiro,
                                        List<Map<String, Object>> atletasPerformance) {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document document = abrirDocumento(out);
            LineSeparator sep = criarSeparador();

            adicionarCabecalhoRelatorio(document, "Relatório Mensal — " + periodo, sep);

            // Secção financeira
            adicionarSecao(document, "Relatório Financeiro");
            long pagas    = conta(atletasFinanceiro, "paga");
            long pendentes = conta(atletasFinanceiro, "pendente");
            Paragraph resumo = new Paragraph(
                "Total de quotas: " + atletasFinanceiro.size() +
                "   |   Pagas: " + pagas + "   |   Pendentes: " + pendentes, FONTE_TEXTO);
            resumo.setSpacingAfter(10);
            document.add(resumo);
            document.add(tabelaFinanceira(atletasFinanceiro));

            document.add(new Chunk(sep));
            document.add(Chunk.NEWLINE);

            // Secção performance
            adicionarSecao(document, "Relatório de Performance e Assiduidade");
            document.add(tabelaPerformance(atletasPerformance));

            adicionarRodape(document, sep);
            document.close();
            return out.toByteArray();
        } catch (Exception e) {
            throw new RuntimeException("Erro ao gerar relatório: " + e.getMessage());
        }
    }

    public byte[] gerarRelatorioPerformance(List<Map<String, Object>> atletasPerformance,
                                             List<Map<String, Object>> dadosEscaloes,
                                             List<Map<String, Object>> dadosJogos) {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document document = abrirDocumento(out);
            LineSeparator sep = criarSeparador();

            adicionarCabecalhoRelatorio(document, "Relatório de Performance e Assiduidade", sep);

            // --- Sumário executivo de assiduidade ---
            double mediaAssiduidade = atletasPerformance.stream()
                .mapToInt(a -> (Integer) a.get("assiduidade")).average().orElse(0);
            long atletasAbaixo50 = atletasPerformance.stream()
                .filter(a -> (Integer) a.get("assiduidade") < 50).count();
            long totalConvocacoes = atletasPerformance.stream()
                .mapToLong(a -> (Integer) a.get("convocacoes")).sum();

            PdfPTable tabelaSumario = new PdfPTable(3);
            tabelaSumario.setWidthPercentage(100);
            tabelaSumario.setSpacingAfter(20);
            tabelaSumario.addCell(celulaSumario("Média de Assiduidade",
                String.format("%.0f%%", mediaAssiduidade), "da equipa completa",
                new BaseColor(240, 240, 240), FONTE_SUMARIO_VALOR));
            tabelaSumario.addCell(celulaSumario("Atletas em Risco",
                String.valueOf(atletasAbaixo50), "assiduidade abaixo de 50%",
                atletasAbaixo50 > 0 ? new BaseColor(255, 235, 235) : new BaseColor(220, 255, 220),
                atletasAbaixo50 > 0 ? FONTE_SUMARIO_ALERTA : FONTE_SUMARIO_VALOR));
            tabelaSumario.addCell(celulaSumario("Total de Convocações",
                String.valueOf(totalConvocacoes), "em todos os jogos",
                new BaseColor(240, 240, 240), FONTE_SUMARIO_VALOR));
            document.add(tabelaSumario);

            if (atletasAbaixo50 > 0) {
                Font fonteAviso = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, COR_AVISO);
                Paragraph aviso = new Paragraph(
                    "⚠ Existem " + atletasAbaixo50 + " atleta(s) com assiduidade abaixo de 50%. Recomenda-se uma conversa com estes atletas.",
                    fonteAviso);
                aviso.setSpacingAfter(15);
                document.add(aviso);
            }

            // --- Resultados por escalão (sumário) ---
            if (!dadosEscaloes.isEmpty()) {
                adicionarSecao(document, "Resultados por Escalão");
                document.add(tabelaResultadosEscalao(dadosEscaloes));
                document.add(new Chunk(sep));
                document.add(Chunk.NEWLINE);
            }

            // --- Detalhe dos jogos com sets ---
            if (!dadosJogos.isEmpty()) {
                adicionarSecao(document, "Detalhe dos Jogos");
                document.add(tabelaJogosDetalhado(dadosJogos));
                document.add(new Chunk(sep));
                document.add(Chunk.NEWLINE);
            }

            // --- Assiduidade individual ---
            adicionarSecao(document, "Assiduidade Individual");
            document.add(tabelaPerformance(atletasPerformance));
            adicionarRodape(document, sep);
            document.close();
            return out.toByteArray();
        } catch (Exception e) {
            throw new RuntimeException("Erro ao gerar PDF de performance: " + e.getMessage());
        }
    }

    public byte[] gerarRelatorioFinanceiro(String periodo, List<Map<String, Object>> atletasFinanceiro) {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document document = abrirDocumento(out);
            LineSeparator sep = criarSeparador();

            adicionarCabecalhoRelatorio(document, "Relatório Financeiro — " + periodo, sep);

            long pagas     = conta(atletasFinanceiro, "paga");
            long pendentes = conta(atletasFinanceiro, "pendente");
            double totalRecebido   = soma(atletasFinanceiro, "paga");
            double totalPorReceber = soma(atletasFinanceiro, "pendente");

            PdfPTable tabelaSumario = new PdfPTable(3);
            tabelaSumario.setWidthPercentage(100);
            tabelaSumario.setSpacingAfter(20);
            tabelaSumario.addCell(celulaSumario("Total de Atletas",
                String.valueOf(atletasFinanceiro.size()), null,
                new BaseColor(240, 240, 240), FONTE_SUMARIO_VALOR));
            tabelaSumario.addCell(celulaSumario("Receita Recebida",
                String.format("%.2f €", totalRecebido), pagas + " quotas pagas",
                new BaseColor(220, 255, 220), FONTE_SUMARIO_VALOR));
            tabelaSumario.addCell(celulaSumario("Por Receber",
                String.format("%.2f €", totalPorReceber), pendentes + " quotas pendentes",
                new BaseColor(255, 245, 200), FONTE_SUMARIO_ALERTA));
            document.add(tabelaSumario);

            if (pendentes > 0) {
                Font fonteAviso = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, COR_AVISO);
                Paragraph aviso = new Paragraph(
                    "⚠ Existem " + pendentes + " atleta(s) com quotas por regularizar neste período.",
                    fonteAviso);
                aviso.setSpacingAfter(15);
                document.add(aviso);
            }

            document.add(tabelaFinanceira(atletasFinanceiro));
            adicionarRodape(document, sep);
            document.close();
            return out.toByteArray();
        } catch (Exception e) {
            throw new RuntimeException("Erro ao gerar PDF financeiro: " + e.getMessage());
        }
    }

    // ------------------------------------------------------------------ helpers de documento

    private Document abrirDocumento(ByteArrayOutputStream out) throws DocumentException {
        Document document = new Document(PageSize.A4);
        PdfWriter.getInstance(document, out);
        document.open();
        return document;
    }

    private LineSeparator criarSeparador() {
        LineSeparator sep = new LineSeparator();
        sep.setLineColor(COR_VERDE);
        return sep;
    }

    private void adicionarCabecalhoRelatorio(Document doc, String subtituloTexto, LineSeparator sep)
            throws DocumentException {
        doc.add(centrado(new Paragraph("Clube BelaVida", FONTE_TITULO)));

        Paragraph subtitulo = centrado(new Paragraph(subtituloTexto, FONTE_SUBTITULO));
        subtitulo.setSpacingAfter(5);
        doc.add(subtitulo);

        Paragraph data = centrado(new Paragraph("Gerado em: " + LocalDate.now(), FONTE_RODAPE));
        data.setSpacingAfter(15);
        doc.add(data);

        doc.add(new Chunk(sep));
        doc.add(Chunk.NEWLINE);
        doc.add(Chunk.NEWLINE);
    }

    private void adicionarSecao(Document doc, String titulo) throws DocumentException {
        Paragraph p = new Paragraph(titulo, FONTE_SUBTITULO);
        p.setSpacingBefore(10);
        p.setSpacingAfter(10);
        doc.add(p);
    }

    private void adicionarRodape(Document doc, LineSeparator sep) throws DocumentException {
        doc.add(new Chunk(sep));
        doc.add(Chunk.NEWLINE);
        doc.add(centrado(new Paragraph(
            "Documento gerado automaticamente pelo sistema de gestão do Clube BelaVida.",
            FONTE_RODAPE)));
    }

    // ------------------------------------------------------------------ helpers de tabela

    private PdfPTable tabelaFinanceira(List<Map<String, Object>> dados) {
        PdfPTable tabela = new PdfPTable(3);
        tabela.setWidthPercentage(100);
        tabela.setSpacingAfter(20);
        adicionarCabecalhoTabela(tabela, "Atleta",   FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Período",  FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Estado",   FONTE_CABECALHO_TAB);
        for (Map<String, Object> atleta : dados) {
            adicionarCelulaTabela(tabela, (String) atleta.get("nome"),   FONTE_TEXTO);
            adicionarCelulaTabela(tabela, (String) atleta.get("periodo"), FONTE_TEXTO);
            String estado = (String) atleta.get("estado");
            PdfPCell celulaEstado = new PdfPCell(new Phrase(
                "paga".equals(estado) ? "Paga" : "Pendente", FONTE_TEXTO));
            celulaEstado.setPadding(6);
            celulaEstado.setBorderColor(BaseColor.LIGHT_GRAY);
            celulaEstado.setBackgroundColor(
                "paga".equals(estado) ? new BaseColor(220, 255, 220) : new BaseColor(255, 245, 200));
            tabela.addCell(celulaEstado);
        }
        return tabela;
    }

    private PdfPTable tabelaPerformance(List<Map<String, Object>> dados) {
        PdfPTable tabela = new PdfPTable(3);
        tabela.setWidthPercentage(100);
        tabela.setSpacingAfter(20);
        adicionarCabecalhoTabela(tabela, "Atleta",                   FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "▲▼ Assiduidade (%)", FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Convocações",              FONTE_CABECALHO_TAB);
        for (Map<String, Object> atleta : dados) {
            adicionarCelulaTabela(tabela, (String) atleta.get("nome"), FONTE_TEXTO);

            int ass = (Integer) atleta.get("assiduidade");
            String seta = ass >= 75 ? "▲ " : (ass >= 50 ? "► " : "▼ ");
            BaseColor bgAss = ass >= 75
                ? new BaseColor(220, 255, 220)   // verde — boa assiduidade
                : (ass >= 50
                    ? new BaseColor(255, 245, 200) // amarelo — razoável
                    : new BaseColor(255, 235, 235)); // vermelho — em risco
            PdfPCell celulaAss = new PdfPCell(new Phrase(seta + ass + "%", FONTE_TEXTO));
            celulaAss.setPadding(6);
            celulaAss.setBorderColor(BaseColor.LIGHT_GRAY);
            celulaAss.setBackgroundColor(bgAss);
            tabela.addCell(celulaAss);

            adicionarCelulaTabela(tabela, atleta.get("convocacoes").toString(), FONTE_TEXTO);
        }
        return tabela;
    }

    private PdfPTable tabelaResultadosEscalao(List<Map<String, Object>> dados) {
        PdfPTable tabela = new PdfPTable(5);
        tabela.setWidthPercentage(100);
        tabela.setSpacingAfter(20);
        adicionarCabecalhoTabela(tabela, "Escalão",         FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Jogos",           FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "▲ Vitórias", FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "▼ Derrotas", FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Pontos",          FONTE_CABECALHO_TAB);
        for (Map<String, Object> linha : dados) {
            adicionarCelulaTabela(tabela, (String) linha.get("escalao"),     FONTE_TEXTO);
            adicionarCelulaTabela(tabela, String.valueOf(linha.get("jogos")), FONTE_TEXTO);

            // vitórias — célula verde com seta ▲
            long vitorias = (long) linha.get("vitorias");
            PdfPCell celulaV = new PdfPCell(new Phrase("▲ " + vitorias, FONTE_TEXTO));
            celulaV.setPadding(6);
            celulaV.setBorderColor(BaseColor.LIGHT_GRAY);
            celulaV.setBackgroundColor(vitorias > 0
                ? new BaseColor(220, 255, 220)
                : new BaseColor(245, 245, 245));
            tabela.addCell(celulaV);

            // derrotas — célula vermelha com seta ▼
            long derrotas = (long) linha.get("derrotas");
            PdfPCell celulaD = new PdfPCell(new Phrase("▼ " + derrotas, FONTE_TEXTO));
            celulaD.setPadding(6);
            celulaD.setBorderColor(BaseColor.LIGHT_GRAY);
            celulaD.setBackgroundColor(derrotas > 0
                ? new BaseColor(255, 235, 235)
                : new BaseColor(245, 245, 245));
            tabela.addCell(celulaD);

            adicionarCelulaTabela(tabela, String.valueOf(linha.get("pontos")), FONTE_TEXTO);
        }
        return tabela;
    }

    private PdfPTable tabelaJogosDetalhado(List<Map<String, Object>> dados) {
        PdfPTable tabela = new PdfPTable(5);
        tabela.setWidthPercentage(100);
        tabela.setSpacingAfter(20);
        try { tabela.setWidths(new float[]{15, 20, 20, 12, 33}); } catch (DocumentException ignored) {}
        adicionarCabecalhoTabela(tabela, "Escalão",    FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Data",       FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Adversário", FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Resultado",  FONTE_CABECALHO_TAB);
        adicionarCabecalhoTabela(tabela, "Sets",       FONTE_CABECALHO_TAB);
        for (Map<String, Object> jogo : dados) {
            adicionarCelulaTabela(tabela, (String) jogo.get("escalao"),   FONTE_TEXTO);
            adicionarCelulaTabela(tabela, (String) jogo.get("data"),      FONTE_TEXTO);
            adicionarCelulaTabela(tabela, (String) jogo.get("adversario"), FONTE_TEXTO);

            int bv = (int) jogo.get("setsBelavida");
            int adv = (int) jogo.get("setsAdversario");
            boolean vitoria = bv > adv;
            String seta = vitoria ? "▲ " : "▼ ";
            PdfPCell celulaRes = new PdfPCell(new Phrase(seta + bv + "-" + adv, FONTE_TEXTO));
            celulaRes.setPadding(6);
            celulaRes.setBorderColor(BaseColor.LIGHT_GRAY);
            celulaRes.setBackgroundColor(vitoria
                ? new BaseColor(220, 255, 220)
                : new BaseColor(255, 235, 235));
            tabela.addCell(celulaRes);

            adicionarCelulaTabela(tabela, (String) jogo.get("detalhe"), FONTE_TEXTO);
        }
        return tabela;
    }

    private PdfPCell celulaSumario(String label, String valor, String sublabel,
                                    BaseColor bg, Font fonteValor) {
        PdfPCell cell = new PdfPCell();
        cell.setPadding(12);
        cell.setBackgroundColor(bg);
        cell.setBorderColor(BaseColor.LIGHT_GRAY);
        cell.addElement(new Phrase(label, FONTE_SUMARIO_TEXTO));
        cell.addElement(new Phrase(valor, fonteValor));
        if (sublabel != null) cell.addElement(new Phrase(sublabel, FONTE_SUMARIO_TEXTO));
        return cell;
    }

    private void adicionarCabecalhoTabela(PdfPTable table, String texto, Font fonte) {
        PdfPCell cell = new PdfPCell(new Phrase(texto, fonte));
        cell.setBackgroundColor(COR_VERDE);
        cell.setPadding(8);
        cell.setBorderColor(BaseColor.WHITE);
        table.addCell(cell);
    }

    private void adicionarCelulaTabela(PdfPTable table, String texto, Font fonte) {
        PdfPCell cell = new PdfPCell(new Phrase(texto, fonte));
        cell.setPadding(6);
        cell.setBorderColor(BaseColor.LIGHT_GRAY);
        table.addCell(cell);
    }

    private void adicionarLinhaTabela(PdfPTable table, String campo, String valor,
                                       Font fonteCampo, Font fonteValor) {
        PdfPCell cellCampo = new PdfPCell(new Phrase(campo, fonteCampo));
        cellCampo.setBorder(Rectangle.BOTTOM);
        cellCampo.setPadding(8);
        cellCampo.setBackgroundColor(new BaseColor(245, 245, 245));
        PdfPCell cellValor = new PdfPCell(new Phrase(valor, fonteValor));
        cellValor.setBorder(Rectangle.BOTTOM);
        cellValor.setPadding(8);
        table.addCell(cellCampo);
        table.addCell(cellValor);
    }

    // ------------------------------------------------------------------ utilitários

    private static Paragraph centrado(Paragraph p) {
        p.setAlignment(Element.ALIGN_CENTER);
        return p;
    }

    private static long conta(List<Map<String, Object>> lista, String estado) {
        return lista.stream().filter(a -> estado.equals(a.get("estado"))).count();
    }

    private static double soma(List<Map<String, Object>> lista, String estado) {
        return lista.stream()
            .filter(a -> estado.equals(a.get("estado")))
            .mapToDouble(a -> (Double) a.getOrDefault("valor", BusinessConstants.QUOTA_VALOR_PADRAO))
            .sum();
    }
}
