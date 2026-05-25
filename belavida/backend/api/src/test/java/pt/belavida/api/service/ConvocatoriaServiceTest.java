package pt.belavida.api.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.Convocatoria;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.ConvocatoriaRepository;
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
@DisplayName("ConvocatoriaService — Testes Unitários")
class ConvocatoriaServiceTest {

    @Mock ConvocatoriaRepository convocatoriaRepository;
    @Mock EventoRepository eventoRepository;
    @Mock AtletaRepository atletaRepository;
    @Mock EmailService emailService;

    @InjectMocks
    ConvocatoriaService convocatoriaService;

    private UUID eventoId;
    private UUID atletaId;
    private Evento jogoFixture;
    private Atleta atletaFixture;

    @BeforeEach
    void setUp() {
        eventoId = UUID.randomUUID();
        atletaId = UUID.randomUUID();

        jogoFixture = new Evento();
        jogoFixture.setId(eventoId);
        jogoFixture.setTipo(TipoEvento.jogo);
        jogoFixture.setData(LocalDate.of(2026, 5, 10));
        jogoFixture.setHora(LocalTime.of(15, 0));
        jogoFixture.setLocal("Pavilhão Municipal");

        atletaFixture = new Atleta();
        atletaFixture.setId(atletaId);
        atletaFixture.setNome("Mariana Faria");
        atletaFixture.setEmail("mariana@belavida.pt");
    }

    // ------------------------------------------------------------------ listarPorEvento

    @Test
    @DisplayName("listarPorEvento — devolve convocatórias do evento")
    void listarPorEvento_eventoExiste_devolveConvocatorias() {
        Convocatoria c = new Convocatoria();
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
        when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of(c));

        List<Convocatoria> resultado = convocatoriaService.listarPorEvento(eventoId);

        assertThat(resultado).hasSize(1);
    }

    @Test
    @DisplayName("listarPorEvento — lança exceção quando evento não existe")
    void listarPorEvento_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> convocatoriaService.listarPorEvento(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    // ------------------------------------------------------------------ listarPorAtleta

    @Test
    @DisplayName("listarPorAtleta — devolve convocatórias do atleta")
    void listarPorAtleta_atletaExiste_devolveConvocatorias() {
        Convocatoria c = new Convocatoria();
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(convocatoriaRepository.findByAtleta(atletaFixture)).thenReturn(List.of(c));

        List<Convocatoria> resultado = convocatoriaService.listarPorAtleta(atletaId);

        assertThat(resultado).hasSize(1);
    }

    @Test
    @DisplayName("listarPorAtleta — lança exceção quando atleta não existe")
    void listarPorAtleta_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> convocatoriaService.listarPorAtleta(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    // ------------------------------------------------------------------ registarEmLote

    @Test
    @DisplayName("registarEmLote — apaga convocatórias existentes e cria novas")
    void registarEmLote_jogoValido_substituiConvocatorias() {
        UUID atletaId2 = UUID.randomUUID();
        Atleta atleta2 = new Atleta(); atleta2.setId(atletaId2);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
        when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of());
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(atletaRepository.findById(atletaId2)).thenReturn(Optional.of(atleta2));

        convocatoriaService.registarEmLote(eventoId, List.of(atletaId, atletaId2));

        verify(convocatoriaRepository).deleteAll(any());
        verify(convocatoriaRepository).saveAll(argThat(list -> ((java.util.List<?>) list).size() == 2));
    }

    @Test
    @DisplayName("registarEmLote — apaga convocatórias anteriores antes de criar novas")
    void registarEmLote_comConvocatoriasExistentes_apagaAntes() {
        Convocatoria antiga = new Convocatoria();
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
        when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of(antiga));
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));

        convocatoriaService.registarEmLote(eventoId, List.of(atletaId));

        verify(convocatoriaRepository).deleteAll(List.of(antiga));
    }

    @Test
    @DisplayName("registarEmLote — lança exceção quando evento não é jogo")
    void registarEmLote_eventoNaoJogo_lancaExcecao() {
        jogoFixture.setTipo(TipoEvento.treino);
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));

        assertThatThrownBy(() -> convocatoriaService.registarEmLote(eventoId, List.of(atletaId)))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Só é possível criar convocatórias para jogos oficiais.");

        verify(convocatoriaRepository, never()).save(any());
    }

    @Test
    @DisplayName("registarEmLote — lança exceção quando lista tem mais de 14 atletas")
    void registarEmLote_maisDe14Atletas_lancaExcecao() {
        List<UUID> ids = java.util.Collections.nCopies(15, UUID.randomUUID());
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));

        assertThatThrownBy(() -> convocatoriaService.registarEmLote(eventoId, ids))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Não é possível convocar mais de 14 atletas.");

        verify(convocatoriaRepository, never()).save(any());
    }

    @Test
    @DisplayName("registarEmLote — lança exceção quando evento não existe")
    void registarEmLote_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> convocatoriaService.registarEmLote(UUID.randomUUID(), List.of(atletaId)))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    @Test
    @DisplayName("registarEmLote — lança exceção quando atleta da lista não existe")
    void registarEmLote_atletaInexistente_lancaExcecao() {
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
        when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of());
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> convocatoriaService.registarEmLote(eventoId, List.of(UUID.randomUUID())))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    // ------------------------------------------------------------------ marcarNotificado

    @Test
    @DisplayName("marcarNotificado — envia email a cada convocado e marca notificado=true")
    void marcarNotificado_comConvocados_enviaEmailsEMarca() {
        Convocatoria c1 = new Convocatoria(); c1.setAtleta(atletaFixture); c1.setNotificado(false);
        Atleta atleta2 = new Atleta(); atleta2.setEmail("outro@belavida.pt"); atleta2.setNome("Pedro");
        Convocatoria c2 = new Convocatoria(); c2.setAtleta(atleta2); c2.setNotificado(false);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
        when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of(c1, c2));

        convocatoriaService.marcarNotificado(eventoId);

        assertThat(c1.getNotificado()).isTrue();
        assertThat(c2.getNotificado()).isTrue();
        verify(emailService, times(2)).enviarConvocatoria(any(), any(), any(), any(), any());
        verify(convocatoriaRepository, times(2)).save(any(Convocatoria.class));
    }

    @Test
    @DisplayName("marcarNotificado — sem convocados não envia emails")
    void marcarNotificado_semConvocados_naoEnviaEmails() {
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(jogoFixture));
        when(convocatoriaRepository.findByEvento(jogoFixture)).thenReturn(List.of());

        convocatoriaService.marcarNotificado(eventoId);

        verify(emailService, never()).enviarConvocatoria(any(), any(), any(), any(), any());
        verify(convocatoriaRepository, never()).save(any());
    }

    @Test
    @DisplayName("marcarNotificado — lança exceção quando evento não existe")
    void marcarNotificado_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> convocatoriaService.marcarNotificado(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }
}
