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
import pt.belavida.api.model.Escalao;
import pt.belavida.api.model.EstadoPresenca;
import pt.belavida.api.model.EstadoQuota;
import pt.belavida.api.model.Presenca;
import pt.belavida.api.model.Quota;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.ConvocatoriaRepository;
import pt.belavida.api.repository.PresencaRepository;
import pt.belavida.api.repository.QuotaRepository;
import pt.belavida.api.repository.ResultadoRepository;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("QuotaService — Testes Unitários")
class QuotaServiceTest {

    @Mock QuotaRepository quotaRepository;
    @Mock AtletaRepository atletaRepository;
    @Mock EmailService emailService;
    @Mock PdfService pdfService;
    @Mock PresencaRepository presencaRepository;
    @Mock ConvocatoriaRepository convocatoriaRepository;
    @Mock ResultadoRepository resultadoRepository;

    @InjectMocks
    QuotaService quotaService;

    private Atleta atletaFixture;
    private Escalao escalaoFixture;
    private UUID atletaId;
    private UUID quotaId;

    @BeforeEach
    void setUp() {
        atletaId = UUID.randomUUID();
        quotaId  = UUID.randomUUID();

        escalaoFixture = new Escalao();
        escalaoFixture.setId(UUID.randomUUID());
        escalaoFixture.setNome("Seniores");

        atletaFixture = new Atleta();
        atletaFixture.setId(atletaId);
        atletaFixture.setNome("Ana Silva");
        atletaFixture.setEmail("ana@belavida.pt");
        atletaFixture.setNif("123456789");
        atletaFixture.setAtivo(true);
        atletaFixture.setEscalao(escalaoFixture);
    }

    // ------------------------------------------------------------------ listarPendentes

    @Test
    @DisplayName("listarPendentes — devolve quotas pendentes e em atraso")
    void listarPendentes_devolvePendentesEAtraso() {
        Quota pendente = quotaComEstado(EstadoQuota.pendente);
        Quota atraso   = quotaComEstado(EstadoQuota.atraso);

        when(quotaRepository.findByEstado(EstadoQuota.pendente)).thenReturn(new ArrayList<>(List.of(pendente)));
        when(quotaRepository.findByEstado(EstadoQuota.atraso)).thenReturn(new ArrayList<>(List.of(atraso)));

        List<Quota> resultado = quotaService.listarPendentes();

        assertThat(resultado).hasSize(2)
            .extracting(Quota::getEstado)
            .containsExactlyInAnyOrder(EstadoQuota.pendente, EstadoQuota.atraso);
    }

    @Test
    @DisplayName("listarPendentes — devolve lista vazia quando não há nenhuma")
    void listarPendentes_semQuotas_devolveLista_Vazia() {
        when(quotaRepository.findByEstado(any())).thenReturn(new ArrayList<>());

        assertThat(quotaService.listarPendentes()).isEmpty();
    }

    // ------------------------------------------------------------------ marcarAtrasosAnteriores

    @Test
    @DisplayName("marcarAtrasosAnteriores — atualiza quotas pendentes de períodos anteriores para atraso")
    void marcarAtrasosAnteriores_atualizaEstado() {
        Quota q1 = quotaComEstado(EstadoQuota.pendente);
        Quota q2 = quotaComEstado(EstadoQuota.pendente);
        when(quotaRepository.findByEstadoAndPeriodoLessThan(EstadoQuota.pendente, "2026-05"))
            .thenReturn(List.of(q1, q2));

        quotaService.marcarAtrasosAnteriores("2026-05");

        assertThat(q1.getEstado()).isEqualTo(EstadoQuota.atraso);
        assertThat(q2.getEstado()).isEqualTo(EstadoQuota.atraso);
        verify(quotaRepository).saveAll(any());
    }

    @Test
    @DisplayName("marcarAtrasosAnteriores — sem quotas em atraso não chama save")
    void marcarAtrasosAnteriores_semQuotas_naoGuarda() {
        when(quotaRepository.findByEstadoAndPeriodoLessThan(any(), any()))
            .thenReturn(List.of());

        quotaService.marcarAtrasosAnteriores("2026-05");

        verify(quotaRepository, never()).save(any());
    }

