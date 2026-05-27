package pt.belavida.api.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.EstadoPresenca;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.Presenca;
import pt.belavida.api.model.TipoEvento;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.EventoRepository;
import pt.belavida.api.repository.PresencaRepository;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("PresencaService — Testes Unitários")
class PresencaServiceTest {

    @Mock PresencaRepository presencaRepository;
    @Mock EventoRepository eventoRepository;
    @Mock AtletaRepository atletaRepository;

    @InjectMocks
    PresencaService presencaService;

    private UUID eventoId;
    private UUID atletaId;
    private Evento eventoFixture;
    private Atleta atletaFixture;

    @BeforeEach
    void setUp() {
        eventoId = UUID.randomUUID();
        atletaId = UUID.randomUUID();

        eventoFixture = new Evento();
        eventoFixture.setId(eventoId);
        eventoFixture.setTipo(TipoEvento.treino);
        eventoFixture.setData(LocalDate.now().minusDays(1));
        eventoFixture.setHora(LocalTime.of(18, 0));
        eventoFixture.setLocal("Pavilhão A");

        atletaFixture = new Atleta();
        atletaFixture.setId(atletaId);
        atletaFixture.setNome("Joana Costa");
        atletaFixture.setAtivo(true);
    }

    // ------------------------------------------------------------------ listarPorEvento

    @Test
    @DisplayName("listarPorEvento — devolve presenças do evento")
    void listarPorEvento_eventoExiste_devolveLista() {
        Presenca p = new Presenca();
        p.setEstado(EstadoPresenca.presente);
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(presencaRepository.findByEvento(eventoFixture)).thenReturn(List.of(p));

        List<Presenca> resultado = presencaService.listarPorEvento(eventoId);

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getEstado()).isEqualTo(EstadoPresenca.presente);
    }

    @Test
    @DisplayName("listarPorEvento — lança exceção quando evento não existe")
    void listarPorEvento_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> presencaService.listarPorEvento(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    // ------------------------------------------------------------------ listarPorAtleta

    @Test
    @DisplayName("listarPorAtleta — devolve presenças do atleta")
    void listarPorAtleta_atletaExiste_devolveLista() {
        Presenca p = new Presenca();
        p.setEstado(EstadoPresenca.falta);
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(presencaRepository.findByAtleta(atletaFixture)).thenReturn(List.of(p));

        List<Presenca> resultado = presencaService.listarPorAtleta(atletaId);

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getEstado()).isEqualTo(EstadoPresenca.falta);
    }

    @Test
    @DisplayName("listarPorAtleta — lança exceção quando atleta não existe")
    void listarPorAtleta_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> presencaService.listarPorAtleta(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    // ------------------------------------------------------------------ registarEmLote

    @Test
    @DisplayName("registarEmLote — cria nova presença quando não existia")
    void registarEmLote_novaPresenca_criada() {
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(presencaRepository.findByEventoAndAtleta(eventoFixture, atletaFixture))
            .thenReturn(Optional.empty());
        when(presencaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        List<Map<String, String>> registos = List.of(
            Map.of("atletaId", atletaId.toString(), "estado", "presente", "justificacao", "")
        );

        presencaService.registarEmLote(eventoId, registos);

        ArgumentCaptor<Presenca> captor = ArgumentCaptor.forClass(Presenca.class);
        verify(presencaRepository).save(captor.capture());
        assertThat(captor.getValue().getEstado()).isEqualTo(EstadoPresenca.presente);
        assertThat(captor.getValue().getCriadoEm()).isEqualTo(LocalDate.now());
    }

    @Test
    @DisplayName("registarEmLote — atualiza presença existente")
    void registarEmLote_presencaExistente_atualizada() {
        Presenca existente = new Presenca();
        existente.setEstado(EstadoPresenca.falta);
        existente.setEvento(eventoFixture);
        existente.setAtleta(atletaFixture);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(presencaRepository.findByEventoAndAtleta(eventoFixture, atletaFixture))
            .thenReturn(Optional.of(existente));
        when(presencaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        List<Map<String, String>> registos = List.of(
            Map.of("atletaId", atletaId.toString(), "estado", "presente", "justificacao", "")
        );

        presencaService.registarEmLote(eventoId, registos);

        assertThat(existente.getEstado()).isEqualTo(EstadoPresenca.presente);
    }

    @Test
    @DisplayName("registarEmLote — lança exceção para estado inválido")
    void registarEmLote_estadoInvalido_lancaExcecao() {
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));

        List<Map<String, String>> registos = List.of(
            Map.of("atletaId", atletaId.toString(), "estado", "ausente", "justificacao", "")
        );

        assertThatThrownBy(() -> presencaService.registarEmLote(eventoId, registos))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessageContaining("Estado inválido");
    }

    @Test
    @DisplayName("registarEmLote — lança exceção para evento futuro")
    void registarEmLote_eventoFuturo_lancaExcecao() {
        eventoFixture.setData(LocalDate.now().plusDays(3));
        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(eventoFixture));

        assertThatThrownBy(() -> presencaService.registarEmLote(eventoId, List.of()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Não é possível registar presenças de um evento futuro.");
    }

    @Test
    @DisplayName("registarEmLote — lança exceção quando evento não existe")
    void registarEmLote_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> presencaService.registarEmLote(UUID.randomUUID(), List.of()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    // ------------------------------------------------------------------ calcularAssiduidade

    @Test
    @DisplayName("calcularAssiduidade — calcula percentagem corretamente")
    void calcularAssiduidade_comPresencas_calculaPercentagem() {
        Presenca p1 = new Presenca(); p1.setEstado(EstadoPresenca.presente);
        Presenca p2 = new Presenca(); p2.setEstado(EstadoPresenca.presente);
        Presenca p3 = new Presenca(); p3.setEstado(EstadoPresenca.falta);

        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(presencaRepository.findByAtleta(atletaFixture)).thenReturn(List.of(p1, p2, p3));

        double resultado = presencaService.calcularAssiduidade(atletaId);

        assertThat(resultado).isCloseTo(66.67, within(0.01));
    }

    @Test
    @DisplayName("calcularAssiduidade — devolve 0% quando não há presenças")
    void calcularAssiduidade_semPresencas_devolveZero() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(presencaRepository.findByAtleta(atletaFixture)).thenReturn(List.of());

        assertThat(presencaService.calcularAssiduidade(atletaId)).isEqualTo(0.0);
    }

    @Test
    @DisplayName("calcularAssiduidade — lança exceção quando atleta não existe")
    void calcularAssiduidade_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> presencaService.calcularAssiduidade(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }
}
