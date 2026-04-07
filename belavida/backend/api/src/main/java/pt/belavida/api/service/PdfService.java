package pt.belavida.api.service;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import com.itextpdf.text.pdf.draw.LineSeparator;
import org.springframework.stereotype.Service;
import java.io.ByteArrayOutputStream;
import java.time.LocalDate;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public class PdfService {

    public byte[] gerarReciboPagamento(String nomeAtleta, String nifAtleta, 
                                        String periodo, Double valor, String dataPagamento) {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document document = new Document(PageSize.A4);
            PdfWriter.getInstance(document, out);
            document.open();

            // Fontes
            Font fonteTitulo = new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD, new BaseColor(0, 100, 60));
            Font fonteSubtitulo = new Font(Font.FontFamily.HELVETICA, 12, Font.NORMAL, BaseColor.DARK_GRAY);
            Font fonteCampo = new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD, BaseColor.BLACK);
            Font fonteValor = new Font(Font.FontFamily.HELVETICA, 11, Font.NORMAL, BaseColor.BLACK);
            Font fonteRodape = new Font(Font.FontFamily.HELVETICA, 9, Font.ITALIC, BaseColor.GRAY);

            // Cabeçalho
            Paragraph titulo = new Paragraph("Clube BelaVida", fonteTitulo);
            titulo.setAlignment(Element.ALIGN_CENTER);
            document.add(titulo);

            Paragraph subtitulo = new Paragraph("Recibo de Pagamento de Mensalidade", fonteSubtitulo);
            subtitulo.setAlignment(Element.ALIGN_CENTER);
            subtitulo.setSpacingAfter(20);
            document.add(subtitulo);

            // Linha separadora
            LineSeparator separator = new LineSeparator();
            separator.setLineColor(new BaseColor(0, 100, 60));
            document.add(new Chunk(separator));

            // Espaço
            document.add(Chunk.NEWLINE);
            document.add(Chunk.NEWLINE);

            // Tabela com os dados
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

            // Linha separadora
            document.add(new Chunk(separator));
            document.add(Chunk.NEWLINE);

            // Rodapé
            Paragraph rodape = new Paragraph(
                "Este recibo foi gerado automaticamente pelo sistema de gestão do Clube BelaVida.",
                fonteRodape
            );
            rodape.setAlignment(Element.ALIGN_CENTER);
            document.add(rodape);

            document.close();
            return out.toByteArray();

        } catch (Exception e) {
            throw new RuntimeException("Erro ao gerar PDF: " + e.getMessage());
        }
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

    public byte[] gerarRelatorioMensal(String periodo, 
                                    List<Map<String, Object>> atletasFinanceiro,
                                    List<Map<String, Object>> atletasPerformance) {
    try {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        Document document = new Document(PageSize.A4);
        PdfWriter.getInstance(document, out);
        document.open();

        // Fontes
        Font fonteTitulo = new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD, new BaseColor(0, 100, 60));
        Font fonteSubtitulo = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, BaseColor.DARK_GRAY);
        Font fonteCabecalho = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, BaseColor.WHITE);
        Font fonteTexto = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, BaseColor.BLACK);
        Font fonteRodape = new Font(Font.FontFamily.HELVETICA, 9, Font.ITALIC, BaseColor.GRAY);

        // Cabeçalho
        Paragraph titulo = new Paragraph("Clube BelaVida", fonteTitulo);
        titulo.setAlignment(Element.ALIGN_CENTER);
        document.add(titulo);

        Paragraph subtitulo = new Paragraph("Relatório Mensal — " + periodo, fonteSubtitulo);
        subtitulo.setAlignment(Element.ALIGN_CENTER);
        subtitulo.setSpacingAfter(5);
        document.add(subtitulo);

        Paragraph dataGeracao = new Paragraph(
            "Gerado em: " + LocalDate.now().toString(), fonteRodape
        );
        dataGeracao.setAlignment(Element.ALIGN_CENTER);
        dataGeracao.setSpacingAfter(15);
        document.add(dataGeracao);

        // Linha separadora
        LineSeparator separator = new LineSeparator();
        separator.setLineColor(new BaseColor(0, 100, 60));
        document.add(new Chunk(separator));
        document.add(Chunk.NEWLINE);

        // --- SECÇÃO FINANCEIRA ---
        Paragraph tituloFinanceiro = new Paragraph("Relatório Financeiro", fonteSubtitulo);
        tituloFinanceiro.setSpacingBefore(10);
        tituloFinanceiro.setSpacingAfter(10);
        document.add(tituloFinanceiro);

        // Resumo financeiro
        long pagas = atletasFinanceiro.stream()
            .filter(a -> "paga".equals(a.get("estado"))).count();
        long pendentes = atletasFinanceiro.stream()
            .filter(a -> "pendente".equals(a.get("estado"))).count();

        Paragraph resumo = new Paragraph(
            "Total de quotas: " + atletasFinanceiro.size() + 
            "   |   Pagas: " + pagas + 
            "   |   Pendentes: " + pendentes,
            fonteTexto
        );
        resumo.setSpacingAfter(10);
        document.add(resumo);

        // Tabela financeira
        PdfPTable tabelaFinanceira = new PdfPTable(3);
        tabelaFinanceira.setWidthPercentage(100);
        tabelaFinanceira.setSpacingAfter(20);

        // Cabeçalhos
        adicionarCabecalhoTabela(tabelaFinanceira, "Atleta", fonteCabecalho);
        adicionarCabecalhoTabela(tabelaFinanceira, "Período", fonteCabecalho);
        adicionarCabecalhoTabela(tabelaFinanceira, "Estado", fonteCabecalho);

        // Dados
        for (Map<String, Object> atleta : atletasFinanceiro) {
            adicionarCelulaTabela(tabelaFinanceira, (String) atleta.get("nome"), fonteTexto);
            adicionarCelulaTabela(tabelaFinanceira, (String) atleta.get("periodo"), fonteTexto);
            String estado = (String) atleta.get("estado");
            PdfPCell celulaEstado = new PdfPCell(new Phrase(
                estado.equals("paga") ? "Paga" : "Pendente", fonteTexto
            ));
            celulaEstado.setPadding(6);
            celulaEstado.setBorderColor(BaseColor.LIGHT_GRAY);
            celulaEstado.setBackgroundColor(
                estado.equals("paga") ? new BaseColor(220, 255, 220) : new BaseColor(255, 245, 200)
            );
            tabelaFinanceira.addCell(celulaEstado);
        }
        document.add(tabelaFinanceira);

        // Linha separadora
        document.add(new Chunk(separator));
        document.add(Chunk.NEWLINE);

        // --- SECÇÃO PERFORMANCE ---
        Paragraph tituloPerformance = new Paragraph("Relatório de Performance e Assiduidade", fonteSubtitulo);
        tituloPerformance.setSpacingBefore(10);
        tituloPerformance.setSpacingAfter(10);
        document.add(tituloPerformance);

        // Tabela de performance
        PdfPTable tabelaPerformance = new PdfPTable(3);
        tabelaPerformance.setWidthPercentage(100);
        tabelaPerformance.setSpacingAfter(20);

        adicionarCabecalhoTabela(tabelaPerformance, "Atleta", fonteCabecalho);
        adicionarCabecalhoTabela(tabelaPerformance, "Assiduidade (%)", fonteCabecalho);
        adicionarCabecalhoTabela(tabelaPerformance, "Convocações", fonteCabecalho);

        for (Map<String, Object> atleta : atletasPerformance) {
            adicionarCelulaTabela(tabelaPerformance, (String) atleta.get("nome"), fonteTexto);
            adicionarCelulaTabela(tabelaPerformance, atleta.get("assiduidade") + "%", fonteTexto);
            adicionarCelulaTabela(tabelaPerformance, atleta.get("convocacoes").toString(), fonteTexto);
        }
        document.add(tabelaPerformance);

        // Rodapé
        document.add(new Chunk(separator));
        document.add(Chunk.NEWLINE);
        Paragraph rodape = new Paragraph(
            "Documento gerado automaticamente pelo sistema de gestão do Clube BelaVida.",
            fonteRodape
        );
        rodape.setAlignment(Element.ALIGN_CENTER);
        document.add(rodape);

        document.close();
        return out.toByteArray();

    } catch (Exception e) {
        throw new RuntimeException("Erro ao gerar relatório: " + e.getMessage());
    }
}

private void adicionarCabecalhoTabela(PdfPTable table, String texto, Font fonte) {
    PdfPCell cell = new PdfPCell(new Phrase(texto, fonte));
    cell.setBackgroundColor(new BaseColor(0, 100, 60));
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
}