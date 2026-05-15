package pt.belavida.api.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestTemplate;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.repository.UtilizadorRepository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class UtilizadorService {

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
        if (!perfil.equals("staff") && !perfil.equals("treinador")) {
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
            utilizador.setPerfil(perfil);
            utilizador.setAtivo(true);

            return utilizadorRepository.save(utilizador);

        } catch (HttpClientErrorException e) {
            throw new IllegalArgumentException("Erro ao criar conta no Supabase: " + e.getResponseBodyAsString());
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
