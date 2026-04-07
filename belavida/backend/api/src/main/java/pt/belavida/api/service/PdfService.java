package pt.belavida.api.service;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import com.itextpdf.text.pdf.draw.LineSeparator;
import org.springframework.stereotype.Service;
import java.io.ByteArrayOutputStream;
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

public byte[] gerarRelatorioPerformance(List<Map<String, Object>> atletasPerformance) {
  try {
      ByteArrayOutputStream out = new ByteArrayOutputStream();
      Document document = new Document(PageSize.A4);
      PdfWriter.getInstance(document, out);
      document.open();

      Font fonteTitulo = new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD, new BaseColor(0, 100, 60));
      Font fonteSubtitulo = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, BaseColor.DARK_GRAY);
      Font fonteCabecalho = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, BaseColor.WHITE);
      Font fonteTexto = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, BaseColor.BLACK);
      Font fonteRodape = new Font(Font.FontFamily.HELVETICA, 9, Font.ITALIC, BaseColor.GRAY);

      Paragraph titulo = new Paragraph("Clube BelaVida", fonteTitulo);
      titulo.setAlignment(Element.ALIGN_CENTER);
      document.add(titulo);

      Paragraph subtitulo = new Paragraph("Relatório de Performance e Assiduidade", fonteSubtitulo);
      subtitulo.setAlignment(Element.ALIGN_CENTER);
      subtitulo.setSpacingAfter(5);
      document.add(subtitulo);

      Paragraph dataGeracao = new Paragraph(
          "Gerado em: " + LocalDate.now().toString(), fonteRodape
      );
      dataGeracao.setAlignment(Element.ALIGN_CENTER);
      dataGeracao.setSpacingAfter(15);
      document.add(dataGeracao);

      LineSeparator separator = new LineSeparator();
      separator.setLineColor(new BaseColor(0, 100, 60));
      document.add(new Chunk(separator));
      document.add(Chunk.NEWLINE);
      document.add(Chunk.NEWLINE);

      // Calcular métricas de sumário
double mediaAssiduidade = atletasPerformance.stream()
.mapToInt(a -> (Integer) a.get("assiduidade"))
.average()
.orElse(0);

long atletasAbaixo50 = atletasPerformance.stream()
.filter(a -> (Integer) a.get("assiduidade") < 50)
.count();

long totalConvocacoes = atletasPerformance.stream()
.mapToLong(a -> (Integer) a.get("convocacoes"))
.sum();

Font fonteSumario = new Font(Font.FontFamily.HELVETICA, 11, Font.NORMAL, BaseColor.BLACK);
Font fonteSumarioValor = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, new BaseColor(0, 100, 60));
Font fonteSumarioAlerta = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, new BaseColor(200, 100, 0));

PdfPTable tabelaSumario = new PdfPTable(3);
tabelaSumario.setWidthPercentage(100);
tabelaSumario.setSpacingAfter(20);

// Célula: Média de assiduidade
PdfPCell celulaMedia = new PdfPCell();
celulaMedia.setPadding(12);
celulaMedia.setBackgroundColor(new BaseColor(240, 240, 240));
celulaMedia.setBorderColor(BaseColor.LIGHT_GRAY);
celulaMedia.addElement(new Phrase("Média de Assiduidade", fonteSumario));
celulaMedia.addElement(new Phrase(String.format("%.0f%%", mediaAssiduidade), fonteSumarioValor));
celulaMedia.addElement(new Phrase("da equipa completa", fonteSumario));
tabelaSumario.addCell(celulaMedia);

// Célula: Atletas em risco
PdfPCell celulaRisco = new PdfPCell();
celulaRisco.setPadding(12);
celulaRisco.setBackgroundColor(atletasAbaixo50 > 0 ? new BaseColor(255, 235, 235) : new BaseColor(220, 255, 220));
celulaRisco.setBorderColor(BaseColor.LIGHT_GRAY);
celulaRisco.addElement(new Phrase("Atletas em Risco", fonteSumario));
celulaRisco.addElement(new Phrase(
String.valueOf(atletasAbaixo50),
atletasAbaixo50 > 0 ? fonteSumarioAlerta : fonteSumarioValor
));
celulaRisco.addElement(new Phrase("assiduidade abaixo de 50%", fonteSumario));
tabelaSumario.addCell(celulaRisco);

