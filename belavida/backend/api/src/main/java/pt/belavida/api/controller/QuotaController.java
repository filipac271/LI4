package pt.belavida.api.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.model.Quota;
import pt.belavida.api.service.QuotaService;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/quotas")
@CrossOrigin(origins = "http://localhost:5173")
public class QuotaController {

    private final QuotaService quotaService;

    public QuotaController(QuotaService quotaService) {
        this.quotaService = quotaService;
    }

    // GET /api/quotas/pendentes → lista quotas pendentes
    @GetMapping("/pendentes")
    public ResponseEntity<List<Quota>> listarPendentes() {
        return ResponseEntity.ok(quotaService.listarPendentes());
    }

    // GET /api/quotas/atleta/{id} → histórico de quotas de um atleta
    @GetMapping("/atleta/{atletaId}")
    public ResponseEntity<?> listarPorAtleta(@PathVariable UUID atletaId) {
        try {
            return ResponseEntity.ok(quotaService.listarPorAtleta(atletaId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/quotas → criar nova quota
    @PostMapping
    public ResponseEntity<?> criar(@RequestBody Map<String, Object> body) {
        try {
            String atletaIdStr = (String) body.get("atletaId");
            String periodo = (String) body.get("periodo");
            if (atletaIdStr == null || periodo == null) {
                return ResponseEntity.badRequest().body("atletaId e periodo são obrigatórios.");
            }
            UUID atletaId = UUID.fromString(atletaIdStr);
            Double valor = body.get("valor") != null ? ((Number) body.get("valor")).doubleValue() : null;

            Quota nova = quotaService.criar(atletaId, periodo, valor);
            return ResponseEntity.status(HttpStatus.CREATED).body(nova);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/quotas/pagar → marcar quota como paga
    @PostMapping("/pagar")
    public ResponseEntity<?> marcarPaga(@RequestBody Map<String, String> body) {
        try {
            String idStr = body.get("idQuota");
            if (idStr == null) {
                return ResponseEntity.badRequest().body("idQuota é obrigatório.");
            }
            UUID id = UUID.fromString(idStr);
            Quota paga = quotaService.marcarPaga(id);
            return ResponseEntity.ok(paga);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // POST /api/quotas/{id}/notificar → registar envio de notificação
    @PostMapping("/{id}/notificar")
    public ResponseEntity<?> notificar(@PathVariable UUID id) {
        try {
            Quota quota = quotaService.registarNotificacao(id);
            return ResponseEntity.ok(quota);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // GET /api/relatorio/mensal/{periodo} → gerar relatório mensal em PDF
    @GetMapping("/relatorio/mensal/{periodo}")
    public ResponseEntity<?> gerarRelatorioMensal(@PathVariable String periodo) {
        if (!periodo.matches("\\d{4}-\\d{2}")) {
            return ResponseEntity.badRequest().body("Período inválido. Use o formato AAAA-MM.");
        }
        try {
            byte[] pdf = quotaService.gerarRelatorioMensal(periodo);
            return ResponseEntity.ok()
                .header("Content-Type", "application/pdf")
                .header("Content-Disposition", "attachment; filename=Relatorio_" + periodo + ".pdf")
                .body(pdf);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // GET /api/quotas → lista todas as quotas
    @GetMapping
    public ResponseEntity<List<Quota>> listarTodas() {
        return ResponseEntity.ok(quotaService.listarTodas());
    }

    // GET /api/relatorio/performance → gerar relatório de performance em PDF
    @GetMapping("/relatorio/performance")
    public ResponseEntity<?> gerarRelatorioPerformance() {
        try {
            byte[] pdf = quotaService.gerarRelatorioPerformance();
            return ResponseEntity.ok()
                .header("Content-Type", "application/pdf")
                .header("Content-Disposition", "attachment; filename=Relatorio_Performance.pdf")
                .body(pdf);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}