package pt.belavida.api;

import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.source.ImmutableJWKSet;
import com.nimbusds.jose.proc.JWSVerificationKeySelector;
import com.nimbusds.jose.proc.SecurityContext;
import com.nimbusds.jwt.proc.DefaultJWTProcessor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.web.BearerTokenResolver;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import pt.belavida.api.repository.UtilizadorRepository;

import java.text.ParseException;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    // Chave pública EC do Supabase (extraída do endpoint JWKS)
    private static final String SUPABASE_JWKS = """
        {"keys":[{
            "alg":"ES256","crv":"P-256","ext":true,
            "key_ops":["verify"],
            "kid":"1d7be3bc-6efd-4920-886b-ec04bc50b631",
            "kty":"EC","use":"sig",
            "x":"Oujqm5cu8RZtTOn3-YlhaVpW-FFmW48TS1ydP-QecwM",
            "y":"xJaljs1siZay8IKSJqyBtKaemjcuePMI-HkC0s3Tkk0"
        }]}
    """;

    private final UtilizadorRepository utilizadorRepository;

    public SecurityConfig(UtilizadorRepository utilizadorRepository) {
        this.utilizadorRepository = utilizadorRepository;
    }

    @Bean
    public JwtDecoder jwtDecoder() throws ParseException {
        JWKSet jwkSet = JWKSet.parse(SUPABASE_JWKS);
        ImmutableJWKSet<SecurityContext> jwkSource = new ImmutableJWKSet<>(jwkSet);

        JWSVerificationKeySelector<SecurityContext> keySelector =
            new JWSVerificationKeySelector<>(JWSAlgorithm.ES256, jwkSource);

        DefaultJWTProcessor<SecurityContext> processor = new DefaultJWTProcessor<>();
        processor.setJWSKeySelector(keySelector);

        return new NimbusJwtDecoder(processor);
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOrigins(List.of("http://localhost:5173"));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }

    @Bean
    public BearerTokenResolver bearerTokenResolver() {
        return request -> {
            String authorization = request.getHeader("Authorization");
            if (authorization != null && authorization.regionMatches(true, 0, "bearer ", 0, 7)) {
                String token = authorization.substring(7).trim();
                return token.isEmpty() ? null : token;
            }
            return null;
        };
    }

    private JwtAuthenticationConverter jwtAuthenticationConverter() {
        JwtAuthenticationConverter converter = new JwtAuthenticationConverter();
        converter.setJwtGrantedAuthoritiesConverter((Jwt jwt) -> {
            UUID userId = UUID.fromString(jwt.getSubject());
            Collection<GrantedAuthority> roles = utilizadorRepository.findById(userId)
                .filter(u -> u.getAtivo())
                .map(u -> List.<GrantedAuthority>of(
                    new SimpleGrantedAuthority("ROLE_" + u.getPerfil().toUpperCase())
                ))
                .orElse(List.of());
            System.out.println("JWT userId=" + userId + " -> roles=" + roles);
            return roles;
        });
        return converter;
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .cors(cors -> cors.configurationSource(corsConfigurationSource()))
            .csrf(csrf -> csrf.disable())
            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
            )
            .authorizeHttpRequests(auth -> auth

                // Permitir preflight CORS
                .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()

                // Atletas
                .requestMatchers(HttpMethod.GET, "/api/atletas/**").hasAnyRole("DIRETOR", "STAFF", "TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/atletas/**").hasAnyRole("DIRETOR", "STAFF")
                .requestMatchers(HttpMethod.PUT, "/api/atletas/**").hasAnyRole("DIRETOR", "STAFF")
                .requestMatchers(HttpMethod.DELETE, "/api/atletas/**").hasAnyRole("DIRETOR", "STAFF")

                // Quotas
                .requestMatchers("/api/quotas/**").hasAnyRole("DIRETOR", "STAFF")

                // Utilizadores
                .requestMatchers("/api/utilizadores/**").hasRole("DIRETOR")

                // Eventos
                .requestMatchers(HttpMethod.GET, "/api/eventos/**").hasAnyRole("DIRETOR", "STAFF", "TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.DELETE, "/api/eventos/**").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/presencas").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/convocatoria").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/notificar").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/resultado").hasRole("TREINADOR")

                .anyRequest().authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2
                .bearerTokenResolver(bearerTokenResolver())
                .jwt(jwt -> jwt.jwtAuthenticationConverter(jwtAuthenticationConverter()))
            );

        return http.build();
    }
}
