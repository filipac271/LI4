package pt.belavida.api.model;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import com.fasterxml.jackson.annotation.JsonProperty;



@Entity
@Table(name = "resultados")
public class Resultado {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne
    @JoinColumn(name = "evento_id", nullable = false, unique = true)
    private Evento evento;

    @Column(name = "sets_belavida", nullable = false)
    private int setsBelavida;

    @Column(name = "sets_adversario", nullable = false)
    private int setsAdversario;

    @Column(name = "criado_em")
    private LocalDate criadoEm;

        // No campo sets:
    @JsonProperty("sets")
    @OneToMany(mappedBy = "resultado", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<SetJogo> sets;

    // Getters e Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public Evento getEvento() { return evento; }
    public void setEvento(Evento evento) { this.evento = evento; }

    public int getSetsBelavida() { return setsBelavida; }
    public void setSetsBelavida(int setsBelavida) { this.setsBelavida = setsBelavida; }

    public int getSetsAdversario() { return setsAdversario; }
    public void setSetsAdversario(int setsAdversario) { this.setsAdversario = setsAdversario; }

    public LocalDate getCriadoEm() { return criadoEm; }
    public void setCriadoEm(LocalDate criadoEm) { this.criadoEm = criadoEm; }

    public List<SetJogo> getSets() { return sets; }
    public void setSets(List<SetJogo> sets) { this.sets = sets; }
}