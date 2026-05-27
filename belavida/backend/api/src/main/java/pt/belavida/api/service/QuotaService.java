package pt.belavida.api.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import pt.belavida.api.BusinessConstants;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.EstadoPresenca;
import pt.belavida.api.model.EstadoQuota;
import pt.belavida.api.model.Convocatoria;
import pt.belavida.api.model.Presenca;
import pt.belavida.api.model.Quota;
import pt.belavida.api.repository.AtletaRepository;
import pt.belavida.api.repository.ConvocatoriaRepository;
import pt.belavida.api.repository.PresencaRepository;
import pt.belavida.api.repository.QuotaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class QuotaService {

    private final QuotaRepository quotaRepository;
    private final AtletaRepository atletaRepository;
    private final EmailService emailService;
    private final PdfService pdfService;
    private final PresencaRepository presencaRepository;
    private final ConvocatoriaRepository convocatoriaRepository;

    public QuotaService(QuotaRepository quotaRepository,
                        AtletaRepository atletaRepository,
                        EmailService emailService,
                        PdfService pdfService,
                        PresencaRepository presencaRepository,
                        ConvocatoriaRepository convocatoriaRepository) {
        this.quotaRepository = quotaRepository;
        this.atletaRepository = atletaRepository;
        this.emailService = emailService;
        this.pdfService = pdfService;
        this.presencaRepository = presencaRepository;
        this.convocatoriaRepository = convocatoriaRepository;
    }

    @Transactional(readOnly = true)
    public List<Quota> listarPendentes() {
        List<Quota> pendentes = quotaRepository.findByEstado(EstadoQuota.pendente);
        List<Quota> atraso = quotaRepository.findByEstado(EstadoQuota.atraso);
        pendentes.addAll(atraso);
        return pendentes;
    }

    @Transactional
    public void marcarAtrasosAnteriores(String periodoAtual) {
        List<Quota> emAtraso = quotaRepository.findByEstadoAndPeriodoLessThan(EstadoQuota.pendente, periodoAtual);
        emAtraso.forEach(q -> q.setEstado(EstadoQuota.atraso));
        quotaRepository.saveAll(emAtraso);
    }

    public List<Quota> listarPorAtleta(UUID atletaId) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));
        return quotaRepository.findByAtleta(atleta);
    }

    @Transactional
    public Quota criar(UUID atletaId, String periodo, Double valor) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

        if (quotaRepository.existsByAtletaAndPeriodo(atleta, periodo)) {
            throw new IllegalArgumentException("Já existe uma quota para este atleta neste período.");
        }

        Quota quota = new Quota();
        quota.setAtleta(atleta);
        quota.setPeriodo(periodo);
        quota.setValor(valor != null ? valor : BusinessConstants.QUOTA_VALOR_PADRAO);
        quota.setEstado(EstadoQuota.pendente);
        quota.setCriadoEm(LocalDate.now());

        return quotaRepository.save(quota);
    }

    /**
     * Cria a quota apenas se ainda não existir para este atleta e período.
     * Usado pelo scheduler — não lança exceção se já existir (comportamento esperado).
     */
    @Transactional
    public void criarSeNaoExistir(UUID atletaId, String periodo, Double valor) {
        Atleta atleta = atletaRepository.findById(atletaId)
            .orElseThrow(() -> new IllegalArgumentException("Atleta não encontrado."));

        if (quotaRepository.existsByAtletaAndPeriodo(atleta, periodo)) {
            return;
        }

        Quota quota = new Quota();
        quota.setAtleta(atleta);
        quota.setPeriodo(periodo);
        quota.setValor(valor != null ? valor : BusinessConstants.QUOTA_VALOR_PADRAO);
        quota.setEstado(EstadoQuota.pendente);
        quota.setCriadoEm(LocalDate.now());

        quotaRepository.save(quota);
    }

    @Transactional
    public Quota marcarPaga(UUID id) {
        Quota quota = quotaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Quota não encontrada."));
    
        if (quota.getEstado() == EstadoQuota.paga) {
            throw new IllegalArgumentException("Esta quota já se encontra paga.");
        }

        quota.setEstado(EstadoQuota.paga);
        quota.setDataPagamento(LocalDate.now());
        Quota quotaAtualizada = quotaRepository.save(quota);
    
        // Enviar recibo por email com PDF em anexo
        emailService.enviarRecibo(
            quota.getAtleta().getEmail(),
            quota.getAtleta().getNome(),
            quota.getAtleta().getNif(),
            quota.getPeriodo(),
            quota.getValor(),
            LocalDate.now().toString()
        );
    
        return quotaAtualizada;
    }

    @Transactional
    public Quota registarNotificacao(UUID id) {
        Quota quota = quotaRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Quota não encontrada."));

        quota.setNotificadoEm(LocalDate.now());
        Quota saved = quotaRepository.save(quota);

        emailService.enviarCobranca(
            quota.getAtleta().getEmail(),
            quota.getAtleta().getNome(),
            quota.getPeriodo()
        );

        return saved;
    }

    public List<Quota> listarTodas() {
        return quotaRepository.findAll();
    }

    public byte[] gerarRelatorioPerformance() {
        List<Atleta> atletas = atletaRepository.findByAtivo(true);
        
        
        
        
        
        List<Map<String, Object>> dadosPerformance = atletas.stream()
            .map(a -> {
                List<Presenca> presencas = presencaRepository.findByAtleta(a);
                long total = presencas.size();
                long presentes = presencas.stream()
                    .filter(p -> p.getEstado() == EstadoPresenca.presente).count();
                int assiduidade = total == 0 ? 0 : (int) Math.round((double) presentes / total * 100);
                List<Convocatoria> convocatorias = convocatoriaRepository.findByAtleta(a);
                Map<String, Object> map = new java.util.HashMap<>();
                map.put("nome", a.getNome());
                map.put("assiduidade", assiduidade);
                map.put("convocacoes", convocatorias.size());
                return map;
            })
            .collect(java.util.stream.Collectors.toList());
    
        return pdfService.gerarRelatorioPerformance(dadosPerformance);
    }

    public byte[] gerarRelatorioMensal(String periodo) {
        List<Quota> todasQuotas = quotaRepository.findAll();
        List<Map<String, Object>> dadosFinanceiros = todasQuotas.stream()
            .filter(q -> q.getPeriodo().equals(periodo))
            .map(q -> {
                Map<String, Object> map = new java.util.HashMap<>();
                map.put("nome", q.getAtleta().getNome());
                map.put("periodo", q.getPeriodo());
                map.put("estado", q.getEstado().name());
                map.put("valor", q.getValor());
                return map;
            })
            .collect(java.util.stream.Collectors.toList());
    
        return pdfService.gerarRelatorioFinanceiro(periodo, dadosFinanceiros);
    }
}