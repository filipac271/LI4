package pt.belavida.api.model;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Table(name = "sets_jogo")
public class SetJogo {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne
    @JoinColumn(name = "resultado_id", nullable = false)
    private Resultado resultado;

    @Column(name = "numero_set", nullable = false)
    private int numeroSet;

    @Column(name = "pontos_belavida", nullable = false)
    private int pontosBelavida;

    @Column(name = "pontos_adversario", nullable = false)
    private int pontosAdversario;

    // Getters e Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public Resultado getResultado() { return resultado; }
    public void setResultado(Resultado resultado) { this.resultado = resultado; }

    public int getNumeroSet() { return numeroSet; }
    public void setNumeroSet(int numeroSet) { this.numeroSet = numeroSet; }

    public int getPontosBelavida() { return pontosBelavida; }
    public void setPontosBelavida(int pontosBelavida) { this.pontosBelavida = pontosBelavida; }

    public int getPontosAdversario() { return pontosAdversario; }
    public void setPontosAdversario(int pontosAdversario) { this.pontosAdversario = pontosAdversario; }
}