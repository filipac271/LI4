package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Resultado;
import pt.belavida.api.model.SetJogo;
import java.util.List;
import java.util.UUID;

@Repository
public interface SetJogoRepository extends JpaRepository<SetJogo, UUID> {
    List<SetJogo> findByResultadoOrderByNumeroSetAsc(Resultado resultado);
}