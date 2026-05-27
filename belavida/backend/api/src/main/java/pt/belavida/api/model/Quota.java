package pt.belavida.api.model;

import jakarta.persistence.*;
import pt.belavida.api.BusinessConstants;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "quotas", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"atleta_id", "periodo"})
})
public class Quota {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne
    @JoinColumn(name = "atleta_id", nullable = false)
    private Atleta atleta;

    @Column(nullable = false)
    private String periodo;

    @Column(nullable = false)
    private Double valor = BusinessConstants.QUOTA_VALOR_PADRAO;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private EstadoQuota estado = EstadoQuota.pendente;

    @Column(name = "data_pagamento")
    private LocalDate dataPagamento;

    @Column(name = "notificado_em")
    private LocalDate notificadoEm;

    @Column(name = "criado_em")
    private LocalDate criadoEm;

    // Getters e Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public Atleta getAtleta() { return atleta; }
    public void setAtleta(Atleta atleta) { this.atleta = atleta; }

    public String getPeriodo() { return periodo; }
    public void setPeriodo(String periodo) { this.periodo = periodo; }

    public Double getValor() { return valor; }
    public void setValor(Double valor) { this.valor = valor; }

    public EstadoQuota getEstado() { return estado; }
    public void setEstado(EstadoQuota estado) { this.estado = estado; }

    public LocalDate getDataPagamento() { return dataPagamento; }
    public void setDataPagamento(LocalDate dataPagamento) { this.dataPagamento = dataPagamento; }

    public LocalDate getNotificadoEm() { return notificadoEm; }
    public void setNotificadoEm(LocalDate notificadoEm) { this.notificadoEm = notificadoEm; }

    public LocalDate getCriadoEm() { return criadoEm; }
    public void setCriadoEm(LocalDate criadoEm) { this.criadoEm = criadoEm; }
}