package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import pt.belavida.api.model.Escalao;
import pt.belavida.api.repository.EscalaoRepository;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class EscalaoService {

    private final EscalaoRepository escalaoRepository;

    public EscalaoService(EscalaoRepository escalaoRepository) {
        this.escalaoRepository = escalaoRepository;
    }

    public List<Escalao> listarAtivos() {
        return escalaoRepository.findByAtivo(true);
    }

    public Escalao criar(Escalao escalao) {
        escalao.setAtivo(true);
        escalao.setCriadoEm(OffsetDateTime.now());
        return escalaoRepository.save(escalao);
    }

    public Escalao editar(UUID id, Escalao dadosNovos) {
        Escalao escalao = escalaoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Escalão não encontrado."));
        escalao.setNome(dadosNovos.getNome());
        escalao.setDescricao(dadosNovos.getDescricao());
        if (dadosNovos.getAtivo() != null) escalao.setAtivo(dadosNovos.getAtivo());
        return escalaoRepository.save(escalao);
    }
}
