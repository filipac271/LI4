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
import pt.belavida.api.model.Resultado;
import pt.belavida.api.service.EmailService;
import pt.belavida.api.service.ResultadoService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("ResultadoController — Testes de Integração")
class ResultadoControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean ResultadoService resultadoService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/eventos/{id}/resultado

    @Test
    @DisplayName("GET /api/eventos/{id}/resultado — sem autenticação devolve 401")
    void buscarResultado_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/eventos/{id}/resultado", UUID.randomUUID()))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/eventos/{id}/resultado — STAFF com resultado devolve 200")
    void buscarResultado_comStaff_200() throws Exception {
        Resultado r = new Resultado(); r.setSetsBelavida(3); r.setSetsAdversario(1);
        when(resultadoService.buscarPorEvento(any())).thenReturn(r);

        mockMvc.perform(get("/api/eventos/{id}/resultado", UUID.randomUUID()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.setsBelavida").value(3));
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id}/resultado — sem resultado registado devolve 204")
    void buscarResultado_semResultado_204() throws Exception {
        when(resultadoService.buscarPorEvento(any())).thenReturn(null);

        mockMvc.perform(get("/api/eventos/{id}/resultado", UUID.randomUUID()))
            .andExpect(status().isNoContent());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/eventos/{id}/resultado — evento inexistente devolve 400")
    void buscarResultado_eventoInexistente_400() throws Exception {
        when(resultadoService.buscarPorEvento(any()))
            .thenThrow(new IllegalArgumentException("Evento não encontrado."));

        mockMvc.perform(get("/api/eventos/{id}/resultado", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ POST /api/eventos/{id}/resultado

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/eventos/{id}/resultado — STAFF devolve 403")
    void gravarResultado_comStaff_403() throws Exception {
        mockMvc.perform(post("/api/eventos/{id}/resultado", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"setsBelavida\":3,\"setsAdversario\":1,\"sets\":[]}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/resultado — TREINADOR com dados válidos devolve 201")
    void gravarResultado_comTreinador_201() throws Exception {
        Resultado r = new Resultado(); r.setSetsBelavida(3); r.setSetsAdversario(2);
        r.setSets(List.of());
        when(resultadoService.gravarResultado(any(), anyInt(), anyInt(), any())).thenReturn(r);

        mockMvc.perform(post("/api/eventos/{id}/resultado", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"setsBelavida\":3,\"setsAdversario\":2,\"sets\":[{\"belavida\":25,\"adversario\":20}]}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.setsBelavida").value(3));
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/eventos/{id}/resultado — evento não é jogo devolve 400")
    void gravarResultado_naoEJogo_400() throws Exception {
        when(resultadoService.gravarResultado(any(), anyInt(), anyInt(), any()))
            .thenThrow(new IllegalArgumentException("Só é possível registar resultados em jogos."));

        mockMvc.perform(post("/api/eventos/{id}/resultado", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"setsBelavida\":3,\"setsAdversario\":2,\"sets\":[]}"))
            .andExpect(status().isBadRequest());
    }
}
