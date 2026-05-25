package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.EstadoQuota;
import pt.belavida.api.model.Quota;
import java.util.List;
import java.util.UUID;

@Repository
public interface QuotaRepository extends JpaRepository<Quota, UUID> {

    List<Quota> findByEstado(EstadoQuota estado);

    List<Quota> findByEstadoAndPeriodoLessThan(EstadoQuota estado, String periodo);

    List<Quota> findByAtleta(Atleta atleta);

    boolean existsByAtletaAndPeriodo(Atleta atleta, String periodo);
}