package pt.belavida.api.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Evento;
import pt.belavida.api.service.EventoService;
import java.util.List;
import java.util.UUID;


@RestController
@RequestMapping("/api/eventos")
@CrossOrigin(origins = "http://localhost:5173")
public class EventoController {

    private final EventoService eventoService;

    public EventoController(EventoService eventoService) {
        this.eventoService = eventoService;
    }

    // GET /api/eventos → lista todos os eventos
    @GetMapping
    public ResponseEntity<List<Evento>> listarTodos() {
        return ResponseEntity.ok(eventoService.listarTodos());
    }

    // GET /api/eventos/proximos → lista eventos futuros
    @GetMapping("/proximos")
    public ResponseEntity<List<Evento>> listarProximos() {
        return ResponseEntity.ok(eventoService.listarProximos());
    }

    // GET /api/eventos/{id} → buscar evento por ID
    @GetMapping("/{id}")
    public ResponseEntity<?> buscarPorId(@PathVariable UUID id) {
        try {
            return ResponseEntity.ok(eventoService.buscarPorId(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/eventos → criar novo evento
    @PostMapping
    public ResponseEntity<?> criar(@Valid @RequestBody Evento evento) {
        try {
            Evento novo = eventoService.criar(evento);
            return ResponseEntity.status(HttpStatus.CREATED).body(novo);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // PUT /api/eventos/{id} → atualizar evento
    @PutMapping("/{id}")
    public ResponseEntity<?> atualizar(@PathVariable UUID id, @Valid @RequestBody Evento evento) {
        try {
            Evento atualizado = eventoService.atualizar(id, evento);
            return ResponseEntity.ok(atualizado);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // DELETE /api/eventos/{id} → cancelar evento
    @DeleteMapping("/{id}")
    public ResponseEntity<?> cancelar(@PathVariable UUID id) {
        try {
            eventoService.cancelar(id);
            return ResponseEntity.ok("Evento cancelado com sucesso.");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

}