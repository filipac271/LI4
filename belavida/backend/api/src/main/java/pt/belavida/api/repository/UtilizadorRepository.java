package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Utilizador;
import java.util.UUID;

@Repository
public interface UtilizadorRepository extends JpaRepository<Utilizador, UUID> {
    boolean existsByEmail(String email);
}