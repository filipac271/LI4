package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.Escalao;
import java.util.List;
import java.util.UUID;

@Repository
public interface AtletaRepository extends JpaRepository<Atleta, UUID> {

    List<Atleta> findByAtivo(Boolean ativo);

    List<Atleta> findByAtivoAndEscalao(Boolean ativo, Escalao escalao);

    boolean existsByNif(String nif);

    boolean existsByCc(String cc);
}