// Célula: Total de convocações
PdfPCell celulaConvocacoes = new PdfPCell();
celulaConvocacoes.setPadding(12);
celulaConvocacoes.setBackgroundColor(new BaseColor(240, 240, 240));
celulaConvocacoes.setBorderColor(BaseColor.LIGHT_GRAY);
celulaConvocacoes.addElement(new Phrase("Total de Convocações", fonteSumario));
celulaConvocacoes.addElement(new Phrase(String.valueOf(totalConvocacoes), fonteSumarioValor));
celulaConvocacoes.addElement(new Phrase("em todos os jogos", fonteSumario));
tabelaSumario.addCell(celulaConvocacoes);

document.add(tabelaSumario);

// Aviso se houver atletas em risco
if (atletasAbaixo50 > 0) {
Font fonteAviso = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, new BaseColor(180, 80, 0));
Paragraph aviso = new Paragraph(
    "⚠ Existem " + atletasAbaixo50 + " atleta(s) com assiduidade abaixo de 50%. Recomenda-se uma conversa com estes atletas.",
    fonteAviso
);
aviso.setSpacingAfter(15);
document.add(aviso);
}

      PdfPTable tabela = new PdfPTable(3);
      tabela.setWidthPercentage(100);
      tabela.setSpacingAfter(20);

      adicionarCabecalhoTabela(tabela, "Atleta", fonteCabecalho);
      adicionarCabecalhoTabela(tabela, "Assiduidade (%)", fonteCabecalho);
      adicionarCabecalhoTabela(tabela, "Convocações", fonteCabecalho);

      for (Map<String, Object> atleta : atletasPerformance) {
          adicionarCelulaTabela(tabela, (String) atleta.get("nome"), fonteTexto);
          adicionarCelulaTabela(tabela, atleta.get("assiduidade") + "%", fonteTexto);
          adicionarCelulaTabela(tabela, atleta.get("convocacoes").toString(), fonteTexto);
      }
      document.add(tabela);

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
      throw new RuntimeException("Erro ao gerar PDF de performance: " + e.getMessage());
  }
}

public byte[] gerarRelatorioFinanceiro(String periodo, List<Map<String, Object>> atletasFinanceiro) {
  try {
      ByteArrayOutputStream out = new ByteArrayOutputStream();
      Document document = new Document(PageSize.A4);
      PdfWriter.getInstance(document, out);
      document.open();

      Font fonteTitulo = new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD, new BaseColor(0, 100, 60));
      Font fonteSubtitulo = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, BaseColor.DARK_GRAY);
      Font fonteCabecalho = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, BaseColor.WHITE);
      Font fonteTexto = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, BaseColor.BLACK);
      Font fonteRodape = new Font(Font.FontFamily.HELVETICA, 9, Font.ITALIC, BaseColor.GRAY);

      Paragraph titulo = new Paragraph("Clube BelaVida", fonteTitulo);
      titulo.setAlignment(Element.ALIGN_CENTER);
      document.add(titulo);

      Paragraph subtitulo = new Paragraph("Relatório Financeiro — " + periodo, fonteSubtitulo);
      subtitulo.setAlignment(Element.ALIGN_CENTER);
      subtitulo.setSpacingAfter(5);
      document.add(subtitulo);

      Paragraph dataGeracao = new Paragraph(
          "Gerado em: " + LocalDate.now().toString(), fonteRodape
      );
      dataGeracao.setAlignment(Element.ALIGN_CENTER);
      dataGeracao.setSpacingAfter(15);
      document.add(dataGeracao);

      LineSeparator separator = new LineSeparator();
      separator.setLineColor(new BaseColor(0, 100, 60));
      document.add(new Chunk(separator));
      document.add(Chunk.NEWLINE);
      document.add(Chunk.NEWLINE);

      // Bloco de sumário executivo
long pagas = atletasFinanceiro.stream()
.filter(a -> "paga".equals(a.get("estado"))).count();

long pendentes = atletasFinanceiro.stream()
.filter(a -> "pendente".equals(a.get("estado"))).count();

double totalRecebido = atletasFinanceiro.stream()
.filter(a -> "paga".equals(a.get("estado")))
.mapToDouble(a -> (Double) a.getOrDefault("valor", 20.0))
.sum();

