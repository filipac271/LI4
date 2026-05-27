package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Atleta;
import pt.belavida.api.model.Convocatoria;
import pt.belavida.api.model.Evento;
import java.util.List;
import java.util.UUID;

@Repository
public interface ConvocatoriaRepository extends JpaRepository<Convocatoria, UUID> {

    List<Convocatoria> findByEvento(Evento evento);

    List<Convocatoria> findByAtleta(Atleta atleta);

    boolean existsByEvento(Evento evento);

    boolean existsByEventoAndAtleta(Evento evento, Atleta atleta);

    int countByEvento(Evento evento);

    
}

