package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import pt.belavida.api.BusinessConstants;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.EstadoQuota;
import pt.belavida.api.model.Escalao;
import pt.belavida.api.model.Evento;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.EscalaoRepository;
import pt.belavida.api.repository.EventoRepository;
import pt.belavida.api.repository.QuotaRepository;
import pt.belavida.api.model.Quota;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class AtletaService {

    private final AtletaRepository atletaRepository;
    private final QuotaRepository quotaRepository;
    private final EscalaoRepository escalaoRepository;
    private final EventoRepository eventoRepository;
    private final EmailService emailService;

    public AtletaService(AtletaRepository atletaRepository,
                         QuotaRepository quotaRepository,
                         EscalaoRepository escalaoRepository,
                         EventoRepository eventoRepository,
                         EmailService emailService) {
        this.atletaRepository = atletaRepository;
        this.quotaRepository = quotaRepository;
        this.escalaoRepository = escalaoRepository;
        this.eventoRepository = eventoRepository;
        this.emailService = emailService;
    }

    public List<Atleta> listarAtivos() {
        return atletaRepository.findByAtivo(true);
    }

    public List<Atleta> listarInativos() {
        return atletaRepository.findByAtivo(false);
    }

    public List<Atleta> listarAtivosPorEvento(UUID eventoId) {
        Evento evento = eventoRepository.findById(eventoId)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
        return atletaRepository.findByAtivoAndEscalao(true, evento.getEscalao());
    }

    @Transactional
    public Atleta registar(Atleta atleta) {
        if (atletaRepository.existsByNif(atleta.getNif())) {
            throw new IllegalArgumentException("Já existe um atleta com este NIF.");
        }
        if (atletaRepository.existsByCc(atleta.getCc())) {
            throw new IllegalArgumentException("Já existe um atleta com este CC.");
        }
        if (atleta.getEscalao() == null || atleta.getEscalao().getId() == null) {
            throw new IllegalArgumentException("Escalão é obrigatório.");
        }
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
        quotaRepository.save(quota);

        // Enviar e-mail de boas-vindas ao atleta
        emailService.enviarBoasVindas(novoAtleta.getEmail(), novoAtleta.getNome());

        return novoAtleta;
    }

    @Transactional
    public Atleta atualizar(UUID id, Atleta dadosNovos) {
        Atleta atleta = atletaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

        atleta.setNome(dadosNovos.getNome());
        atleta.setDataNascimento(dadosNovos.getDataNascimento());
        atleta.setEmail(dadosNovos.getEmail());
        atleta.setContactoEmergencia(dadosNovos.getContactoEmergencia());
        atleta.setDadosMedicos(dadosNovos.getDadosMedicos());

        if (dadosNovos.getEscalao() != null && dadosNovos.getEscalao().getId() != null) {
            Escalao escalao = escalaoRepository.findById(dadosNovos.getEscalao().getId())
                .orElseThrow(() -> new IllegalArgumentException("Escalão não encontrado."));
            atleta.setEscalao(escalao);
        }

        return atletaRepository.save(atleta);
    }

    public Atleta buscarPorId(UUID id) {
        return atletaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
    }

    @Transactional
    public void desativar(UUID id) {
        Atleta atleta = atletaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        atleta.setAtivo(false);
        atletaRepository.save(atleta);
    }
}
