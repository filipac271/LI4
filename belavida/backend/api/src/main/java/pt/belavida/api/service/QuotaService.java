package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.Quota;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.QuotaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class QuotaService {

    private final QuotaRepository quotaRepository;
    private final AtletaRepository atletaRepository;
    private final EmailService emailService;

    public QuotaService(QuotaRepository quotaRepository, 
                        AtletaRepository atletaRepository,
                        EmailService emailService) {
        this.quotaRepository = quotaRepository;
        this.atletaRepository = atletaRepository;
        this.emailService = emailService;
    }

    public List<Quota> listarPendentes() {
        return quotaRepository.findByEstado("pendente");
    }

    public List<Quota> listarPorAtleta(UUID atletaId) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        return quotaRepository.findByAtleta(atleta);
    }

    public Quota criar(UUID atletaId, String periodo, Double valor) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

        if (quotaRepository.existsByAtletaAndPeriodo(atleta, periodo)) {
            throw new IllegalArgumentException("Já existe uma quota para este atleta neste período.");
        }

        Quota quota = new Quota();
        quota.setAtleta(atleta);
        quota.setPeriodo(periodo);
        quota.setValor(valor != null ? valor : 20.0);
        quota.setEstado("pendente");
        quota.setCriadoEm(LocalDate.now());

        return quotaRepository.save(quota);
    }

    public Quota marcarPaga(UUID id) {
        Quota quota = quotaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Quota não encontrada."));

        if (quota.getEstado().equals("paga")) {
            throw new IllegalArgumentException("Esta quota já se encontra paga.");
        }

        quota.setEstado("paga");
        quota.setDataPagamento(LocalDate.now());
        return quotaRepository.save(quota);
    }

    public Quota registarNotificacao(UUID id) {
        Quota quota = quotaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Quota não encontrada."));

        // Enviar email real
        emailService.enviarCobranca(
            quota.getAtleta().getEmail(),
            quota.getAtleta().getNome(),
            quota.getPeriodo()
        );

        quota.setNotificadoEm(LocalDate.now());
        return quotaRepository.save(quota);
    }
}