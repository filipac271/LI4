package pt.belavida.api.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestTemplate;
import pt.belavida.api.model.PerfilUtilizador;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.repository.UtilizadorRepository;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("UtilizadorService — Testes Unitários")
class UtilizadorServiceTest {

    @Mock UtilizadorRepository utilizadorRepository;
    @Mock RestTemplate restTemplate;

    @InjectMocks
    UtilizadorService utilizadorService;

    private UUID utilizadorId;
    private Utilizador utilizadorFixture;

    @BeforeEach
    void setUp() {
        utilizadorId = UUID.randomUUID();

        utilizadorFixture = new Utilizador();
        utilizadorFixture.setId(utilizadorId);
        utilizadorFixture.setNome("Carlos Mota");
        utilizadorFixture.setEmail("carlos@belavida.pt");
        utilizadorFixture.setPerfil(PerfilUtilizador.staff);
        utilizadorFixture.setAtivo(true);

        // Injetar o RestTemplate mock e as propriedades @Value via ReflectionTestUtils
        ReflectionTestUtils.setField(utilizadorService, "restTemplate", restTemplate);
        ReflectionTestUtils.setField(utilizadorService, "supabaseUrl", "http://localhost:9999");
        ReflectionTestUtils.setField(utilizadorService, "serviceRoleKey", "dummy-key");
    }

    // ------------------------------------------------------------------ listar

    @Test
    @DisplayName("listar — devolve todos os utilizadores")
    void listar_devolveTodos() {
        when(utilizadorRepository.findAll()).thenReturn(List.of(utilizadorFixture));

        List<Utilizador> resultado = utilizadorService.listar();

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getNome()).isEqualTo("Carlos Mota");
    }

    // ------------------------------------------------------------------ criar

    @Test
    @DisplayName("criar — regista utilizador staff com Supabase e persiste localmente")
    void criar_perfilStaff_valido_criaUtilizador() {
        String novoId = UUID.randomUUID().toString();
        Map<String, Object> supabaseResponse = Map.of("id", novoId);

        when(utilizadorRepository.existsByEmail("carlos@belavida.pt")).thenReturn(false);
        when(restTemplate.exchange(anyString(), eq(HttpMethod.POST), any(), any(ParameterizedTypeReference.class)))
            .thenReturn(ResponseEntity.ok(supabaseResponse));
        when(utilizadorRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Utilizador resultado = utilizadorService.criar("Carlos Mota", "carlos@belavida.pt", "pass123", "staff");

        assertThat(resultado.getPerfil()).isEqualTo(PerfilUtilizador.staff);
        assertThat(resultado.getAtivo()).isTrue();
        assertThat(resultado.getEmail()).isEqualTo("carlos@belavida.pt");
        verify(utilizadorRepository).save(any(Utilizador.class));
    }

    @Test
    @DisplayName("criar — regista utilizador treinador")
    void criar_perfilTreinador_valido_criaUtilizador() {
        String novoId = UUID.randomUUID().toString();
        when(utilizadorRepository.existsByEmail(any())).thenReturn(false);
        when(restTemplate.exchange(anyString(), eq(HttpMethod.POST), any(), any(ParameterizedTypeReference.class)))
            .thenReturn(ResponseEntity.ok(Map.of("id", novoId)));
        when(utilizadorRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Utilizador resultado = utilizadorService.criar("Rui Treinador", "rui@belavida.pt", "pass", "treinador");

        assertThat(resultado.getPerfil()).isEqualTo(PerfilUtilizador.treinador);
    }

    @Test
    @DisplayName("criar — lança exceção quando email já existe")
    void criar_emailDuplicado_lancaExcecao() {
        when(utilizadorRepository.existsByEmail("carlos@belavida.pt")).thenReturn(true);

        assertThatThrownBy(() ->
            utilizadorService.criar("Carlos Mota", "carlos@belavida.pt", "pass", "staff"))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Já existe um utilizador com este e-mail.");

        verify(restTemplate, never()).exchange(any(), any(HttpMethod.class), any(), any(Class.class));
        verify(utilizadorRepository, never()).save(any());
    }

    @Test
    @DisplayName("criar — lança exceção quando perfil é inválido")
    void criar_perfilInvalido_lancaExcecao() {
        when(utilizadorRepository.existsByEmail(any())).thenReturn(false);

        assertThatThrownBy(() ->
            utilizadorService.criar("Nome", "email@x.pt", "pass", "admin"))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Perfil inválido. Use 'staff' ou 'treinador'.");

        verify(restTemplate, never()).exchange(any(), any(HttpMethod.class), any(), any(Class.class));
    }

    @Test
    @DisplayName("criar — lança exceção quando Supabase devolve erro")
    void criar_supabaseErro_lancaExcecao() {
        when(utilizadorRepository.existsByEmail(any())).thenReturn(false);
        when(restTemplate.exchange(anyString(), eq(HttpMethod.POST), any(), any(ParameterizedTypeReference.class)))
            .thenThrow(new HttpClientErrorException(HttpStatus.INTERNAL_SERVER_ERROR, "unexpected error"));

        assertThatThrownBy(() ->
            utilizadorService.criar("X", "x@x.pt", "pass", "staff"))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessageContaining("Não foi possível criar a conta");

        verify(utilizadorRepository, never()).save(any());
    }

    // ------------------------------------------------------------------ desativar

    @Test
    @DisplayName("desativar — marca utilizador como inativo (soft delete)")
    void desativar_utilizadorExiste_ficaInativo() {
        when(utilizadorRepository.findById(utilizadorId)).thenReturn(Optional.of(utilizadorFixture));
        when(utilizadorRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Utilizador resultado = utilizadorService.desativar(utilizadorId);

        assertThat(resultado.getAtivo()).isFalse();
        verify(utilizadorRepository).save(utilizadorFixture);
    }

    @Test
    @DisplayName("desativar — lança exceção quando utilizador não existe")
    void desativar_utilizadorInexistente_lancaExcecao() {
        when(utilizadorRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> utilizadorService.desativar(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Utilizador não encontrado.");

        verify(utilizadorRepository, never()).save(any());
    }
}
