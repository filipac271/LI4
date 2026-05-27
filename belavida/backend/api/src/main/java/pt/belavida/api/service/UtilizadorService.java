package pt.belavida.api.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestTemplate;
import pt.belavida.api.model.PerfilUtilizador;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.repository.UtilizadorRepository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class UtilizadorService {

    private static final Logger log = LoggerFactory.getLogger(UtilizadorService.class);

    @Value("${supabase.url}")
    private String supabaseUrl;

    @Value("${supabase.service-role-key}")
    private String serviceRoleKey;

    private final UtilizadorRepository utilizadorRepository;
    private final RestTemplate restTemplate = new RestTemplate();

    public UtilizadorService(UtilizadorRepository utilizadorRepository) {
        this.utilizadorRepository = utilizadorRepository;
    }

    public List<Utilizador> listar() {
        return utilizadorRepository.findAll();
    }

    public Utilizador criar(String nome, String email, String password, String perfil) {
        if (utilizadorRepository.existsByEmail(email)) {
            throw new IllegalArgumentException("Já existe um utilizador com este e-mail.");
        }
        PerfilUtilizador perfilEnum;
        try {
            perfilEnum = PerfilUtilizador.valueOf(perfil);
        } catch (IllegalArgumentException | NullPointerException e) {
            throw new IllegalArgumentException("Perfil inválido. Use 'staff' ou 'treinador'.");
        }
        if (perfilEnum == PerfilUtilizador.diretor) {
            throw new IllegalArgumentException("Perfil inválido. Use 'staff' ou 'treinador'.");
        }

        HttpHeaders headers = new HttpHeaders();
        headers.set("Authorization", "Bearer " + serviceRoleKey);
        headers.set("apikey", serviceRoleKey);
        headers.setContentType(MediaType.APPLICATION_JSON);

        Map<String, Object> body = new HashMap<>();
        body.put("email", email);
        body.put("password", password);
        body.put("email_confirm", true);

        try {
            ResponseEntity<Map<String, Object>> response = restTemplate.exchange(
                supabaseUrl + "/auth/v1/admin/users",
                HttpMethod.POST,
                new HttpEntity<>(body, headers),
                new org.springframework.core.ParameterizedTypeReference<Map<String, Object>>() {}
            );

            String userId = (String) response.getBody().get("id");

            Utilizador utilizador = new Utilizador();
            utilizador.setId(UUID.fromString(userId));
            utilizador.setNome(nome);
            utilizador.setEmail(email);
            utilizador.setPerfil(perfilEnum);
            utilizador.setAtivo(true);

            return utilizadorRepository.save(utilizador);

        } catch (HttpClientErrorException e) {
            log.warn("Erro ao criar conta no Supabase (status {}): {}", e.getStatusCode(), e.getResponseBodyAsString());
            if (e.getStatusCode().value() == 422) {
                throw new IllegalArgumentException("O e-mail já está registado no sistema de autenticação.");
            }
            throw new IllegalArgumentException("Não foi possível criar a conta. Tente novamente.");
        }
    }

    @Transactional
    public Utilizador desativar(UUID id) {
        Utilizador u = utilizadorRepository.findById(id)
            .orElseThrow(() -> new IllegalArgumentException("Utilizador não encontrado."));
        u.setAtivo(false);
        return utilizadorRepository.save(u);
    }
}
