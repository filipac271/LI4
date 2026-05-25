package pt.belavida.api.controller;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import pt.belavida.api.model.EstadoQuota;
import pt.belavida.api.model.Quota;
import pt.belavida.api.service.EmailService;
import pt.belavida.api.service.QuotaService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("QuotaController — Testes de Integração")
class QuotaControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean QuotaService quotaService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ RBAC: TREINADOR sem acesso

    @Test
    @DisplayName("GET /api/quotas/pendentes — sem autenticação devolve 401")
    void listarPendentes_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/quotas/pendentes"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/quotas/pendentes — TREINADOR devolve 403")
    void listarPendentes_comTreinador_403() throws Exception {
        mockMvc.perform(get("/api/quotas/pendentes"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/quotas — TREINADOR devolve 403")
    void criar_comTreinador_403() throws Exception {
        mockMvc.perform(post("/api/quotas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"atletaId\":\"" + UUID.randomUUID() + "\",\"periodo\":\"2026-04\"}"))
            .andExpect(status().isForbidden());
    }

    // ------------------------------------------------------------------ GET /api/quotas/pendentes

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/quotas/pendentes — STAFF devolve 200 com lista")
    void listarPendentes_comStaff_200() throws Exception {
        Quota q = new Quota(); q.setEstado(EstadoQuota.pendente); q.setValor(pt.belavida.api.BusinessConstants.QUOTA_VALOR_PADRAO);
        when(quotaService.listarPendentes()).thenReturn(List.of(q));

        mockMvc.perform(get("/api/quotas/pendentes"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].estado").value("pendente"));
    }

    // ------------------------------------------------------------------ GET /api/quotas

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/quotas — STAFF devolve 200")
    void listarTodas_comStaff_200() throws Exception {
        when(quotaService.listarTodas()).thenReturn(List.of());
        mockMvc.perform(get("/api/quotas"))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ GET /api/quotas/atleta/{id}

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/quotas/atleta/{id} — STAFF devolve 200 com histórico")
    void listarPorAtleta_comStaff_200() throws Exception {
        Quota q = new Quota(); q.setEstado(EstadoQuota.paga);
        when(quotaService.listarPorAtleta(any())).thenReturn(List.of(q));

        mockMvc.perform(get("/api/quotas/atleta/{id}", UUID.randomUUID()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].estado").value("paga"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/quotas/atleta/{id} — atleta inexistente devolve 400")
    void listarPorAtleta_atletaInexistente_400() throws Exception {
        when(quotaService.listarPorAtleta(any()))
            .thenThrow(new IllegalArgumentException("Atleta não encontrado."));

        mockMvc.perform(get("/api/quotas/atleta/{id}", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/quotas

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/quotas — STAFF cria quota e devolve 201")
    void criar_comStaff_201() throws Exception {
        Quota nova = new Quota(); nova.setEstado(EstadoQuota.pendente); nova.setValor(25.0);
        when(quotaService.criar(any(), any(), any())).thenReturn(nova);

        mockMvc.perform(post("/api/quotas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"atletaId\":\"" + UUID.randomUUID() + "\",\"periodo\":\"2026-05\",\"valor\":25.0}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.estado").value("pendente"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/quotas — quota duplicada devolve 400")
    void criar_duplicada_400() throws Exception {
        when(quotaService.criar(any(), any(), any()))
            .thenThrow(new IllegalArgumentException("Já existe uma quota para este atleta neste período."));

        mockMvc.perform(post("/api/quotas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"atletaId\":\"" + UUID.randomUUID() + "\",\"periodo\":\"2026-04\"}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/quotas/pagar

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/quotas/pagar — STAFF marca quota como paga e devolve 200")
    void marcarPaga_comStaff_200() throws Exception {
        Quota paga = new Quota(); paga.setEstado(EstadoQuota.paga);
        when(quotaService.marcarPaga(any())).thenReturn(paga);

        mockMvc.perform(post("/api/quotas/pagar")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"idQuota\":\"" + UUID.randomUUID() + "\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.estado").value("paga"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/quotas/pagar — quota já paga devolve 400")
    void marcarPaga_jaEstaPaga_400() throws Exception {
        when(quotaService.marcarPaga(any()))
            .thenThrow(new IllegalArgumentException("Esta quota já se encontra paga."));

        mockMvc.perform(post("/api/quotas/pagar")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"idQuota\":\"" + UUID.randomUUID() + "\"}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/quotas/{id}/notificar

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/quotas/{id}/notificar — STAFF devolve 200")
    void notificar_comStaff_200() throws Exception {
        Quota q = new Quota(); q.setEstado(EstadoQuota.pendente);
        when(quotaService.registarNotificacao(any())).thenReturn(q);

        mockMvc.perform(post("/api/quotas/{id}/notificar", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ GET /api/quotas/relatorio/mensal/{periodo}

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/quotas/relatorio/mensal/{periodo} — STAFF devolve PDF")
    void relatorioMensal_comStaff_200() throws Exception {
        when(quotaService.gerarRelatorioMensal(any())).thenReturn(new byte[]{1, 2, 3});

        mockMvc.perform(get("/api/quotas/relatorio/mensal/{periodo}", "2026-04"))
            .andExpect(status().isOk())
            .andExpect(header().string("Content-Type", "application/pdf"));
    }
}
