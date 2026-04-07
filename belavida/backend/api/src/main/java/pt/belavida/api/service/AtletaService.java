package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.QuotaRepository;
import pt.belavida.api.model.Quota;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class AtletaService {

    private final AtletaRepository atletaRepository;
    private final QuotaRepository quotaRepository;

    public AtletaService(AtletaRepository atletaRepository, QuotaRepository quotaRepository) {
        this.atletaRepository = atletaRepository;
        this.quotaRepository = quotaRepository;
    }

    public List<Atleta> listarAtivos() {
        return atletaRepository.findByAtivo(true);
    }

    public List<Atleta> listarInativos() {
        return atletaRepository.findByAtivo(false);
    }

    public Atleta registar(Atleta atleta) {
        if (atletaRepository.existsByNif(atleta.getNif())) {
            throw new IllegalArgumentException("Já existe um atleta com este NIF.");
        }
        if (atletaRepository.existsByCc(atleta.getCc())) {
            throw new IllegalArgumentException("Já existe um atleta com este CC.");
        }
        atleta.setAtivo(true);
        atleta.setCriadoEm(LocalDate.now());
        Atleta novoAtleta = atletaRepository.save(atleta);

        // Criar quota do mês atual automaticamente
        String periodo = LocalDate.now().getYear() + "-" +
                        String.format("%02d", LocalDate.now().getMonthValue());
        Quota quota = new Quota();
        quota.setAtleta(novoAtleta);
        quota.setPeriodo(periodo);
        quota.setValor(20.0);
        quota.setEstado("pendente");
        quota.setCriadoEm(LocalDate.now());
        quotaRepository.save(quota);

        return novoAtleta;
    }

    public Atleta atualizar(UUID id, Atleta dadosNovos) {
        Atleta atleta = atletaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

        atleta.setNome(dadosNovos.getNome());
        atleta.setDataNascimento(dadosNovos.getDataNascimento());
        atleta.setEmail(dadosNovos.getEmail());
        atleta.setContactoEmergencia(dadosNovos.getContactoEmergencia());
        atleta.setDadosMedicos(dadosNovos.getDadosMedicos());

        return atletaRepository.save(atleta);
    }

    public Atleta buscarPorId(UUID id) {
        return atletaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
    }

    public void desativar(UUID id) {
        Atleta atleta = atletaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        atleta.setAtivo(false);
        atletaRepository.save(atleta);
    }
}