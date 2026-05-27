package pt.belavida.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.service.PresencaService;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/eventos")
@CrossOrigin(origins = "http://localhost:5173")
public class PresencaController {

    private final PresencaService presencaService;

    public PresencaController(PresencaService presencaService) {
        this.presencaService = presencaService;
    }

    // GET /api/eventos/{id}/presencas → listar presenças de um evento
    @GetMapping("/{id}/presencas")
    public ResponseEntity<?> listarPorEvento(@PathVariable UUID id) {
        try {
            return ResponseEntity.ok(presencaService.listarPorEvento(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/eventos/{id}/presencas → registar presenças em lote
    @PostMapping("/{id}/presencas")
    public ResponseEntity<?> registarEmLote(@PathVariable UUID id,
                                             @RequestBody List<Map<String, String>> registos) {
        try {
            presencaService.registarEmLote(id, registos);
            return ResponseEntity.ok("Presenças registadas com sucesso.");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // GET /api/atletas/{id}/assiduidade → percentagem de assiduidade
    @GetMapping("/atletas/{id}/assiduidade")
    public ResponseEntity<?> calcularAssiduidade(@PathVariable UUID id) {
        try {
            double percentagem = presencaService.calcularAssiduidade(id);
            return ResponseEntity.ok(Map.of("atletaId", id, "assiduidade", percentagem));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}