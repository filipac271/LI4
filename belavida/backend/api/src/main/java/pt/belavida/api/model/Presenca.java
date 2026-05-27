package pt.belavida.api.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "presencas", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"evento_id", "atleta_id"})
})
public class Presenca {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne
    @JoinColumn(name = "evento_id", nullable = false)
    private Evento evento;

    @ManyToOne
    @JoinColumn(name = "atleta_id", nullable = false)
    private Atleta atleta;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private EstadoPresenca estado;

    private String justificacao;

    @Column(name = "criado_em")
    private LocalDate criadoEm;

    // Getters e Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public Evento getEvento() { return evento; }
    public void setEvento(Evento evento) { this.evento = evento; }

    public Atleta getAtleta() { return atleta; }
    public void setAtleta(Atleta atleta) { this.atleta = atleta; }

    public EstadoPresenca getEstado() { return estado; }
    public void setEstado(EstadoPresenca estado) { this.estado = estado; }

    public String getJustificacao() { return justificacao; }
    public void setJustificacao(String justificacao) { this.justificacao = justificacao; }

    public LocalDate getCriadoEm() { return criadoEm; }
    public void setCriadoEm(LocalDate criadoEm) { this.criadoEm = criadoEm; }
}