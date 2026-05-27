package pt.belavida.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.service.ConvocatoriaService;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/eventos")
@CrossOrigin(origins = "http://localhost:5173")
public class ConvocatoriaController {

    private final ConvocatoriaService convocatoriaService;

    public ConvocatoriaController(ConvocatoriaService convocatoriaService) {
        this.convocatoriaService = convocatoriaService;
    }

    // GET /api/eventos/{id}/convocatoria → listar convocados de um jogo
    @GetMapping("/{id}/convocatoria")
    public ResponseEntity<?> listarPorEvento(@PathVariable UUID id) {
        try {
            return ResponseEntity.ok(convocatoriaService.listarPorEvento(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/eventos/{id}/convocatoria → registar convocatória em lote
    @PostMapping("/{id}/convocatoria")
    public ResponseEntity<?> registarEmLote(@PathVariable UUID id,
                                             @RequestBody Map<String, List<String>> body) {
        try {
            List<String> ids = body.get("atletaIds");
            if (ids == null || ids.isEmpty()) {
                return ResponseEntity.badRequest().body("Lista de atletas é obrigatória.");
            }
            List<UUID> atletaIds = ids.stream().map(UUID::fromString).toList();
            convocatoriaService.registarEmLote(id, atletaIds);
            return ResponseEntity.ok("Convocatória registada com sucesso.");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/eventos/{id}/notificar → notificar convocados por e-mail
    @PostMapping("/{id}/notificar")
    public ResponseEntity<?> notificar(@PathVariable UUID id) {
        try {
            convocatoriaService.marcarNotificado(id);
            return ResponseEntity.ok("Convocados notificados com sucesso.");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // GET /api/atletas/{id}/convocatorias → convocatórias de um atleta
    @GetMapping("/atletas/{id}/convocatorias")
    public ResponseEntity<?> listarPorAtleta(@PathVariable UUID id) {
        try {
            return ResponseEntity.ok(convocatoriaService.listarPorAtleta(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}