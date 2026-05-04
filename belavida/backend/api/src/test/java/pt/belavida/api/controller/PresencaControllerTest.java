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
import pt.belavida.api.service.EmailService;
import pt.belavida.api.service.PresencaService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("PresencaController — Testes de Integração")
class PresencaControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean PresencaService presencaService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/eventos/{id}/presencas

    @Test
    @DisplayName("GET /api/eventos/{id}/presencas — sem autenticação devolve 401")
    void listarPorEvento_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/eventos/{id}/presencas", UUID.randomUUID()))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/eventos/{id}/presencas — STAFF devolve 200")
    void listarPorEvento_comStaff_200() throws Exception {
        when(presencaService.listarPorEvento(any())).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos/{id}/presencas", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id}/presencas — TREINADOR devolve 200")
    void listarPorEvento_comTreinador_200() throws Exception {
        when(presencaService.listarPorEvento(any())).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos/{id}/presencas", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id}/presencas — evento inexistente devolve 400")
    void listarPorEvento_eventoInexistente_400() throws Exception {
        when(presencaService.listarPorEvento(any()))
            .thenThrow(new IllegalArgumentException("Evento não encontrado."));

        mockMvc.perform(get("/api/eventos/{id}/presencas", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/eventos/{id}/presencas

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/eventos/{id}/presencas — STAFF devolve 403")
    void registarEmLote_comStaff_403() throws Exception {
        mockMvc.perform(post("/api/eventos/{id}/presencas", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("[]"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/presencas — TREINADOR devolve 200")
    void registarEmLote_comTreinador_200() throws Exception {
        String atletaId = UUID.randomUUID().toString();
        mockMvc.perform(post("/api/eventos/{id}/presencas", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("[{\"atletaId\":\"" + atletaId + "\",\"estado\":\"presente\"}]"))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/presencas — evento futuro devolve 400")
    void registarEmLote_eventoFuturo_400() throws Exception {
        doThrow(new IllegalArgumentException("Não é possível registar presenças de um evento futuro."))
            .when(presencaService).registarEmLote(any(), any());

        String atletaId = UUID.randomUUID().toString();
        mockMvc.perform(post("/api/eventos/{id}/presencas", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("[{\"atletaId\":\"" + atletaId + "\",\"estado\":\"presente\"}]"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ GET /api/eventos/atletas/{id}/assiduidade

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/atletas/{id}/assiduidade — TREINADOR devolve 200 com percentagem")
    void calcularAssiduidade_comTreinador_200() throws Exception {
        when(presencaService.calcularAssiduidade(any())).thenReturn(85.0);

        mockMvc.perform(get("/api/eventos/atletas/{id}/assiduidade", UUID.randomUUID()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.assiduidade").value(85.0));
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/atletas/{id}/assiduidade — atleta inexistente devolve 400")
    void calcularAssiduidade_atletaInexistente_400() throws Exception {
        when(presencaService.calcularAssiduidade(any()))
            .thenThrow(new IllegalArgumentException("Atleta não encontrado."));

        mockMvc.perform(get("/api/eventos/atletas/{id}/assiduidade", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }
}
