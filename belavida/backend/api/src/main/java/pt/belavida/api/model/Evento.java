package pt.belavida.api.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

@Entity
@Table(name = "eventos")
public class Evento {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TipoEvento tipo;

    @NotNull
    @Column(nullable = false)
    private LocalDate data;

    @NotNull
    @Column(nullable = false)
    private LocalTime hora;

    @NotBlank
    @Column(nullable = false)
    private String local;

    private String adversario;

    @Column(name = "criado_em")
    private LocalDate criadoEm;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "escalao_id", nullable = false)
    private Escalao escalao;

    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public TipoEvento getTipo() { return tipo; }
    public void setTipo(TipoEvento tipo) { this.tipo = tipo; }

    public LocalDate getData() { return data; }
    public void setData(LocalDate data) { this.data = data; }

    public LocalTime getHora() { return hora; }
    public void setHora(LocalTime hora) { this.hora = hora; }

    public String getLocal() { return local; }
    public void setLocal(String local) { this.local = local; }

    public String getAdversario() { return adversario; }
    public void setAdversario(String adversario) { this.adversario = adversario; }

    public LocalDate getCriadoEm() { return criadoEm; }
    public void setCriadoEm(LocalDate criadoEm) { this.criadoEm = criadoEm; }

    public Escalao getEscalao() { return escalao; }
    public void setEscalao(Escalao escalao) { this.escalao = escalao; }
}
