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
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.service.EmailService;
import pt.belavida.api.service.EventoService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("EventoController — Testes de Integração")
class EventoControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean EventoService eventoService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/eventos

    @Test
    @DisplayName("GET /api/eventos — sem autenticação devolve 401")
    void listarTodos_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/eventos"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/eventos — STAFF devolve 200")
    void listarTodos_comStaff_200() throws Exception {
        Evento e = new Evento(); e.setId(UUID.randomUUID()); e.setTipo(TipoEvento.treino);
        when(eventoService.listarTodos()).thenReturn(List.of(e));

        mockMvc.perform(get("/api/eventos"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].tipo").value("treino"));
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos — TREINADOR devolve 200")
    void listarTodos_comTreinador_200() throws Exception {
        when(eventoService.listarTodos()).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos"))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ GET /api/eventos/proximos

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/proximos — TREINADOR devolve 200")
    void listarProximos_comTreinador_200() throws Exception {
        when(eventoService.listarProximos()).thenReturn(List.of());
        mockMvc.perform(get("/api/eventos/proximos"))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ POST /api/eventos

    @Test
    @DisplayName("POST /api/eventos — sem autenticação devolve 401")
    void criar_semAuth_401() throws Exception {
        mockMvc.perform(post("/api/eventos")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{}"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/eventos — STAFF devolve 403 (apenas TREINADOR pode criar)")
    void criar_comStaff_403() throws Exception {
        mockMvc.perform(post("/api/eventos")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos — TREINADOR com dados válidos devolve 201")
    void criar_comTreinador_201() throws Exception {
        Evento novo = new Evento(); novo.setId(UUID.randomUUID()); novo.setTipo(TipoEvento.treino);
        when(eventoService.criar(any())).thenReturn(novo);

        mockMvc.perform(post("/api/eventos")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"tipo\":\"treino\",\"data\":\"2026-06-01\",\"hora\":\"18:00\",\"local\":\"Pavilhão A\"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.tipo").value("treino"));
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos — data no passado devolve 400")
    void criar_dataPassado_400() throws Exception {
        when(eventoService.criar(any()))
            .thenThrow(new IllegalArgumentException("Não é possível criar um evento no passado."));

        mockMvc.perform(post("/api/eventos")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"tipo\":\"treino\",\"data\":\"2020-01-01\",\"hora\":\"18:00\",\"local\":\"X\"}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ PUT /api/eventos/{id}

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("PUT /api/eventos/{id} — STAFF devolve 403 (apenas TREINADOR pode editar)")
    void atualizar_comStaff_403() throws Exception {
        mockMvc.perform(put("/api/eventos/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"local\":\"Novo Local\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("PUT /api/eventos/{id} — TREINADOR devolve 200")
    void atualizar_comTreinador_200() throws Exception {
        Evento atualizado = new Evento(); atualizado.setLocal("Novo Local");
        when(eventoService.atualizar(any(), any())).thenReturn(atualizado);

        mockMvc.perform(put("/api/eventos/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"tipo\":\"treino\",\"local\":\"Novo Local\",\"data\":\"2026-06-01\",\"hora\":\"18:00\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.local").value("Novo Local"));
    }

    // ------------------------------------------------------------------ DELETE /api/eventos/{id}

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("DELETE /api/eventos/{id} — STAFF devolve 403")
    void cancelar_comStaff_403() throws Exception {
        mockMvc.perform(delete("/api/eventos/{id}", UUID.randomUUID()))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("DELETE /api/eventos/{id} — TREINADOR devolve 200")
    void cancelar_comTreinador_200() throws Exception {
        mockMvc.perform(delete("/api/eventos/{id}", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("DELETE /api/eventos/{id} — evento inexistente devolve 400")
    void cancelar_inexistente_400() throws Exception {
        org.mockito.Mockito.doThrow(new IllegalArgumentException("Evento não encontrado."))
            .when(eventoService).cancelar(any());

        mockMvc.perform(delete("/api/eventos/{id}", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ GET /api/eventos/{id}

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id} — evento inexistente devolve 400")
    void buscarPorId_inexistente_400() throws Exception {
        when(eventoService.buscarPorId(any()))
            .thenThrow(new IllegalArgumentException("Evento não encontrado."));

        mockMvc.perform(get("/api/eventos/{id}", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }
}
