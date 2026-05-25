package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import pt.belavida.api.BusinessConstants;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.model.Convocatoria;
import pt.belavida.api.model.Evento;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.ConvocatoriaRepository;
import pt.belavida.api.repository.EventoRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class ConvocatoriaService {

    private final ConvocatoriaRepository convocatoriaRepository;
    private final EventoRepository eventoRepository;
    private final AtletaRepository atletaRepository;
    private final EmailService emailService;

    public ConvocatoriaService(ConvocatoriaRepository convocatoriaRepository,
                                EventoRepository eventoRepository,
                                AtletaRepository atletaRepository,
                                EmailService emailService) {
        this.convocatoriaRepository = convocatoriaRepository;
        this.eventoRepository = eventoRepository;
        this.atletaRepository = atletaRepository;
        this.emailService = emailService;
    }

    public List<Convocatoria> listarPorEvento(UUID eventoId) {
        Evento evento = eventoRepository.findById(eventoId)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
        return convocatoriaRepository.findByEvento(evento);
    }

    public List<Convocatoria> listarPorAtleta(UUID atletaId) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        return convocatoriaRepository.findByAtleta(atleta);
    }

    @Transactional
    public void registarEmLote(UUID eventoId, List<UUID> atletaIds) {
        Evento evento = eventoRepository.findById(eventoId)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

        if (evento.getTipo() != TipoEvento.jogo) {
            throw new IllegalArgumentException("Só é possível criar convocatórias para jogos oficiais.");
        }

        if (atletaIds.size() > BusinessConstants.CONVOCATORIA_MAX_ATLETAS) {
            throw new IllegalArgumentException("Não é possível convocar mais de " + BusinessConstants.CONVOCATORIA_MAX_ATLETAS + " atletas.");
        }

        List<Convocatoria> existentes = convocatoriaRepository.findByEvento(evento);
        convocatoriaRepository.deleteAll(existentes);

        List<Convocatoria> novas = new java.util.ArrayList<>();
        for (UUID atletaId : atletaIds) {
            Atleta atleta = atletaRepository.findById(atletaId)
                .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

            Convocatoria convocatoria = new Convocatoria();
            convocatoria.setEvento(evento);
            convocatoria.setAtleta(atleta);
            convocatoria.setNotificado(false);
            convocatoria.setCriadoEm(LocalDate.now());
            novas.add(convocatoria);
        }
        convocatoriaRepository.saveAll(novas);
    }

    @Transactional
    public void marcarNotificado(UUID eventoId) {
        Evento evento = eventoRepository.findById(eventoId)
            .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));

        List<Convocatoria> convocados = convocatoriaRepository.findByEvento(evento);

        for (Convocatoria c : convocados) {
            c.setNotificado(true);
            convocatoriaRepository.save(c);
        }

        for (Convocatoria c : convocados) {
            emailService.enviarConvocatoria(
                c.getAtleta().getEmail(),
                c.getAtleta().getNome(),
                evento.getData().toString(),
                evento.getHora().toString(),
                evento.getLocal()
            );
        }
    }
}