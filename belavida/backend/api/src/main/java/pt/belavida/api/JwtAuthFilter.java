package pt.belavida.api;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.repository.UtilizadorRepository;

import java.io.IOException;
import java.util.Base64;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Component
public class JwtAuthFilter extends OncePerRequestFilter {

    private final UtilizadorRepository utilizadorRepository;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public JwtAuthFilter(UtilizadorRepository utilizadorRepository) {
        this.utilizadorRepository = utilizadorRepository;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain chain)
            throws ServletException, IOException {

        String auth = request.getHeader("Authorization");
        if (auth != null && auth.regionMatches(true, 0, "bearer ", 0, 7)) {
            String token = auth.substring(7).trim();
            try {
                String[] parts = token.split("\\.");
                if (parts.length == 3) {
                    byte[] payloadBytes = Base64.getUrlDecoder().decode(parts[1]);
                    JsonNode payload = objectMapper.readTree(payloadBytes);

                    String sub = payload.get("sub").asText();
                    UUID userId = UUID.fromString(sub);

                    Optional<Utilizador> utilizador = utilizadorRepository.findById(userId);
                    utilizador.filter(Utilizador::getAtivo).ifPresent(u -> {
                        String role = "ROLE_" + u.getPerfil().toUpperCase();
                        System.out.println("Auth: userId=" + userId + " perfil=" + u.getPerfil());
                        UsernamePasswordAuthenticationToken authToken =
                            new UsernamePasswordAuthenticationToken(
                                u, null, List.of(new SimpleGrantedAuthority(role)));
                        SecurityContextHolder.getContext().setAuthentication(authToken);
                    });
                }
            } catch (Exception e) {
                System.out.println("Auth filter erro: " + e.getMessage());
            }
        }
        chain.doFilter(request, response);
    }
}
