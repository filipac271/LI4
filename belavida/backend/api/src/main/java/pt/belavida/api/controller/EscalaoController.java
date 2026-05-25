package pt.belavida.api.controller;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Escalao;
import pt.belavida.api.service.EscalaoService;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/escaloes")
@CrossOrigin(origins = "http://localhost:5173")
public class EscalaoController {

    private final EscalaoService escalaoService;

    public EscalaoController(EscalaoService escalaoService) {
        this.escalaoService = escalaoService;
    }

    // GET /api/escaloes → lista escalões ativos
    @GetMapping
    public ResponseEntity<List<Escalao>> listarAtivos() {
        return ResponseEntity.ok(escalaoService.listarAtivos());
    }

    // POST /api/escaloes → criar novo escalão
    @PostMapping
    public ResponseEntity<?> criar(@Valid @RequestBody Escalao escalao) {
        try {
            return ResponseEntity.status(HttpStatus.CREATED).body(escalaoService.criar(escalao));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // PUT /api/escaloes/{id} → editar escalão existente
    @PutMapping("/{id}")
    public ResponseEntity<?> editar(@PathVariable UUID id, @Valid @RequestBody Escalao escalao) {
        try {
            return ResponseEntity.ok(escalaoService.editar(id, escalao));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}
