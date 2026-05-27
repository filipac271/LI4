package pt.belavida.api;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import pt.belavida.api.model.Utilizador;
import pt.belavida.api.repository.UtilizadorRepository;

import java.io.IOException;
import java.math.BigInteger;
import java.net.URL;
import java.security.AlgorithmParameters;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.spec.ECGenParameterSpec;
import java.security.spec.ECParameterSpec;
import java.security.spec.ECPoint;
import java.security.spec.ECPublicKeySpec;
import java.util.Base64;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Component
public class JwtAuthFilter extends OncePerRequestFilter {

    private static final Logger log = LoggerFactory.getLogger(JwtAuthFilter.class);

    private final UtilizadorRepository utilizadorRepository;
    private final PublicKey verifyKey;

    public JwtAuthFilter(UtilizadorRepository utilizadorRepository,
                         @Value("${supabase.url}") String supabaseUrl) {
        this.utilizadorRepository = utilizadorRepository;
        PublicKey key;
        try {
            key = fetchPublicKey(supabaseUrl);
        } catch (Exception e) {
            log.warn("Não foi possível obter a chave pública do Supabase — JWT desativado: {}", e.getMessage());
            key = null;
        }
        this.verifyKey = key;
    }

    private static PublicKey fetchPublicKey(String supabaseUrl) throws Exception {
        String jwksUrl = supabaseUrl + "/auth/v1/.well-known/jwks.json";
        JsonNode jwks = new ObjectMapper().readTree(new URL(jwksUrl));
        JsonNode key = jwks.get("keys").get(0);

        BigInteger x = new BigInteger(1, Base64.getUrlDecoder().decode(key.get("x").asText()));
        BigInteger y = new BigInteger(1, Base64.getUrlDecoder().decode(key.get("y").asText()));

        AlgorithmParameters params = AlgorithmParameters.getInstance("EC");
        params.init(new ECGenParameterSpec("secp256r1"));
        ECParameterSpec ecSpec = params.getParameterSpec(ECParameterSpec.class);

        ECPublicKeySpec keySpec = new ECPublicKeySpec(new ECPoint(x, y), ecSpec);
        return KeyFactory.getInstance("EC").generatePublic(keySpec);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain chain)
            throws ServletException, IOException {

        if (verifyKey == null) {
            chain.doFilter(request, response);
            return;
        }
        String auth = request.getHeader("Authorization");
        if (auth != null && auth.regionMatches(true, 0, "bearer ", 0, 7)) {
            String token = auth.substring(7).trim();
            try {
                Claims claims = Jwts.parser()
                        .verifyWith(verifyKey)
                        .build()
                        .parseSignedClaims(token)
                        .getPayload();

                UUID userId = UUID.fromString(claims.getSubject());

                Optional<Utilizador> utilizador = utilizadorRepository.findById(userId);
                utilizador.filter(Utilizador::getAtivo).ifPresent(u -> {
                    String role = "ROLE_" + u.getPerfil().name().toUpperCase();
                    UsernamePasswordAuthenticationToken authToken =
                            new UsernamePasswordAuthenticationToken(
                                    u, null, List.of(new SimpleGrantedAuthority(role)));
                    SecurityContextHolder.getContext().setAuthentication(authToken);
                });
            } catch (JwtException e) {
                log.warn("Token JWT rejeitado: {}", e.getMessage());
            }
        }
        chain.doFilter(request, response);
    }
}
