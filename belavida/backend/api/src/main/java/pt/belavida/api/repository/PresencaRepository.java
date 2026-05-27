package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.Presenca;
import java.util.List;
import java.util.UUID;

@Repository
public interface PresencaRepository extends JpaRepository<Presenca, UUID> {

    List<Presenca> findByEvento(Evento evento);

    List<Presenca> findByAtleta(Atleta atleta);

    List<Presenca> findByAtletaAndEstado(Atleta atleta, String estado);

    boolean existsByEvento(Evento evento);

    boolean existsByEventoAndAtleta(Evento evento, Atleta atleta);

    java.util.Optional<Presenca> findByEventoAndAtleta(Evento evento, Atleta atleta);
}