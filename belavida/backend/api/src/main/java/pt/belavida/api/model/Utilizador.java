package pt.belavida.api.model;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Table(name = "utilizadores")
public class Utilizador {

    @Id
    private UUID id;

    @Column(nullable = false)
    private String nome;

    @Column(nullable = false, unique = true)
    private String email;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private PerfilUtilizador perfil;

    @Column(nullable = false)
    private Boolean ativo = true;

    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public PerfilUtilizador getPerfil() { return perfil; }
    public void setPerfil(PerfilUtilizador perfil) { this.perfil = perfil; }

    public Boolean getAtivo() { return ativo; }
    public void setAtivo(Boolean ativo) { this.ativo = ativo; }
}