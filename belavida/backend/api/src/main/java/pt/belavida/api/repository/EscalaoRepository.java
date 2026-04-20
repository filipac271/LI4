package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Escalao;
import java.util.List;
import java.util.UUID;

@Repository
public interface EscalaoRepository extends JpaRepository<Escalao, UUID> {
    List<Escalao> findByAtivo(Boolean ativo);
}
