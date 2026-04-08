package pt.belavida.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.repository.UtilizadorRepository;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/utilizadores")
@CrossOrigin(origins = "http://localhost:5173")
public class UtilizadorController {

    private final UtilizadorRepository utilizadorRepository;

    public UtilizadorController(UtilizadorRepository utilizadorRepository) {
        this.utilizadorRepository = utilizadorRepository;
    }

    // GET /api/utilizadores → lista todos os utilizadores
    @GetMapping
    public ResponseEntity<List<Utilizador>> listar() {
        return ResponseEntity.ok(utilizadorRepository.findAll());
    }

    // PUT /api/utilizadores/{id}/desativar → desativar utilizador
    @PutMapping("/{id}/desativar")
    public ResponseEntity<?> desativar(@PathVariable UUID id) {
        return utilizadorRepository.findById(id).map(u -> {
            u.setAtivo(false);
            utilizadorRepository.save(u);
            return ResponseEntity.ok("Utilizador desativado.");
        }).orElse(ResponseEntity.badRequest().body("Utilizador não encontrado."));
    }
}