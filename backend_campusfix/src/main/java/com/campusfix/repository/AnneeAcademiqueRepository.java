package com.campusfix.repository;

import com.campusfix.model.AnneeAcademique;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface AnneeAcademiqueRepository extends JpaRepository<AnneeAcademique, Long> {

    Optional<AnneeAcademique> findByActiveTrue();

    Optional<AnneeAcademique> findByLibelle(String libelle);

    boolean existsByLibelle(String libelle);

    List<AnneeAcademique> findAllByOrderByDateDebutDesc();

    /**
     * Verrou pessimiste utilisé pour générer une référence sans doublon.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a from AnneeAcademique a where a.id = :id")
    Optional<AnneeAcademique> findByIdForUpdate(@Param("id") Long id);

    /**
     * Verrouille l'année active pendant la génération d'une référence.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a from AnneeAcademique a where a.active = true")
    Optional<AnneeAcademique> findActiveForUpdate();
}