    // ------------------------------------------------------------------ listarPorAtleta

    @Test
    @DisplayName("listarPorAtleta — devolve histórico de quotas do atleta")
    void listarPorAtleta_atletaExiste_devolveLista() {
        Quota q = quotaComEstado(EstadoQuota.paga);
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(quotaRepository.findByAtleta(atletaFixture)).thenReturn(List.of(q));

        List<Quota> resultado = quotaService.listarPorAtleta(atletaId);

        assertThat(resultado).hasSize(1);
        assertThat(resultado.get(0).getEstado()).isEqualTo(EstadoQuota.paga);
    }

    @Test
    @DisplayName("listarPorAtleta — lança exceção quando atleta não existe")
    void listarPorAtleta_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> quotaService.listarPorAtleta(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    // ------------------------------------------------------------------ criar

    @Test
    @DisplayName("criar — cria quota com valor fornecido e estado pendente")
    void criar_dadosValidos_criaQuota() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(quotaRepository.existsByAtletaAndPeriodo(atletaFixture, "2026-05")).thenReturn(false);
        when(quotaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Quota resultado = quotaService.criar(atletaId, "2026-05", 25.0);

        assertThat(resultado.getEstado()).isEqualTo(EstadoQuota.pendente);
        assertThat(resultado.getValor()).isEqualTo(25.0);
        assertThat(resultado.getPeriodo()).isEqualTo("2026-05");
        assertThat(resultado.getCriadoEm()).isEqualTo(LocalDate.now());
    }

    @Test
    @DisplayName("criar — usa valor padrão quando valor é null")
    void criar_valorNull_usaValorPadrao() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(quotaRepository.existsByAtletaAndPeriodo(any(), any())).thenReturn(false);
        when(quotaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Quota resultado = quotaService.criar(atletaId, "2026-05", null);

        assertThat(resultado.getValor()).isEqualTo(pt.belavida.api.BusinessConstants.QUOTA_VALOR_PADRAO);
    }

    @Test
    @DisplayName("criar — lança exceção quando atleta não existe")
    void criar_atletaInexistente_lancaExcecao() {
        when(atletaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> quotaService.criar(UUID.randomUUID(), "2026-05", 20.0))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Atleta não encontrado.");
    }

    @Test
    @DisplayName("criar — lança exceção quando já existe quota para o mesmo período")
    void criar_quotaDuplicada_lancaExcecao() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(quotaRepository.existsByAtletaAndPeriodo(atletaFixture, "2026-05")).thenReturn(true);

        assertThatThrownBy(() -> quotaService.criar(atletaId, "2026-05", 20.0))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Já existe uma quota para este atleta neste período.");
    }

    // ------------------------------------------------------------------ criarSeNaoExistir

    @Test
    @DisplayName("criarSeNaoExistir — cria quota quando ainda não existe")
    void criarSeNaoExistir_quotaNaoExiste_cria() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(quotaRepository.existsByAtletaAndPeriodo(atletaFixture, "2026-05")).thenReturn(false);

        quotaService.criarSeNaoExistir(atletaId, "2026-05", 50.0);

