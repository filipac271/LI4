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
import pt.belavida.api.model.Escalao;
import pt.belavida.api.service.EmailService;
import pt.belavida.api.service.EscalaoService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("EscalaoController — Testes de Integração")
class EscalaoControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean EscalaoService escalaoService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/escaloes

    @Test
    @DisplayName("GET /api/escaloes — sem autenticação devolve 401")
    void listarAtivos_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/escaloes"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/escaloes — TREINADOR devolve 200")
    void listarAtivos_comTreinador_200() throws Exception {
        Escalao e = new Escalao(); e.setNome("Sub-18");
        when(escalaoService.listarAtivos()).thenReturn(List.of(e));

        mockMvc.perform(get("/api/escaloes"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].nome").value("Sub-18"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/escaloes — STAFF devolve 200")
    void listarAtivos_comStaff_200() throws Exception {
        when(escalaoService.listarAtivos()).thenReturn(List.of());
        mockMvc.perform(get("/api/escaloes"))
            .andExpect(status().isOk());
    }

    // ------------------------------------------------------------------ POST /api/escaloes

    @Test
    @DisplayName("POST /api/escaloes — sem autenticação devolve 401")
    void criar_semAuth_401() throws Exception {
        mockMvc.perform(post("/api/escaloes")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Sub-14\"}"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("POST /api/escaloes — TREINADOR devolve 403")
    void criar_comTreinador_403() throws Exception {
        mockMvc.perform(post("/api/escaloes")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Sub-14\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/escaloes — STAFF com dados válidos devolve 201")
    void criar_comStaff_201() throws Exception {
        Escalao novo = new Escalao(); novo.setId(UUID.randomUUID()); novo.setNome("Sub-14");
        when(escalaoService.criar(any())).thenReturn(novo);

        mockMvc.perform(post("/api/escaloes")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Sub-14\",\"descricao\":\"Escalão sub-14\"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.nome").value("Sub-14"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/escaloes — nome duplicado devolve 400")
    void criar_nomeDuplicado_400() throws Exception {
        when(escalaoService.criar(any()))
            .thenThrow(new IllegalArgumentException("Já existe um escalão com este nome."));

        mockMvc.perform(post("/api/escaloes")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Sub-18\"}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ PUT /api/escaloes/{id}

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("PUT /api/escaloes/{id} — TREINADOR devolve 403")
    void editar_comTreinador_403() throws Exception {
        mockMvc.perform(put("/api/escaloes/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Sub-14\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("PUT /api/escaloes/{id} — STAFF devolve 200")
    void editar_comStaff_200() throws Exception {
        Escalao atualizado = new Escalao(); atualizado.setNome("Sub-14 Feminino");
        when(escalaoService.editar(any(), any())).thenReturn(atualizado);

        mockMvc.perform(put("/api/escaloes/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Sub-14 Feminino\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.nome").value("Sub-14 Feminino"));
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("PUT /api/escaloes/{id} — escalão inexistente devolve 400")
    void editar_inexistente_400() throws Exception {
        when(escalaoService.editar(any(), any()))
            .thenThrow(new IllegalArgumentException("Escalão não encontrado."));

        mockMvc.perform(put("/api/escaloes/{id}", UUID.randomUUID())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"X\"}"))
            .andExpect(status().isBadRequest());
    }
}
