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
import pt.belavida.api.model.Escalao;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.Quota;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.EscalaoRepository;
import pt.belavida.api.repository.EventoRepository;
import pt.belavida.api.repository.QuotaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("AtletaService — Testes Unitários")
class AtletaServiceTest {

    @Mock AtletaRepository atletaRepository;
    @Mock QuotaRepository quotaRepository;
    @Mock EscalaoRepository escalaoRepository;
    @Mock EventoRepository eventoRepository;
    @Mock EmailService emailService;

    @InjectMocks
    AtletaService atletaService;

    private UUID atletaId;
    private UUID escalaoId;
    private UUID eventoId;
    private Atleta atletaFixture;
    private Escalao escalaoFixture;

    @BeforeEach
    void setUp() {
        atletaId  = UUID.randomUUID();
        escalaoId = UUID.randomUUID();
        eventoId  = UUID.randomUUID();

        escalaoFixture = new Escalao();
        escalaoFixture.setId(escalaoId);
        escalaoFixture.setNome("Juvenis");

        atletaFixture = new Atleta();
        atletaFixture.setId(atletaId);
        atletaFixture.setNome("João Costa");
        atletaFixture.setEmail("joao@belavida.pt");
        atletaFixture.setNif("987654321");
        atletaFixture.setCc("12345678");
        atletaFixture.setAtivo(true);
        atletaFixture.setEscalao(escalaoFixture);
    }

    // ------------------------------------------------------------------ listarAtivos