        verify(quotaRepository).save(any());
    }

    @Test
    @DisplayName("criarSeNaoExistir — não guarda quando quota já existe (sem exceção)")
    void criarSeNaoExistir_quotaJaExiste_naoGuarda() {
        when(atletaRepository.findById(atletaId)).thenReturn(Optional.of(atletaFixture));
        when(quotaRepository.existsByAtletaAndPeriodo(atletaFixture, "2026-05")).thenReturn(true);

        quotaService.criarSeNaoExistir(atletaId, "2026-05", 50.0);

        verify(quotaRepository, never()).save(any());
    }

    // ------------------------------------------------------------------ marcarPaga

    @Test
    @DisplayName("marcarPaga — altera estado para paga e envia email com recibo")
    void marcarPaga_quotaPendente_marcaEEnviaEmail() {
        Quota quota = quotaComEstado(EstadoQuota.pendente);
        quota.setAtleta(atletaFixture);
        quota.setPeriodo("2026-04");
        quota.setValor(20.0);

        when(quotaRepository.findById(quotaId)).thenReturn(Optional.of(quota));
        when(quotaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Quota resultado = quotaService.marcarPaga(quotaId);

        assertThat(resultado.getEstado()).isEqualTo(EstadoQuota.paga);
        assertThat(resultado.getDataPagamento()).isEqualTo(LocalDate.now());
        verify(emailService).enviarRecibo(
            eq("ana@belavida.pt"),
            eq("Ana Silva"),
            eq("123456789"),
            eq("2026-04"),
            eq(20.0),
            anyString()
        );
    }

    @Test
    @DisplayName("marcarPaga — também marca quota em atraso como paga")
    void marcarPaga_quotaEmAtraso_marcaComoPaga() {
        Quota quota = quotaComEstado(EstadoQuota.atraso);
        quota.setAtleta(atletaFixture);
        when(quotaRepository.findById(quotaId)).thenReturn(Optional.of(quota));
        when(quotaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Quota resultado = quotaService.marcarPaga(quotaId);

        assertThat(resultado.getEstado()).isEqualTo(EstadoQuota.paga);
    }

    @Test
    @DisplayName("marcarPaga — lança exceção quando quota não existe")
    void marcarPaga_quotaInexistente_lancaExcecao() {
        when(quotaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> quotaService.marcarPaga(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Quota não encontrada.");
    }

    @Test
    @DisplayName("marcarPaga — lança exceção quando quota já está paga")
    void marcarPaga_quotaJaPaga_lancaExcecao() {
        Quota quota = quotaComEstado(EstadoQuota.paga);
        when(quotaRepository.findById(quotaId)).thenReturn(Optional.of(quota));

        assertThatThrownBy(() -> quotaService.marcarPaga(quotaId))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Esta quota já se encontra paga.");

        verify(quotaRepository, never()).save(any());
        verify(emailService, never()).enviarRecibo(any(), any(), any(), any(), any(), any());
    }

    // ------------------------------------------------------------------ registarNotificacao

    @Test
    @DisplayName("registarNotificacao — envia email e regista data de notificação")
    void registarNotificacao_quotaExiste_enviaEmail() {
        Quota quota = quotaComEstado(EstadoQuota.pendente);
        quota.setAtleta(atletaFixture);
        quota.setPeriodo("2026-04");

        when(quotaRepository.findById(quotaId)).thenReturn(Optional.of(quota));
        when(quotaRepository.save(any())).thenAnswer(inv -> inv.getArgument(0));

        Quota resultado = quotaService.registarNotificacao(quotaId);

        assertThat(resultado.getNotificadoEm()).isEqualTo(LocalDate.now());
        verify(emailService).enviarCobranca("ana@belavida.pt", "Ana Silva", "2026-04");
    }

    @Test
    @DisplayName("registarNotificacao — lança exceção quando quota não existe")
    void registarNotificacao_quotaInexistente_lancaExcecao() {
        when(quotaRepository.findById(any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> quotaService.registarNotificacao(UUID.randomUUID()))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessage("Quota não encontrada.");
    }

    // ------------------------------------------------------------------ gerarRelatorioPerformance

    @Test
    @DisplayName("gerarRelatorioPerformance — calcula assiduidade 50% quando 1 presente e 1 falta")
    void gerarRelatorioPerformance_comPresencas_calculaAssiduidade50() {
        Presenca presente = new Presenca(); presente.setEstado(EstadoPresenca.presente);
        Presenca faltou   = new Presenca(); faltou.setEstado(EstadoPresenca.falta);

        when(atletaRepository.findByAtivo(true)).thenReturn(List.of(atletaFixture));
        when(presencaRepository.findByAtleta(atletaFixture)).thenReturn(List.of(presente, faltou));
        when(convocatoriaRepository.findByAtleta(atletaFixture)).thenReturn(List.of(new Convocatoria()));
        when(resultadoRepository.findAll()).thenReturn(List.of());
        when(pdfService.gerarRelatorioPerformance(any(), any(), any())).thenReturn(new byte[]{1, 2, 3});

        byte[] pdf = quotaService.gerarRelatorioPerformance();

        assertThat(pdf).isNotEmpty();
        verify(pdfService).gerarRelatorioPerformance(
            argThat(lista -> {
                Map<String, Object> dado = lista.get(0);
                return (int) dado.get("assiduidade") == 50
                    && (int) dado.get("convocacoes") == 1;
            }),
            any(),
            any()
        );
    }

    @Test
    @DisplayName("gerarRelatorioPerformance — atleta sem presenças tem assiduidade 0%")
    void gerarRelatorioPerformance_semPresencas_assiduidadeZero() {
        when(atletaRepository.findByAtivo(true)).thenReturn(List.of(atletaFixture));
        when(presencaRepository.findByAtleta(atletaFixture)).thenReturn(List.of());
        when(convocatoriaRepository.findByAtleta(atletaFixture)).thenReturn(List.of());
        when(resultadoRepository.findAll()).thenReturn(List.of());
        when(pdfService.gerarRelatorioPerformance(any(), any(), any())).thenReturn(new byte[0]);

        quotaService.gerarRelatorioPerformance();

        verify(pdfService).gerarRelatorioPerformance(
            argThat(lista -> (int) lista.get(0).get("assiduidade") == 0),
            any(),
            any()
        );
    }

    @Test
    @DisplayName("gerarRelatorioPerformance — sem atletas ativos gera PDF com listas vazias")
    void gerarRelatorioPerformance_semAtletas_listaVazia() {
        when(atletaRepository.findByAtivo(true)).thenReturn(List.of());
        when(resultadoRepository.findAll()).thenReturn(List.of());
        when(pdfService.gerarRelatorioPerformance(any(), any(), any())).thenReturn(new byte[0]);

        quotaService.gerarRelatorioPerformance();

        verify(pdfService).gerarRelatorioPerformance(
            argThat(List::isEmpty),
            argThat(List::isEmpty),
            argThat(List::isEmpty)
        );
    }

    // ------------------------------------------------------------------ gerarRelatorioMensal

    @Test
    @DisplayName("gerarRelatorioMensal — filtra quotas pelo período e gera PDF")
    void gerarRelatorioMensal_comQuotas_filtraPeriodoEGeraPdf() {
        Quota q1 = quotaComEstado(EstadoQuota.paga);     q1.setAtleta(atletaFixture); q1.setPeriodo("2026-04");
        Quota q2 = quotaComEstado(EstadoQuota.pendente); q2.setAtleta(atletaFixture); q2.setPeriodo("2026-03");

        when(quotaRepository.findAll()).thenReturn(List.of(q1, q2));
        when(pdfService.gerarRelatorioFinanceiro(eq("2026-04"), any())).thenReturn(new byte[]{5});

        byte[] pdf = quotaService.gerarRelatorioMensal("2026-04");

        assertThat(pdf).isNotEmpty();
        verify(pdfService).gerarRelatorioFinanceiro(eq("2026-04"), argThat(lista -> lista.size() == 1));
    }

    @Test
    @DisplayName("gerarRelatorioMensal — período sem quotas gera PDF com lista vazia")
    void gerarRelatorioMensal_semQuotasNoPeriodo_listaVazia() {
        when(quotaRepository.findAll()).thenReturn(List.of());
        when(pdfService.gerarRelatorioFinanceiro(any(), any())).thenReturn(new byte[0]);

        quotaService.gerarRelatorioMensal("2026-06");

        verify(pdfService).gerarRelatorioFinanceiro(eq("2026-06"), argThat(List::isEmpty));
    }

    // ------------------------------------------------------------------ helpers

    private Quota quotaComEstado(EstadoQuota estado) {
        Quota q = new Quota();
        q.setId(quotaId);
        q.setEstado(estado);
        q.setValor(pt.belavida.api.BusinessConstants.QUOTA_VALOR_PADRAO);
        q.setPeriodo("2026-04");
        return q;
    }
}