double totalPorReceber = atletasFinanceiro.stream()
.filter(a -> "pendente".equals(a.get("estado")))
.mapToDouble(a -> (Double) a.getOrDefault("valor", 20.0))
.sum();

Font fonteSumario = new Font(Font.FontFamily.HELVETICA, 11, Font.NORMAL, BaseColor.BLACK);
Font fonteSumarioValor = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, new BaseColor(0, 100, 60));
Font fonteSumarioAlerta = new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD, new BaseColor(200, 100, 0));

PdfPTable tabelaSumario = new PdfPTable(3);
tabelaSumario.setWidthPercentage(100);
tabelaSumario.setSpacingAfter(20);

// Célula: Total de atletas
PdfPCell celulaAtletas = new PdfPCell();
celulaAtletas.setPadding(12);
celulaAtletas.setBackgroundColor(new BaseColor(240, 240, 240));
celulaAtletas.setBorderColor(BaseColor.LIGHT_GRAY);
celulaAtletas.addElement(new Phrase("Total de Atletas", fonteSumario));
celulaAtletas.addElement(new Phrase(String.valueOf(atletasFinanceiro.size()), fonteSumarioValor));
tabelaSumario.addCell(celulaAtletas);

// Célula: Receita recebida
PdfPCell celulaRecebido = new PdfPCell();
celulaRecebido.setPadding(12);
celulaRecebido.setBackgroundColor(new BaseColor(220, 255, 220));
celulaRecebido.setBorderColor(BaseColor.LIGHT_GRAY);
celulaRecebido.addElement(new Phrase("Receita Recebida", fonteSumario));
celulaRecebido.addElement(new Phrase(String.format("%.2f €", totalRecebido), fonteSumarioValor));
celulaRecebido.addElement(new Phrase(pagas + " quotas pagas", fonteSumario));
tabelaSumario.addCell(celulaRecebido);

// Célula: Receita por receber
PdfPCell celulaPorReceber = new PdfPCell();
celulaPorReceber.setPadding(12);
celulaPorReceber.setBackgroundColor(new BaseColor(255, 245, 200));
celulaPorReceber.setBorderColor(BaseColor.LIGHT_GRAY);
celulaPorReceber.addElement(new Phrase("Por Receber", fonteSumario));
celulaPorReceber.addElement(new Phrase(String.format("%.2f €", totalPorReceber), fonteSumarioAlerta));
celulaPorReceber.addElement(new Phrase(pendentes + " quotas pendentes", fonteSumario));
tabelaSumario.addCell(celulaPorReceber);

document.add(tabelaSumario);

// Aviso se houver pendentes
if (pendentes > 0) {
Font fonteAviso = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, new BaseColor(180, 80, 0));
Paragraph aviso = new Paragraph(
    "⚠ Existem " + pendentes + " atleta(s) com quotas por regularizar neste período.",
    fonteAviso
);
aviso.setSpacingAfter(15);
document.add(aviso);
}

      // Tabela
      PdfPTable tabela = new PdfPTable(3);
      tabela.setWidthPercentage(100);
      tabela.setSpacingAfter(20);

      adicionarCabecalhoTabela(tabela, "Atleta", fonteCabecalho);
      adicionarCabecalhoTabela(tabela, "Período", fonteCabecalho);
      adicionarCabecalhoTabela(tabela, "Estado", fonteCabecalho);

      for (Map<String, Object> atleta : atletasFinanceiro) {
          adicionarCelulaTabela(tabela, (String) atleta.get("nome"), fonteTexto);
          adicionarCelulaTabela(tabela, (String) atleta.get("periodo"), fonteTexto);
          String estado = (String) atleta.get("estado");
          PdfPCell celulaEstado = new PdfPCell(new Phrase(
              estado.equals("paga") ? "Paga" : "Pendente", fonteTexto
          ));
          celulaEstado.setPadding(6);
          celulaEstado.setBorderColor(BaseColor.LIGHT_GRAY);
          celulaEstado.setBackgroundColor(
              estado.equals("paga") ? new BaseColor(220, 255, 220) : new BaseColor(255, 245, 200)
          );
          tabela.addCell(celulaEstado);
      }
      document.add(tabela);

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
      throw new RuntimeException("Erro ao gerar PDF financeiro: " + e.getMessage());
  }
}
}