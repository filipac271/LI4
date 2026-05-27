package pt.belavida.api;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.List;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final JwtAuthFilter jwtAuthFilter;

    @Value("${cors.allowed-origin:http://localhost:5173}")
    private String corsAllowedOrigin;

    public SecurityConfig(JwtAuthFilter jwtAuthFilter) {
        this.jwtAuthFilter = jwtAuthFilter;
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOrigins(List.of(corsAllowedOrigin));
        config.setAllowedMethods(List.of("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .cors(cors -> cors.configurationSource(corsConfigurationSource()))
            .csrf(csrf -> csrf.disable())
            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
            )
            .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class)
            .authorizeHttpRequests(auth -> auth

                // Permitir preflight CORS
                .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()

                // Escalões
                .requestMatchers(HttpMethod.GET, "/api/escaloes/**").hasAnyRole("DIRETOR", "STAFF", "TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/escaloes/**").hasAnyRole("DIRETOR", "STAFF")
                .requestMatchers(HttpMethod.PUT, "/api/escaloes/**").hasAnyRole("DIRETOR", "STAFF")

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
                .requestMatchers(HttpMethod.PUT, "/api/eventos/**").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.DELETE, "/api/eventos/**").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/presencas").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/convocatoria").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/notificar").hasRole("TREINADOR")
                .requestMatchers(HttpMethod.POST, "/api/eventos/*/resultado").hasRole("TREINADOR")

                .anyRequest().authenticated()
            )
            .exceptionHandling(ex -> ex
                .authenticationEntryPoint((request, response, authException) ->
                    response.sendError(401, "Não autenticado."))
            );

        return http.build();
    }
}
