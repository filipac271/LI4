package pt.belavida.api.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "atletas")
public class Atleta {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @NotBlank
    @Column(nullable = false)
    private String nome;

    @NotNull
    @Column(name = "data_nascimento", nullable = false)
    private LocalDate dataNascimento;

    @NotBlank
    @Column(nullable = false, unique = true)
    private String cc;

    @NotBlank
    @Column(nullable = false, unique = true)
    private String nif;

    @Email @NotBlank
    @Column(nullable = false)
    private String email;

    @NotBlank
    @Column(name = "contacto_emergencia", nullable = false)
    private String contactoEmergencia;

    @Column(name = "dados_medicos")
    private String dadosMedicos;

    @Column(nullable = false)
    private Boolean ativo = true;

    @Column(name = "criado_em")
    private LocalDate criadoEm;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "escalao_id", nullable = false)
    private Escalao escalao;

    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }

    public LocalDate getDataNascimento() { return dataNascimento; }
    public void setDataNascimento(LocalDate dataNascimento) { this.dataNascimento = dataNascimento; }

    public String getCc() { return cc; }
    public void setCc(String cc) { this.cc = cc; }

    public String getNif() { return nif; }
    public void setNif(String nif) { this.nif = nif; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getContactoEmergencia() { return contactoEmergencia; }
    public void setContactoEmergencia(String contactoEmergencia) { this.contactoEmergencia = contactoEmergencia; }

    public String getDadosMedicos() { return dadosMedicos; }
    public void setDadosMedicos(String dadosMedicos) { this.dadosMedicos = dadosMedicos; }

    public Boolean getAtivo() { return ativo; }
    public void setAtivo(Boolean ativo) { this.ativo = ativo; }

    public LocalDate getCriadoEm() { return criadoEm; }
    public void setCriadoEm(LocalDate criadoEm) { this.criadoEm = criadoEm; }

    public Escalao getEscalao() { return escalao; }
    public void setEscalao(Escalao escalao) { this.escalao = escalao; }
}
