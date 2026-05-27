package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import pt.belavida.api.model.Escalao;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.repository.ConvocatoriaRepository;
import pt.belavida.api.repository.EscalaoRepository;
import pt.belavida.api.repository.EventoRepository;
import pt.belavida.api.repository.PresencaRepository;
import pt.belavida.api.repository.ResultadoRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class EventoService {

    private final EventoRepository eventoRepository;
    private final EscalaoRepository escalaoRepository;
    private final PresencaRepository presencaRepository;
    private final ConvocatoriaRepository convocatoriaRepository;
    private final ResultadoRepository resultadoRepository;

    public EventoService(EventoRepository eventoRepository,
                         EscalaoRepository escalaoRepository,
                         PresencaRepository presencaRepository,
                         ConvocatoriaRepository convocatoriaRepository,
                         ResultadoRepository resultadoRepository) {
        this.eventoRepository = eventoRepository;
        this.escalaoRepository = escalaoRepository;
        this.presencaRepository = presencaRepository;
        this.convocatoriaRepository = convocatoriaRepository;
        this.resultadoRepository = resultadoRepository;
    }

    public List<Evento> listarTodos() {
        return eventoRepository.findAllByOrderByDataAsc();
    }

    public List<Evento> listarProximos() {
        return eventoRepository.findByDataAfterOrderByDataAsc(LocalDate.now());
    }

    public List<Evento> listarPorTipo(TipoEvento tipo) {
        return eventoRepository.findByTipo(tipo);
    }

    @Transactional
    public Evento criar(Evento evento) {
        if (evento.getData().isBefore(LocalDate.now())) {
            throw new IllegalArgumentException("Não é possível criar um evento no passado.");
        }
        if (evento.getTipo() == null) {
            throw new IllegalArgumentException("Tipo de evento inválido. Use 'treino' ou 'jogo'.");
        }
        if (evento.getEscalao() == null || evento.getEscalao().getId() == null) {
            throw new IllegalArgumentException("Escalão é obrigatório.");
        }
        Escalao escalao = escalaoRepository.findById(evento.getEscalao().getId())
            .orElseThrow(() -> new IllegalArgumentException("Escalão não encontrado."));
        evento.setEscalao(escalao);
        evento.setCriadoEm(LocalDate.now());
        return eventoRepository.save(evento);
    }

    public Evento buscarPorId(UUID id) {
        return eventoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
    }

    @Transactional
    public Evento atualizar(UUID id, Evento dadosNovos) {
        Evento evento = eventoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

        evento.setData(dadosNovos.getData());
        evento.setHora(dadosNovos.getHora());
        evento.setLocal(dadosNovos.getLocal());
        evento.setAdversario(dadosNovos.getAdversario());

        if (dadosNovos.getEscalao() != null && dadosNovos.getEscalao().getId() != null) {
            Escalao escalao = escalaoRepository.findById(dadosNovos.getEscalao().getId())
                .orElseThrow(() -> new IllegalArgumentException("Escalão não encontrado."));
            evento.setEscalao(escalao);
        }

        return eventoRepository.save(evento);
    }

    @Transactional
    public void cancelar(UUID id) {
        Evento evento = eventoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

        if (presencaRepository.existsByEvento(evento)) {
            throw new IllegalArgumentException(
                "Não é possível cancelar um evento com presenças registadas.");
        }
        if (convocatoriaRepository.existsByEvento(evento)) {
            throw new IllegalArgumentException(
                "Não é possível cancelar um evento com convocatória registada.");
        }
        if (resultadoRepository.existsByEvento(evento)) {
            throw new IllegalArgumentException(
                "Não é possível cancelar um evento com resultado registado.");
        }

        eventoRepository.delete(evento);
    }
}
