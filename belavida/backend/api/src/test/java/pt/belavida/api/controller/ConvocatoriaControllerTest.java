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
import pt.belavida.api.service.ConvocatoriaService;
import pt.belavida.api.service.EmailService;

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
@DisplayName("ConvocatoriaController — Testes de Integração")
class ConvocatoriaControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean ConvocatoriaService convocatoriaService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/eventos/{id}/convocatoria

    @Test
    @DisplayName("GET /api/eventos/{id}/convocatoria — sem autenticação devolve 401")
    void listarPorEvento_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/eventos/{id}/convocatoria", UUID.randomUUID()))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id}/convocatoria — TREINADOR devolve 200")
    void listarPorEvento_comTreinador_200() throws Exception {
        when(convocatoriaService.listarPorEvento(any())).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos/{id}/convocatoria", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/eventos/{id}/convocatoria — STAFF devolve 200")
    void listarPorEvento_comStaff_200() throws Exception {
        when(convocatoriaService.listarPorEvento(any())).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos/{id}/convocatoria", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id}/convocatoria — evento inexistente devolve 400")
    void listarPorEvento_eventoInexistente_400() throws Exception {
        when(convocatoriaService.listarPorEvento(any()))
            .thenThrow(new IllegalArgumentException("Evento não encontrado."));

        mockMvc.perform(get("/api/eventos/{id}/convocatoria", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/eventos/{id}/convocatoria

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/eventos/{id}/convocatoria — STAFF devolve 403")
    void registarEmLote_comStaff_403() throws Exception {
        mockMvc.perform(post("/api/eventos/{id}/convocatoria", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"atletaIds\":[]}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/convocatoria — TREINADOR com lista válida devolve 200")
    void registarEmLote_comTreinador_200() throws Exception {
        String atletaId = UUID.randomUUID().toString();

        mockMvc.perform(post("/api/eventos/{id}/convocatoria", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"atletaIds\":[\"" + atletaId + "\"]}"))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/convocatoria — mais de 14 atletas devolve 400")
    void registarEmLote_limiteExcedido_400() throws Exception {
        doThrow(new IllegalArgumentException("Uma convocatória não pode ter mais de 14 atletas."))
            .when(convocatoriaService).registarEmLote(any(), any());

        String atletaId = UUID.randomUUID().toString();
        mockMvc.perform(post("/api/eventos/{id}/convocatoria", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"atletaIds\":[\"" + atletaId + "\"]}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/eventos/{id}/notificar

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/eventos/{id}/notificar — STAFF devolve 403")
    void notificar_comStaff_403() throws Exception {
        mockMvc.perform(post("/api/eventos/{id}/notificar", UUID.randomUUID()))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/notificar — TREINADOR devolve 200")
    void notificar_comTreinador_200() throws Exception {
        mockMvc.perform(post("/api/eventos/{id}/notificar", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/notificar — evento inexistente devolve 400")
    void notificar_eventoInexistente_400() throws Exception {
        doThrow(new IllegalArgumentException("Evento não encontrado."))
            .when(convocatoriaService).marcarNotificado(any());

        mockMvc.perform(post("/api/eventos/{id}/notificar", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ GET /api/eventos/atletas/{id}/convocatorias

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/eventos/atletas/{id}/convocatorias — STAFF devolve 200")
    void listarPorAtleta_comStaff_200() throws Exception {
        when(convocatoriaService.listarPorAtleta(any())).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos/atletas/{id}/convocatorias", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/atletas/{id}/convocatorias — atleta inexistente devolve 400")
    void listarPorAtleta_atletaInexistente_400() throws Exception {
        when(convocatoriaService.listarPorAtleta(any()))
            .thenThrow(new IllegalArgumentException("Atleta não encontrado."));

        mockMvc.perform(get("/api/eventos/atletas/{id}/convocatorias", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }
}
