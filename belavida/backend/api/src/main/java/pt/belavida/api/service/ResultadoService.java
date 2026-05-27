package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.Resultado;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.model.SetJogo;
import pt.belavida.api.repository.EventoRepository;
import pt.belavida.api.repository.ResultadoRepository;
import pt.belavida.api.repository.SetJogoRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class ResultadoService {

    private final ResultadoRepository resultadoRepository;
    private final SetJogoRepository setJogoRepository;
    private final EventoRepository eventoRepository;

    public ResultadoService(ResultadoRepository resultadoRepository,
                             SetJogoRepository setJogoRepository,
                             EventoRepository eventoRepository) {
        this.resultadoRepository = resultadoRepository;
        this.setJogoRepository = setJogoRepository;
        this.eventoRepository = eventoRepository;
    }

    @Transactional(readOnly = true)
    public Resultado buscarPorEvento(UUID eventoId) {
      Evento evento = eventoRepository.findById(eventoId)
          .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
  
      return resultadoRepository.findByEvento(evento).map(r -> {
          List<SetJogo> sets = setJogoRepository.findByResultadoOrderByNumeroSetAsc(r);
          r.setSets(sets);
          return r;
      }).orElse(null);
  }

    @Transactional
    public Resultado gravarResultado(UUID eventoId, int setsBelavida, int setsAdversario,
              List<Map<String, Integer>> sets) {
        Evento evento = eventoRepository.findById(eventoId)
        .orElseThrow(() -> new IllegalArgumentException("Evento não encontrado."));
              
        if (evento.getTipo() != TipoEvento.jogo) {
        throw new IllegalArgumentException("Só é possível registar resultados em jogos.");
        }

        Resultado resultado = resultadoRepository.findByEvento(evento)
        .orElse(new Resultado());

        resultado.setEvento(evento);
        resultado.setSetsBelavida(setsBelavida);
        resultado.setSetsAdversario(setsAdversario);
        resultado.setCriadoEm(LocalDate.now());

        Resultado resultadoGravado = resultadoRepository.save(resultado);

        // Apagar sets antigos e criar novos
        List<SetJogo> setsAntigos = setJogoRepository.findByResultadoOrderByNumeroSetAsc(resultadoGravado);
        setJogoRepository.deleteAll(setsAntigos);

        List<SetJogo> novosSets = new java.util.ArrayList<>();
        for (int i = 0; i < sets.size(); i++) {
            Map<String, Integer> setData = sets.get(i);
            SetJogo setJogo = new SetJogo();
            setJogo.setResultado(resultadoGravado);
            setJogo.setNumeroSet(i + 1);
            setJogo.setPontosBelavida(setData.get("belavida"));
            setJogo.setPontosAdversario(setData.get("adversario"));
            novosSets.add(setJogo);
        }
        novosSets = setJogoRepository.saveAll(novosSets);

        // Carregar os sets no resultado antes de devolver
        resultadoGravado.setSets(novosSets);
        return resultadoGravado;
        }
}