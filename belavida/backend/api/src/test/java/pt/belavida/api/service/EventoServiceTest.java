package pt.belavida.api.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import pt.belavida.api.model.Escalao;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.repository.EscalaoRepository;
import pt.belavida.api.repository.EventoRepository;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("EventoService — Testes Unitários")
class EventoServiceTest {

    @Mock EventoRepository eventoRepository;
    @Mock EscalaoRepository escalaoRepository;
    @Mock pt.belavida.api.repository.PresencaRepository presencaRepository;
    @Mock pt.belavida.api.repository.ConvocatoriaRepository convocatoriaRepository;
    @Mock pt.belavida.api.repository.ResultadoRepository resultadoRepository;

    @InjectMocks
    EventoService eventoService;

    private UUID eventoId;
    private UUID escalaoId;
    private Escalao escalaoFixture;
    private Evento eventoFixture;

    @BeforeEach
    void setUp() {
        eventoId  = UUID.randomUUID();
        escalaoId = UUID.randomUUID();

        escalaoFixture = new Escalao();
        escalaoFixture.setId(escalaoId);
        escalaoFixture.setNome("Juvenis");

        eventoFixture = new Evento();
        eventoFixture.setId(eventoId);
        eventoFixture.setTipo(TipoEvento.treino);
        eventoFixture.setData(LocalDate.now().plusDays(7));
        eventoFixture.setHora(LocalTime.of(18, 0));
        eventoFixture.setLocal("Pavilhão A");
        eventoFixture.setEscalao(escalaoFixture);
    }

    // ------------------------------------------------------------------ listarTodos

    @Test
    @DisplayName("listarTodos — devolve todos os eventos ordenados por data")
    void listarTodos_devolveTodos() {
        when(eventoRepository.findAllByOrderByDataAsc()).thenReturn(List.of(eventoFixture));

        List<Evento> resultado = eventoService.listarTodos();

        assertThat(resultado).hasSize(1);
        verify(eventoRepository).findAllByOrderByDataAsc();
    }

    // ------------------------------------------------------------------ listarProximos

    @Test
    @DisplayName("listarProximos — devolve apenas eventos futuros")
    void listarProximos_devolveFuturos() {
        when(eventoRepository.findByDataAfterOrderByDataAsc(any(LocalDate.class)))
            .thenReturn(List.of(eventoFixture));

        List<Evento> resultado = eventoService.listarProximos();

        assertThat(resultado).hasSize(1);
        verify(eventoRepository).findByDataAfterOrderByDataAsc(LocalDate.now());
    }

    // ------------------------------------------------------------------ listarPorTipo

