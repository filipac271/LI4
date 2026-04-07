package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.Presenca;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.EventoRepository;
import pt.belavida.api.repository.PresencaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class PresencaService {

    private final PresencaRepository presencaRepository;
    private final EventoRepository eventoRepository;
    private final AtletaRepository atletaRepository;

    public PresencaService(PresencaRepository presencaRepository,
                           EventoRepository eventoRepository,
                           AtletaRepository atletaRepository) {
        this.presencaRepository = presencaRepository;
        this.eventoRepository = eventoRepository;
        this.atletaRepository = atletaRepository;
    }

    // Listar presenças de um evento
    public List<Presenca> listarPorEvento(UUID eventoId) {
        Evento evento = eventoRepository.findById(eventoId)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
        return presencaRepository.findByEvento(evento);
    }

    // Listar presenças de um atleta
    public List<Presenca> listarPorAtleta(UUID atletaId) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        return presencaRepository.findByAtleta(atleta);
    }

    // Registar presenças em lote para um evento
    public void registarEmLote(UUID eventoId, List<Map<String, String>> registos) {
        Evento evento = eventoRepository.findById(eventoId)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

        if (evento.getData().isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("Não é possível registar presenças de um evento futuro.");
        }

        for (Map<String, String> registo : registos) {
            UUID atletaId = UUID.fromString(registo.get("atletaId"));
            String estado = registo.get("estado");
            String justificacao = registo.get("justificacao");

            Atleta atleta = atletaRepository.findById(atletaId)
                .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

            Presenca presenca;

            // Se já existe, atualiza; se não existe, cria
            if (presencaRepository.existsByEventoAndAtleta(evento, atleta)) {
                presenca = presencaRepository.findByEvento(evento)
                    .stream()
                    .filter(p -> p.getAtleta().getId().equals(atletaId))
                    .findFirst()
                    .orElseThrow();
            } else {
                presenca = new Presenca();
                presenca.setEvento(evento);
                presenca.setAtleta(atleta);
                presenca.setCriadoEm(LocalDate.now());
            }

            presenca.setEstado(estado);
            presenca.setJustificacao(justificacao);
            presencaRepository.save(presenca);
        }
    }

    // Calcular percentagem de assiduidade de um atleta
    public double calcularAssiduidade(UUID atletaId) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

        List<Presenca> todas = presencaRepository.findByAtleta(atleta);
        if (todas.isEmpty()) return 0.0;

        long presentes = todas.stream()
            .filter(p -> p.getEstado().equals("presente"))
            .count();

        return (double) presentes / todas.size() * 100;
    }
}