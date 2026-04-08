package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.Resultado;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface ResultadoRepository extends JpaRepository<Resultado, UUID> {
    Optional<Resultado> findByEvento(Evento evento);
    boolean existsByEvento(Evento evento);
}