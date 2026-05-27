package pt.belavida.api.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.service.UtilizadorService;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/utilizadores")
@CrossOrigin(origins = "http://localhost:5173")
public class UtilizadorController {

    private final UtilizadorService utilizadorService;

    public UtilizadorController(UtilizadorService utilizadorService) {
        this.utilizadorService = utilizadorService;
    }

    @GetMapping
    public ResponseEntity<List<Utilizador>> listar() {
        return ResponseEntity.ok(utilizadorService.listar());
    }

    @PostMapping
    public ResponseEntity<?> criar(@RequestBody Map<String, String> body) {
        try {
            Utilizador novo = utilizadorService.criar(
                body.get("nome"),
                body.get("email"),
                body.get("password"),
                body.get("perfil")
            );
            return ResponseEntity.status(HttpStatus.CREATED).body(novo);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/{id}/desativar")
    public ResponseEntity<?> desativar(@PathVariable UUID id) {
        try {
            utilizadorService.desativar(id);
            return ResponseEntity.ok("Utilizador desativado.");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}