    @Test
    @DisplayName("listarAtivos — devolve apenas atletas ativos")
    void listarAtivos_devolveSoAtivos() {
        when(atletaRepository.findByAtivo(true)).thenReturn(List.of(atletaFixture));

        List<Atleta> resultado = atletaService.listarAtivos();

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getAtivo()).isTrue();
    }

    @Test
    @DisplayName("listarAtivos — devolve lista vazia quando não há ativos")
    void listarAtivos_semAtivos_listaVazia() {
        when(atletaRepository.findByAtivo(true)).thenReturn(List.of());

        assertThat(atletaService.listarAtivos()).isEmpty();
    }

    // ------------------------------------------------------------------ listarInativos

    @Test
    @DisplayName("listarInativos — devolve apenas atletas inativos")
    void listarInativos_devolveSoInativos() {
        Atleta inativo = new Atleta();
        inativo.setAtivo(false);
        when(atletaRepository.findByAtivo(false)).thenReturn(List.of(inativo));

        List<Atleta> resultado = atletaService.listarInativos();

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getAtivo()).isFalse();
    }

    // ------------------------------------------------------------------ listarAtivosPorEvento

    @Test
    @DisplayName("listarAtivosPorEvento — devolve atletas ativos do escalão do evento")
    void listarAtivosPorEvento_eventoExiste_devolveAtletas() {
        Evento evento = new Evento();
        evento.setId(eventoId);
        evento.setEscalao(escalaoFixture);

        when(eventoRepository.findById(eventoId)).thenReturn(Optional.of(evento));
        when(atletaRepository.findByAtivoAndEscalao(true, escalaoFixture))
            .thenReturn(List.of(atletaFixture));

        List<Atleta> resultado = atletaService.listarAtivosPorEvento(eventoId);

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getEscalao()).isEqualTo(escalaoFixture);
    }

    @Test
    @DisplayName("listarAtivosPorEvento — lança exceção quando evento não existe")
    void listarAtivosPorEvento_eventoInexistente_lancaExcecao() {
        when(eventoRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> atletaService.listarAtivosPorEvento(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Evento não encontrado.");
    }

    // ------------------------------------------------------------------ registar

    @Test
    @DisplayName("registar — cria atleta, define ativo e criadoEm, cria quota pendente do mês atual")
    void registar_dadosValidos_criaAtletaEQuota() {
        Atleta novo = new Atleta();
        novo.setNif("111111111");
        novo.setCc("11111111");
        novo.setEscalao(escalaoFixture);

        when(atletaRepository.existsByNif("111111111")).thenReturn(false);
        when(atletaRepository.existsByCc("11111111")).thenReturn(false);
        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.of(escalaoFixture));
        when(atletaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Atleta resultado = atletaService.registar(novo);

        assertThat(resultado.getAtivo()).isTrue();
        assertThat(resultado.getCriadoEm()).isEqualTo(LocalDate.now());

        ArgumentCaptor<Quota> quotaCaptor = ArgumentCaptor.forClass(Quota.class);
        verify(quotaRepository).save(quotaCaptor.capture());
        Quota quota = quotaCaptor.getValue();
        assertThat(quota.getEstado()).isEqualTo(pt.belavida.api.model.EstadoQuota.pendente);
        assertThat(quota.getValor()).isEqualTo(pt.belavida.api.BusinessConstants.QUOTA_VALOR_PADRAO);
        assertThat(quota.getPeriodo()).matches("\\d{4}-\\d{2}");

        verify(emailService).enviarBoasVindas(any(), any());
    }

    @Test
    @DisplayName("registar — lança exceção quando NIF já existe")
    void registar_nifDuplicado_lancaExcecao() {
        Atleta novo = new Atleta();
        novo.setNif("987654321");
        novo.setCc("99999999");
        novo.setEscalao(escalaoFixture);

        when(atletaRepository.existsByNif("987654321")).thenReturn(true);

        assertThatThrownBy(() -> atletaService.registar(novo))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Já existe um atleta com este NIF.");

        verify(atletaRepository, never()).save(any());
        verify(quotaRepository, never()).save(any());
    }

    @Test
    @DisplayName("registar — lança exceção quando CC já existe")
    void registar_ccDuplicado_lancaExcecao() {
        Atleta novo = new Atleta();
        novo.setNif("222222222");
        novo.setCc("12345678");
        novo.setEscalao(escalaoFixture);

        when(atletaRepository.existsByNif("222222222")).thenReturn(false);
        when(atletaRepository.existsByCc("12345678")).thenReturn(true);

        assertThatThrownBy(() -> atletaService.registar(novo))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Já existe um atleta com este CC.");

        verify(atletaRepository, never()).save(any());
    }

    @Test
    @DisplayName("registar — lança exceção quando escalão é null")
    void registar_semEscalao_lancaExcecao() {
        Atleta novo = new Atleta();
        novo.setNif("333333333");
        novo.setCc("33333333");
        novo.setEscalao(null);

        when(atletaRepository.existsByNif(any())).thenReturn(false);
        when(atletaRepository.existsByCc(any())).thenReturn(false);

        assertThatThrownBy(() -> atletaService.registar(novo))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão é obrigatório.");
    }

    @Test
    @DisplayName("registar — lança exceção quando escalão não existe na base de dados")
    void registar_escalaoInexistente_lancaExcecao() {
        Atleta novo = new Atleta();
        novo.setNif("444444444");
        novo.setCc("44444444");
        novo.setEscalao(escalaoFixture);

        when(atletaRepository.existsByNif(any())).thenReturn(false);
        when(atletaRepository.existsByCc(any())).thenReturn(false);
        when(escalaoRepository.findById(escalaoId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> atletaService.registar(novo))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão não encontrado.");
    }

    // ------------------------------------------------------------------ atualizar

    @Test
    @DisplayName("atualizar — altera campos editáveis e persiste")
    void atualizar_atletaExiste_atualizaCampos() {
        Atleta dadosNovos = new Atleta();
        dadosNovos.setNome("João Almeida");
        dadosNovos.setEmail("novo@belavida.pt");
        dadosNovos.setDataNascimento(LocalDate.of(2000, 1, 1));
        dadosNovos.setContactoEmergencia("910000000");
        dadosNovos.setDadosMedicos("Nenhum");
        dadosNovos.setEscalao(null);

        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(atletaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Atleta resultado = atletaService.atualizar(atletaId, dadosNovos);

        assertThat(resultado.getNome()).isEqualTo("João Almeida");
        assertThat(resultado.getEmail()).isEqualTo("novo@belavida.pt");
        verify(escalaoRepository, never()).findById(any());
    }

    @Test
    @DisplayName("atualizar — atualiza escalão quando fornecido")
    void atualizar_comNovoEscalao_atualizaEscalao() {
        Escalao novoEscalao = new Escalao();
        UUID novoEscalaoId = UUID.randomUUID();
        novoEscalao.setId(novoEscalaoId);
        novoEscalao.setNome("Seniores");

        Atleta dadosNovos = new Atleta();
        dadosNovos.setNome("João Costa");
        dadosNovos.setEscalao(novoEscalao);

        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(escalaoRepository.findById(novoEscalaoId)).thenReturn(Optional.of(novoEscalao));
        when(atletaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Atleta resultado = atletaService.atualizar(atletaId, dadosNovos);

        assertThat(resultado.getEscalao().getNome()).isEqualTo("Seniores");
    }

    @Test
    @DisplayName("atualizar — lança exceção quando atleta não existe")
    void atualizar_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> atletaService.atualizar(UUID.randomUUID(), new Atleta()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    @Test
    @DisplayName("atualizar — lança exceção quando novo escalão não existe")
    void atualizar_escalaoInexistente_lancaExcecao() {
        Escalao fantasma = new Escalao();
        UUID fantasmaId = UUID.randomUUID();
        fantasma.setId(fantasmaId);

        Atleta dadosNovos = new Atleta();
        dadosNovos.setEscalao(fantasma);

        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(escalaoRepository.findById(fantasmaId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> atletaService.atualizar(atletaId, dadosNovos))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Escalão não encontrado.");
    }

    // ------------------------------------------------------------------ buscarPorId

    @Test
    @DisplayName("buscarPorId — devolve atleta quando existe")
    void buscarPorId_atletaExiste_devolve() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));

        Atleta resultado = atletaService.buscarPorId(atletaId);

        assertThat(resultado.getId()).isEqualTo(atletaId);
    }

    @Test
    @DisplayName("buscarPorId — lança exceção quando atleta não existe")
    void buscarPorId_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> atletaService.buscarPorId(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    // ------------------------------------------------------------------ desativar

    @Test
    @DisplayName("desativar — marca atleta como inativo (soft delete)")
    void desativar_atletaAtivo_ficaInativo() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));

        atletaService.desativar(atletaId);

        assertThat(atletaFixture.getAtivo()).isFalse();
        verify(atletaRepository).save(atletaFixture);
    }

    @Test
    @DisplayName("desativar — lança exceção quando atleta não existe")
    void desativar_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> atletaService.desativar(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");

        verify(atletaRepository, never()).save(any());
    }
}
