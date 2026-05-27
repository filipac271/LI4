package pt.belavida.api.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import pt.belavida.api.model.Escalao;
import pt.belavida.api.repository.EscalaoRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("EscalaoService — Testes Unitários")
class EscalaoServiceTest {

    @Mock EscalaoRepository escalaoRepository;

    @InjectMocks
    EscalaoService escalaoService;

    private UUID escalaoId;
    private Escalao escalaoFixture;

    @BeforeEach
    void setUp() {
        escalaoId = UUID.randomUUID();

        escalaoFixture = new Escalao();
        escalaoFixture.setId(escalaoId);
        escalaoFixture.setNome("Juvenis");
        escalaoFixture.setDescricao("Sub-16");
        escalaoFixture.setAtivo(true);
    }

    // ------------------------------------------------------------------ listarAtivos

    @Test
    @DisplayName("listarAtivos — devolve apenas escalões ativos")
    void listarAtivos_devolveSoAtivos() {
        when(escalaoRepository.findByAtivo(true)).thenReturn(List.of(escalaoFixture));

        List<Escalao> resultado = escalaoService.listarAtivos();

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getAtivo()).isTrue();
    }

    @Test
    @DisplayName("listarAtivos — devolve lista vazia quando não há escalões ativos")
    void listarAtivos_semAtivos_listaVazia() {
        when(escalaoRepository.findByAtivo(true)).thenReturn(List.of());

        assertThat(escalaoService.listarAtivos()).isEmpty();
    }

    // ------------------------------------------------------------------ criar

    @Test
    @DisplayName("criar — define ativo=true e criadoEm e persiste")
    void criar_dadosValidos_persisteComAtivo() {
        Escalao novo = new Escalao();
        novo.setNome("Seniores");
        when(escalaoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Escalao resultado = escalaoService.criar(novo);

        assertThat(resultado.getAtivo()).isTrue();
        assertThat(resultado.getCriadoEm()).isNotNull();
        verify(escalaoRepository).save(novo);
    }

    // ------------------------------------------------------------------ editar

    @Test
    @DisplayName("editar — atualiza nome e descrição")
    void editar_escalaoExiste_atualizaCampos() {
        Escalao dadosNovos = new Escalao();
        dadosNovos.setNome("Cadetes");
        dadosNovos.setDescricao("Sub-14");
        dadosNovos.setAtivo(null);

        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.of(escalaoFixture));
        when(escalaoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Escalao resultado = escalaoService.editar(escalaoId, dadosNovos);

        assertThat(resultado.getNome()).isEqualTo("Cadetes");
        assertThat(resultado.getDescricao()).isEqualTo("Sub-14");
        assertThat(resultado.getAtivo()).isTrue();
    }

    @Test
    @DisplayName("editar — desativa escalão quando ativo=false é fornecido")
    void editar_comAtivoFalse_desativaEscalao() {
        Escalao dadosNovos = new Escalao();
        dadosNovos.setNome("Juvenis");
        dadosNovos.setDescricao("Sub-16");
        dadosNovos.setAtivo(false);

        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.of(escalaoFixture));
        when(escalaoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Escalao resultado = escalaoService.editar(escalaoId, dadosNovos);

        assertThat(resultado.getAtivo()).isFalse();
    }

    @Test
    @DisplayName("editar — lança exceção quando escalão não existe")
    void editar_escalaoInexistente_lancaExcecao() {
        when(escalaoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> escalaoService.editar(UUID.randomUUID(), new Escalao()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão não encontrado.");

        verify(escalaoRepository, never()).save(any());
    }
}
