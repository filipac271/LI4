package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import pt.belavida.api.model.Evento;
import pt.belavida.api.repository.EventoRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class EventoService {

    private final EventoRepository eventoRepository;

    public EventoService(EventoRepository eventoRepository) {
        this.eventoRepository = eventoRepository;
    }

    // Listar todos os eventos ordenados por data
    public List<Evento> listarTodos() {
        return eventoRepository.findAllByOrderByDataAsc();
    }

    // Listar próximos eventos (futuros)
    public List<Evento> listarProximos() {
        return eventoRepository.findByDataAfterOrderByDataAsc(LocalDate.now());
    }

    // Listar eventos por tipo
    public List<Evento> listarPorTipo(String tipo) {
        return eventoRepository.findByTipo(tipo);
    }

    // Criar novo evento
    public Evento criar(Evento evento) {
        if (evento.getData().isBefore(LocalDate.now())) {
            throw new IllegalArgumentException("Não é possível criar um evento no passado.");
        }
        if (!evento.getTipo().equals("treino") && !evento.getTipo().equals("jogo")) {
            throw new IllegalArgumentException("Tipo de evento inválido. Use 'treino' ou 'jogo'.");
        }
        evento.setCriadoEm(LocalDate.now());
        return eventoRepository.save(evento);
    }

    // Buscar evento por ID
    public Evento buscarPorId(UUID id) {
        return eventoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
    }

    // Atualizar evento
    public Evento atualizar(UUID id, Evento dadosNovos) {
        Evento evento = eventoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

        evento.setData(dadosNovos.getData());
        evento.setHora(dadosNovos.getHora());
        evento.setLocal(dadosNovos.getLocal());
        evento.setAdversario(dadosNovos.getAdversario());
        evento.setResultado(dadosNovos.getResultado());

        return eventoRepository.save(evento);
    }

    // Cancelar evento
    public void cancelar(UUID id) {
        Evento evento = eventoRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
        eventoRepository.delete(evento);
    }
}