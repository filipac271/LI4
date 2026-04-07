package pt.belavida.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import pt.belavida.api.service.QuotaScheduler;

@RestController
@RequestMapping("/api/quotas")
@CrossOrigin(origins = "http://localhost:5173")
public class QuotaSchedulerController {

    private final QuotaScheduler quotaScheduler;

    public QuotaSchedulerController(QuotaScheduler quotaScheduler) {
        this.quotaScheduler = quotaScheduler;
    }

    // POST /api/quotas/gerar → gerar quotas do mês atual manualmente
    @PostMapping("/gerar")
    public ResponseEntity<?> gerarQuotasMesAtual() {
        quotaScheduler.gerarQuotasMesAtual();
        return ResponseEntity.ok("Quotas do mês atual geradas com sucesso.");
    }
}