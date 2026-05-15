package pt.belavida.api.service;

import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.repository.AtletaRepository;
import java.time.LocalDate;
import java.util.List;

@Component
public class QuotaScheduler {

    private static final Logger log = LoggerFactory.getLogger(QuotaScheduler.class);

    private final AtletaRepository atletaRepository;
    private final QuotaService quotaService;

    public QuotaScheduler(AtletaRepository atletaRepository, QuotaService quotaService) {
        this.atletaRepository = atletaRepository;
        this.quotaService = quotaService;
    }

    // Ao arrancar a aplicação, garante que as quotas do mês atual existem
    @PostConstruct
    public void inicializar() {
        gerarQuotasMesAtual();
    }

    // Corre no primeiro dia de cada mês à meia-noite
    @Scheduled(cron = "0 0 0 1 * *")
    public void gerarQuotasMensais() {
        String periodo = LocalDate.now().getYear() + "-" +
                        String.format("%02d", LocalDate.now().getMonthValue());

        quotaService.marcarAtrasosAnteriores(periodo);

        List<Atleta> atletas = atletaRepository.findByAtivo(true);
        for (Atleta atleta : atletas) {
            try {
                quotaService.criar(atleta.getId(), periodo, 20.0);
            } catch (IllegalArgumentException e) {
                // Quota já existe para este período, ignora
            }
        }
    }

    // Método manual para gerar quotas do mês atual (para testes)
    public void gerarQuotasMesAtual() {
        List<Atleta> atletas = atletaRepository.findByAtivo(true);
        String periodo = LocalDate.now().getYear() + "-" + 
                        String.format("%02d", LocalDate.now().getMonthValue());

        for (Atleta atleta : atletas) {
            try {
                quotaService.criar(atleta.getId(), periodo, 20.0);
                log.debug("Quota criada para período {}", periodo);
            } catch (IllegalArgumentException e) {
                log.debug("Quota já existe para período {}", periodo);
            }
        }
    }
}