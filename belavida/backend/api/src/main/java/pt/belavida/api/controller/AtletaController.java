package pt.belavida.api.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.service.AtletaService;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/atletas")
@CrossOrigin(origins = "http://localhost:5173")
public class AtletaController {

    private final AtletaService atletaService;

    public AtletaController(AtletaService atletaService) {
        this.atletaService = atletaService;
    }

    // GET /api/atletas → lista atletas ativos
    @GetMapping
    public ResponseEntity<List<Atleta>> listarAtivos() {
        return ResponseEntity.ok(atletaService.listarAtivos());
    }

    // GET /api/atletas/inativos → lista atletas inativos
    @GetMapping("/inativos")
    public ResponseEntity<List<Atleta>> listarInativos() {
        return ResponseEntity.ok(atletaService.listarInativos());
    }

    // GET /api/atletas/por-evento/{eventoId} → lista atletas ativos do escalão do evento
    @GetMapping("/por-evento/{eventoId}")
    public ResponseEntity<?> listarPorEvento(@PathVariable UUID eventoId) {
        try {
            return ResponseEntity.ok(atletaService.listarAtivosPorEvento(eventoId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/atletas → registar novo atleta
    @PostMapping
    public ResponseEntity<?> registar(@Valid @RequestBody Atleta atleta) {
        try {
            Atleta novo = atletaService.registar(atleta);
            return ResponseEntity.status(HttpStatus.CREATED).body(novo);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // PUT /api/atletas/{id} → atualizar atleta
    @PutMapping("/{id}")
    public ResponseEntity<?> atualizar(@PathVariable UUID id, @Valid @RequestBody Atleta atleta) {
        try {
            Atleta atualizado = atletaService.atualizar(id, atleta);
            return ResponseEntity.ok(atualizado);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // DELETE /api/atletas/{id} → desativar atleta (soft delete)
    @DeleteMapping("/{id}")
    public ResponseEntity<?> desativar(@PathVariable UUID id) {
        try {
            atletaService.desativar(id);
            return ResponseEntity.ok("Atleta desativado com sucesso.");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // GET /api/atletas/{id} → buscar atleta por ID
    @GetMapping("/{id}")
    public ResponseEntity<?> buscarPorId(@PathVariable UUID id) {
        try {
            return ResponseEntity.ok(atletaService.buscarPorId(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }
}
