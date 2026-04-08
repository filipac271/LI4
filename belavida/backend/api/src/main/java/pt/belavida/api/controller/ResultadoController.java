package pt.belavida.api.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Resultado;
import pt.belavida.api.service.ResultadoService;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/eventos")
@CrossOrigin(origins = "http://localhost:5173")
public class ResultadoController {

    private final ResultadoService resultadoService;

    public ResultadoController(ResultadoService resultadoService) {
        this.resultadoService = resultadoService;
    }

    // GET /api/eventos/{id}/resultado → buscar resultado de um jogo
    @GetMapping("/{id}/resultado")
    public ResponseEntity<?> buscarResultado(@PathVariable UUID id) {
        try {
            Resultado resultado = resultadoService.buscarPorEvento(id);
            if (resultado == null) {
                return ResponseEntity.noContent().build();
            }
            return ResponseEntity.ok(resultado);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/eventos/{id}/resultado → gravar resultado
    @PostMapping("/{id}/resultado")
    public ResponseEntity<?> gravarResultado(@PathVariable UUID id,
                                              @RequestBody Map<String, Object> body) {
        try {
            int setsBelavida = (Integer) body.get("setsBelavida");
            int setsAdversario = (Integer) body.get("setsAdversario");
            List<Map<String, Integer>> sets = (List<Map<String, Integer>>) body.get("sets");

            Resultado resultado = resultadoService.gravarResultado(id, setsBelavida, setsAdversario, sets);
            return ResponseEntity.status(HttpStatus.CREATED).body(resultado);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}