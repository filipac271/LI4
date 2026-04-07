package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Utilizador;

@Repository
public interface UtilizadorRepository extends JpaRepository<Utilizador, String> {
    boolean existsByEmail(String email);
}