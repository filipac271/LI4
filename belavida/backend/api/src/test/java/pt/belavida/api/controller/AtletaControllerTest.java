package pt.belavida.api.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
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
import pt.belavida.api.model.Atleta;
import pt.belavida.api.service.AtletaService;
import pt.belavida.api.service.EmailService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("AtletaController — Testes de Integração")
class AtletaControllerTest {

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;

    @MockitoBean AtletaService atletaService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/atletas

    @Test
    @DisplayName("GET /api/atletas — sem autenticação devolve 401")
    void listarAtivos_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/atletas"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/atletas — STAFF devolve 200 com lista")
    void listarAtivos_comStaff_200() throws Exception {
        Atleta a = new Atleta(); a.setNome("Ana"); a.setId(UUID.randomUUID());
        when(atletaService.listarAtivos()).thenReturn(List.of(a));

        mockMvc.perform(get("/api/atletas"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].nome").value("Ana"));
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/atletas — TREINADOR devolve 200")
    void listarAtivos_comTreinador_200() throws Exception {
        when(atletaService.listarAtivos()).thenReturn(List.of());
        mockMvc.perform(get("/api/atletas"))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ GET /api/atletas/inativos

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/atletas/inativos — STAFF devolve 200")
    void listarInativos_comStaff_200() throws Exception {
        when(atletaService.listarInativos()).thenReturn(List.of());
        mockMvc.perform(get("/api/atletas/inativos"))
            .andExpect(status().isOk());
    }

    @Test
    @DisplayName("GET /api/atletas/inativos — sem autenticação devolve 401")
    void listarInativos_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/atletas/inativos"))
            .andExpect(status().isUnauthorized());
    }

    // ------------------------------------------------------------------ POST /api/atletas

    @Test
    @DisplayName("POST /api/atletas — sem autenticação devolve 401")
    void registar_semAuth_401() throws Exception {
        mockMvc.perform(post("/api/atletas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{}"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/atletas — TREINADOR devolve 403")
    void registar_comTreinador_403() throws Exception {
        mockMvc.perform(post("/api/atletas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/atletas — STAFF com dados válidos devolve 201")
    void registar_comStaff_201() throws Exception {
        Atleta novo = new Atleta(); novo.setId(UUID.randomUUID()); novo.setNome("Bruno");
        when(atletaService.registar(any())).thenReturn(novo);

        mockMvc.perform(post("/api/atletas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Bruno\",\"nif\":\"111111111\",\"cc\":\"11111111\",\"email\":\"bruno@test.pt\",\"contactoEmergencia\":\"912000000\",\"dataNascimento\":\"2005-01-01\"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.nome").value("Bruno"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/atletas — NIF duplicado devolve 400")
    void registar_nifDuplicado_400() throws Exception {
        when(atletaService.registar(any()))
            .thenThrow(new IllegalArgumentException("Já existe um atleta com este NIF."));

        mockMvc.perform(post("/api/atletas")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"X\",\"nif\":\"987654321\",\"cc\":\"12345678\"}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ PUT /api/atletas/{id}

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("PUT /api/atletas/{id} — TREINADOR devolve 403")
    void atualizar_comTreinador_403() throws Exception {
        mockMvc.perform(put("/api/atletas/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"X\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("PUT /api/atletas/{id} — STAFF com dados válidos devolve 200")
    void atualizar_comStaff_200() throws Exception {
        Atleta atualizado = new Atleta(); atualizado.setNome("Novo Nome");
        when(atletaService.atualizar(any(), any())).thenReturn(atualizado);

        mockMvc.perform(put("/api/atletas/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Novo Nome\",\"nif\":\"111111111\",\"cc\":\"11111111\",\"email\":\"novo@test.pt\",\"contactoEmergencia\":\"912000000\",\"dataNascimento\":\"2005-01-01\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.nome").value("Novo Nome"));
    }

    // ------------------------------------------------------------------ DELETE /api/atletas/{id}

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("DELETE /api/atletas/{id} — TREINADOR devolve 403")
    void desativar_comTreinador_403() throws Exception {
        mockMvc.perform(delete("/api/atletas/{id}", UUID.randomUUID()))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("DELETE /api/atletas/{id} — STAFF devolve 200")
    void desativar_comStaff_200() throws Exception {
        mockMvc.perform(delete("/api/atletas/{id}", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ GET /api/atletas/{id}

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/atletas/{id} — atleta inexistente devolve 404")
    void buscarPorId_inexistente_404() throws Exception {
        when(atletaService.buscarPorId(any()))
            .thenThrow(new IllegalArgumentException("Atleta não encontrado."));

        mockMvc.perform(get("/api/atletas/{id}", UUID.randomUUID()))
            .andExpect(status().isNotFound());
    }
}
