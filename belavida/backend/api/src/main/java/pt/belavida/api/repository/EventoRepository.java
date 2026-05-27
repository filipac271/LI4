package pt.belavida.api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import pt.belavida.api.model.Evento;
import pt.belavida.api.model.TipoEvento;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Repository
public interface EventoRepository extends JpaRepository<Evento, UUID> {

    List<Evento> findByTipo(TipoEvento tipo);
    
    List<Evento> findByDataAfterOrderByDataAsc(LocalDate data);
    
    List<Evento> findAllByOrderByDataAsc();
}