    @Test
    @DisplayName("listarPorTipo — filtra eventos pelo tipo")
    void listarPorTipo_devolveFiltrado() {
        when(eventoRepository.findByTipo(TipoEvento.treino)).thenReturn(List.of(eventoFixture));

        List<Evento> resultado = eventoService.listarPorTipo(TipoEvento.treino);

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getTipo()).isEqualTo(TipoEvento.treino);
    }

    // ------------------------------------------------------------------ criar

    @Test
    @DisplayName("criar — cria evento válido do tipo treino com escalão")
    void criar_eventoTreino_valido_cria() {
        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.of(escalaoFixture));
        when(eventoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Evento resultado = eventoService.criar(eventoFixture);

        assertThat(resultado.getCriadoEm()).isEqualTo(LocalDate.now());
        assertThat(resultado.getEscalao()).isEqualTo(escalaoFixture);
        verify(eventoRepository).save(eventoFixture);
    }

    @Test
    @DisplayName("criar — cria evento válido do tipo jogo")
    void criar_eventoJogo_valido_cria() {
        eventoFixture.setTipo(TipoEvento.jogo);
        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.of(escalaoFixture));
        when(eventoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Evento resultado = eventoService.criar(eventoFixture);

        assertThat(resultado.getTipo()).isEqualTo(TipoEvento.jogo);
    }

    @Test
    @DisplayName("criar — lança exceção quando data é no passado")
    void criar_dataNoPassado_lancaExcecao() {
        eventoFixture.setData(LocalDate.now().minusDays(1));

        assertThatThrownBy(() -> eventoService.criar(eventoFixture))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Não é possível criar um evento no passado.");

        verify(eventoRepository, never()).save(any());
    }

    @Test
    @DisplayName("criar — lança exceção quando tipo é inválido")
    void criar_tipoInvalido_lancaExcecao() {
        eventoFixture.setTipo(null);

        assertThatThrownBy(() -> eventoService.criar(eventoFixture))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Tipo de evento inválido. Use 'treino' ou 'jogo'.");

        verify(eventoRepository, never()).save(any());
    }

    @Test
    @DisplayName("criar — lança exceção quando escalão é null")
    void criar_semEscalao_lancaExcecao() {
        eventoFixture.setEscalao(null);

        assertThatThrownBy(() -> eventoService.criar(eventoFixture))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão é obrigatório.");

        verify(eventoRepository, never()).save(any());
    }

    @Test
    @DisplayName("criar — lança exceção quando escalão não existe na base de dados")
    void criar_escalaoInexistente_lancaExcecao() {
        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> eventoService.criar(eventoFixture))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão não encontrado.");

        verify(eventoRepository, never()).save(any());
    }

    // ------------------------------------------------------------------ buscarPorId

    @Test
    @DisplayName("buscarPorId — devolve evento quando existe")
    void buscarPorId_eventoExiste_devolve() {
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));

        Evento resultado = eventoService.buscarPorId(eventoId);

        assertThat(resultado.getId()).isEqualTo(eventoId);
    }

    @Test
    @DisplayName("buscarPorId — lança exceção quando evento não existe")
    void buscarPorId_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> eventoService.buscarPorId(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    // ------------------------------------------------------------------ atualizar

    @Test
    @DisplayName("atualizar — altera campos editáveis e persiste")
    void atualizar_eventoExiste_atualizaCampos() {
        Evento dadosNovos = new Evento();
        dadosNovos.setData(LocalDate.now().plusDays(14));
        dadosNovos.setHora(LocalTime.of(19, 0));
        dadosNovos.setLocal("Pavilhão B");
        dadosNovos.setAdversario("Clube X");
        dadosNovos.setEscalao(null);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(eventoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Evento resultado = eventoService.atualizar(eventoId, dadosNovos);

        assertThat(resultado.getLocal()).isEqualTo("Pavilhão B");
        assertThat(resultado.getAdversario()).isEqualTo("Clube X");
        verify(escalaoRepository, never()).findById(any());
    }

    @Test
    @DisplayName("atualizar — atualiza escalão quando fornecido")
    void atualizar_comNovoEscalao_atualizaEscalao() {
        Escalao novoEscalao = new Escalao();
        UUID novoEscalaoId = UUID.randomUUID();
        novoEscalao.setId(novoEscalaoId);
        novoEscalao.setNome("Seniores");

        Evento dadosNovos = new Evento();
        dadosNovos.setData(eventoFixture.getData());
        dadosNovos.setHora(eventoFixture.getHora());
        dadosNovos.setLocal(eventoFixture.getLocal());
        dadosNovos.setEscalao(novoEscalao);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(escalaoRepository.findById(novoEscalaoId)).thenReturn(Optional.of(novoEscalao));
        when(eventoRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Evento resultado = eventoService.atualizar(eventoId, dadosNovos);

        assertThat(resultado.getEscalao().getNome()).isEqualTo("Seniores");
    }

    @Test
    @DisplayName("atualizar — lança exceção quando evento não existe")
    void atualizar_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> eventoService.atualizar(UUID.randomUUID(), new Evento()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    @Test
    @DisplayName("atualizar — lança exceção quando novo escalão não existe")
    void atualizar_escalaoInexistente_lancaExcecao() {
        Escalao fantasma = new Escalao();
        UUID fantasmaId = UUID.randomUUID();
        fantasma.setId(fantasmaId);

        Evento dadosNovos = new Evento();
        dadosNovos.setEscalao(fantasma);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(escalaoRepository.findById(fantasmaId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> eventoService.atualizar(eventoId, dadosNovos))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão não encontrado.");
    }

    // ------------------------------------------------------------------ cancelar

    @Test
    @DisplayName("cancelar — apaga o evento quando existe")
    void cancelar_eventoExiste_apaga() {
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(presencaRepository.existsByEvento(eventoFixture)).thenReturn(false);
        when(convocatoriaRepository.existsByEvento(eventoFixture)).thenReturn(false);
        when(resultadoRepository.existsByEvento(eventoFixture)).thenReturn(false);

        eventoService.cancelar(eventoId);

        verify(eventoRepository).delete(eventoFixture);
    }

    @Test
    @DisplayName("cancelar — lança exceção quando evento não existe")
    void cancelar_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> eventoService.cancelar(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");

        verify(eventoRepository, never()).delete(any());
    }
}
