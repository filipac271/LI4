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
import pt.belavida.api.model.PerfilUtilizador;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.service.EmailService;
import pt.belavida.api.service.UtilizadorService;

import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("UtilizadorController — Testes de Integração")
class UtilizadorControllerTest {

    @Autowired MockMvc mockMvc;

    @MockitoBean UtilizadorService utilizadorService;
    @MockitoBean EmailService emailService;

    // ------------------------------------------------------------------ GET /api/utilizadores

    @Test
    @DisplayName("GET /api/utilizadores — sem autenticação devolve 401")
    void listar_semAuth_401() throws Exception {
        mockMvc.perform(get("/api/utilizadores"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("GET /api/utilizadores — STAFF devolve 403 (apenas DIRETOR)")
    void listar_comStaff_403() throws Exception {
        mockMvc.perform(get("/api/utilizadores"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "TREINADOR")
    @DisplayName("GET /api/utilizadores — TREINADOR devolve 403")
    void listar_comTreinador_403() throws Exception {
        mockMvc.perform(get("/api/utilizadores"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "DIRETOR")
    @DisplayName("GET /api/utilizadores — DIRETOR devolve 200 com lista")
    void listar_comDiretor_200() throws Exception {
        Utilizador u = new Utilizador(); u.setNome("Admin"); u.setPerfil(PerfilUtilizador.staff);
        when(utilizadorService.listar()).thenReturn(List.of(u));

        mockMvc.perform(get("/api/utilizadores"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].nome").value("Admin"));
    }

    // ------------------------------------------------------------------ POST /api/utilizadores

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("POST /api/utilizadores — STAFF devolve 403")
    void criar_comStaff_403() throws Exception {
        mockMvc.perform(post("/api/utilizadores")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"X\",\"email\":\"x@x.pt\",\"password\":\"pass\",\"perfil\":\"staff\"}"))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "DIRETOR")
    @DisplayName("POST /api/utilizadores — DIRETOR com dados válidos devolve 201")
    void criar_comDiretor_201() throws Exception {
        Utilizador novo = new Utilizador();
        novo.setId(UUID.randomUUID());
        novo.setNome("Carlos");
        novo.setPerfil(PerfilUtilizador.staff);
        when(utilizadorService.criar(any(), any(), any(), any())).thenReturn(novo);

        mockMvc.perform(post("/api/utilizadores")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"Carlos\",\"email\":\"carlos@x.pt\",\"password\":\"pass123\",\"perfil\":\"staff\"}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.nome").value("Carlos"));
    }

    @Test
    @WithMockUser(roles = "DIRETOR")
    @DisplayName("POST /api/utilizadores — email duplicado devolve 400")
    void criar_emailDuplicado_400() throws Exception {
        when(utilizadorService.criar(any(), any(), any(), any()))
            .thenThrow(new IllegalArgumentException("Já existe um utilizador com este e-mail."));

        mockMvc.perform(post("/api/utilizadores")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"X\",\"email\":\"dup@x.pt\",\"password\":\"pass\",\"perfil\":\"staff\"}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    @WithMockUser(roles = "DIRETOR")
    @DisplayName("POST /api/utilizadores — perfil inválido devolve 400")
    void criar_perfilInvalido_400() throws Exception {
        when(utilizadorService.criar(any(), any(), any(), any()))
            .thenThrow(new IllegalArgumentException("Perfil inválido. Use 'staff' ou 'treinador'."));

        mockMvc.perform(post("/api/utilizadores")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"nome\":\"X\",\"email\":\"x@x.pt\",\"password\":\"pass\",\"perfil\":\"admin\"}"))
            .andExpect(status().isBadRequest());
    }

    // ------------------------------------------------------------------ PUT /api/utilizadores/{id}/desativar

    @Test
    @WithMockUser(roles = "STAFF")
    @DisplayName("PUT /api/utilizadores/{id}/desativar — STAFF devolve 403")
    void desativar_comStaff_403() throws Exception {
        mockMvc.perform(put("/api/utilizadores/{id}/desativar", UUID.randomUUID()))
            .andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "DIRETOR")
    @DisplayName("PUT /api/utilizadores/{id}/desativar — DIRETOR devolve 200")
    void desativar_comDiretor_200() throws Exception {
        Utilizador u = new Utilizador(); u.setAtivo(false);
        when(utilizadorService.desativar(any())).thenReturn(u);

        mockMvc.perform(put("/api/utilizadores/{id}/desativar", UUID.randomUUID()))
            .andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "DIRETOR")
    @DisplayName("PUT /api/utilizadores/{id}/desativar — utilizador inexistente devolve 400")
    void desativar_inexistente_400() throws Exception {
        when(utilizadorService.desativar(any()))
            .thenThrow(new IllegalArgumentException("Utilizador não encontrado."));

        mockMvc.perform(put("/api/utilizadores/{id}/desativar", UUID.randomUUID()))
            .andExpect(status().isBadRequest());
    }
}
