package pt.belavida.api.service;

import jakarta.mail.internet.MimeMessage;
import jakarta.mail.util.ByteArrayDataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Service
public class EmailService {

    private static final Logger log = LoggerFactory.getLogger(EmailService.class);

    private final JavaMailSender mailSender;
    private final PdfService pdfService;

    public EmailService(JavaMailSender mailSender, PdfService pdfService) {
        this.mailSender = mailSender;
        this.pdfService = pdfService;
    }

    // Email de boas-vindas ao registar novo atleta
    public void enviarBoasVindas(String destinatario, String nomeAtleta) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(destinatario);
            message.setSubject("Clube BelaVida — Bem-vindo!");
            message.setText(
                "Olá " + nomeAtleta + ",\n\n" +
                "A tua inscrição no Clube Desportivo BelaVida foi registada com sucesso.\n\n" +
                "Qualquer dúvida ou questão, não hesites em contactar a equipa administrativa.\n\n" +
                "Boas sessões de treino!\n\n" +
                "Cumprimentos,\n" +
                "Clube BelaVida"
            );
            mailSender.send(message);
        } catch (Exception e) {
            log.error("Falha ao enviar boas-vindas para {}: {}", destinatario, e.getMessage());
            throw new RuntimeException("Erro ao enviar email de boas-vindas.", e);
        }
    }

    // Email de cobrança de quota
    public void enviarCobranca(String destinatario, String nomeAtleta, String periodo) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(destinatario);
            message.setSubject("Clube BelaVida — Mensalidade Pendente");
            message.setText(
                "Olá,\n\n" +
                "Este é um lembrete de que a mensalidade de " + nomeAtleta +
                " referente ao período " + periodo + " ainda se encontra pendente.\n\n" +
                "Por favor, proceda ao pagamento o mais brevemente possível.\n\n" +
                "Cumprimentos,\n" +
                "Clube BelaVida"
            );
            mailSender.send(message);
        } catch (Exception e) {
            log.error("Falha ao enviar cobrança para {}: {}", destinatario, e.getMessage());
            throw new RuntimeException("Erro ao enviar email de cobrança.", e);
        }
    }

    // Email de recibo com PDF em anexo
    public void enviarRecibo(String destinatario, String nomeAtleta, String nifAtleta,
                              String periodo, Double valor, String dataPagamento) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true);

            helper.setTo(destinatario);
            helper.setSubject("Clube BelaVida — Recibo de Pagamento");
            helper.setText(
                "Olá " + nomeAtleta + ",\n\n" +
                "O pagamento da mensalidade referente ao período " + periodo + 
                " foi registado com sucesso.\n\n" +
                "Segue em anexo o recibo de pagamento.\n\n" +
                "Cumprimentos,\n" +
                "Clube BelaVida"
            );

            // Gerar e anexar o PDF
            byte[] pdf = pdfService.gerarReciboPagamento(
                nomeAtleta, nifAtleta, periodo, valor, dataPagamento
            );
            helper.addAttachment(
                "Recibo_" + periodo + ".pdf",
                new ByteArrayDataSource(pdf, "application/pdf")
            );

            mailSender.send(message);
        } catch (Exception e) {
            throw new RuntimeException("Erro ao enviar recibo: " + e.getMessage());
        }
    }

    // Email de convocatória
    public void enviarConvocatoria(String destinatario, String nomeAtleta,
                                    String dataJogo, String hora, String local) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(destinatario);
            message.setSubject("Clube BelaVida — Convocatória para Jogo");
            message.setText(
                "Olá " + nomeAtleta + ",\n\n" +
                "Ficaste convocado para o próximo jogo oficial do Clube BelaVida.\n\n" +
                "Detalhes do jogo:\n" +
                "• Data: " + dataJogo + "\n" +
                "• Hora: " + hora + "\n" +
                "• Local: " + local + "\n\n" +
                "Apresenta-te com 30 minutos de antecedência.\n\n" +
                "Cumprimentos,\n" +
                "Clube BelaVida"
            );
            mailSender.send(message);
        } catch (Exception e) {
            log.error("Falha ao enviar convocatória para {}: {}", destinatario, e.getMessage());
            throw new RuntimeException("Erro ao enviar email de convocatória.", e);
        }
    }
}