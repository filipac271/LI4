package pt.belavida.api.service;

import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
public class EmailService {

    private final JavaMailSender mailSender;

    public EmailService(JavaMailSender mailSender) {
        this.mailSender = mailSender;
    }

    // Email de cobrança de quota
    public void enviarCobranca(String destinatario, String nomeAtleta, String periodo) {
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
    }

    // Email de convocatória
    public void enviarConvocatoria(String destinatario, String nomeAtleta, 
                                    String dataJogo, String hora, String local) {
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
    }
}