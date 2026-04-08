// package pt.belavida.api;

// import io.jsonwebtoken.Claims;
// import io.jsonwebtoken.Jwts;
// import jakarta.servlet.FilterChain;
// import jakarta.servlet.ServletException;
// import jakarta.servlet.http.HttpServletRequest;
// import jakarta.servlet.http.HttpServletResponse;
// import org.springframework.beans.factory.annotation.Value;
// import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
// import org.springframework.security.core.authority.SimpleGrantedAuthority;
// import org.springframework.security.core.context.SecurityContextHolder;
// import org.springframework.stereotype.Component;
// import org.springframework.web.filter.OncePerRequestFilter;
// import pt.belavida.api.model.Utilizador;
// import pt.belavida.api.repository.UtilizadorRepository;

// import java.io.IOException;
// import java.util.List;
// import java.util.Optional;

// @Component
// public class JwtAuthFilter extends OncePerRequestFilter {

//     @Value("${supabase.jwt.secret}")
//     private String jwtSecret;

//     private final UtilizadorRepository utilizadorRepository;

//     public JwtAuthFilter(UtilizadorRepository utilizadorRepository) {
//         this.utilizadorRepository = utilizadorRepository;
//     }

//     @Override
//     protected void doFilterInternal(HttpServletRequest request,
//                                     HttpServletResponse response,
//                                     FilterChain filterChain)
//             throws ServletException, IOException {

//         String authHeader = request.getHeader("Authorization");

//         if (authHeader == null || !authHeader.startsWith("Bearer ")) {
//             filterChain.doFilter(request, response);
//             return;
//         }

//         String token = authHeader.substring(7);

//         try {
//             byte[] keyBytes = java.util.Base64.getUrlDecoder().decode(jwtSecret);        
//             Claims claims = Jwts.parserBuilder()
//                     .setSigningKey(keyBytes)
//                     .build()
//                     .parseClaimsJws(token)
//                     .getBody();
        
//             String userId = claims.getSubject();
//             System.out.println("JWT válido para userId: " + userId);
        
//             Optional<Utilizador> utilizador = utilizadorRepository.findById(userId);
        
//             if (utilizador.isPresent()) {
//                 System.out.println("Utilizador encontrado: " + utilizador.get().getNome() + " | Perfil: " + utilizador.get().getPerfil() + " | Ativo: " + utilizador.get().getAtivo());
        
//                 if (utilizador.get().getAtivo()) {
//                     String perfil = utilizador.get().getPerfil();
//                     String role = "ROLE_" + perfil.toUpperCase();
//                     System.out.println("Atribuindo role: " + role);
        
//                     UsernamePasswordAuthenticationToken auth =
//                             new UsernamePasswordAuthenticationToken(
//                                     utilizador.get(),
//                                     null,
//                                     List.of(new SimpleGrantedAuthority(role))
//                             );
        
//                     SecurityContextHolder.getContext().setAuthentication(auth);
//                 }
//             } else {
//                 System.out.println("Utilizador NÃO encontrado para id: " + userId);
//             }
        
//         } catch (Exception e) {
//             System.out.println("Erro JWT: " + e.getMessage());
//             response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
//             response.getWriter().write("Token inválido ou expirado.");
//             return;
//         }

//         filterChain.doFilter(request, response);
//     }
// }