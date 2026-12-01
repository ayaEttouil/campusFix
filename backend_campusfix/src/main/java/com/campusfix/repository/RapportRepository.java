package com.campusfix.repository;

import com.campusfix.model.Rapport;
import com.campusfix.model.StatutRapport;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface RapportRepository extends JpaRepository<Rapport, Long> {

    List<Rapport> findByAuteurIdOrderByDateCreationDesc(Long auteurId);

    List<Rapport> findAllByOrderByDateCreationDesc();

    boolean existsByAuteurIdAndPeriodeAndStatutIn(
            Long auteurId,
            String periode,
            Collection<StatutRapport> statuts
    );

    Optional<Rapport> findByIdAndAuteurId(Long id, Long auteurId);
}
