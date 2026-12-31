package com.campusfix.repository;

import com.campusfix.model.Priorite;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.Ticket;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface TicketRepository extends JpaRepository<Ticket, Long>, JpaSpecificationExecutor<Ticket> {

    @Override
    @EntityGraph(attributePaths = {"categorie", "createur", "agentAssigne", "anneeAcademique"})
    Optional<Ticket> findById(Long id);

    @Override
    @EntityGraph(attributePaths = {"categorie", "createur", "agentAssigne", "anneeAcademique"})
    Page<Ticket> findAll(Specification<Ticket> spec, Pageable pageable);

    Optional<Ticket> findByReference(String reference);

    boolean existsByReference(String reference);

    boolean existsByAnneeAcademiqueIdAndTitreIgnoreCase(Long anneeId, String titre);

    Page<Ticket> findByCreateurId(Long createurId, Pageable pageable);

    Page<Ticket> findByAgentAssigneId(Long agentId, Pageable pageable);

    Page<Ticket> findByAnneeAcademiqueId(Long anneeId, Pageable pageable);

    @EntityGraph(attributePaths = {"categorie", "createur", "agentAssigne", "anneeAcademique"})
    List<Ticket> findByAnneeAcademiqueIdOrderByReferenceAsc(Long anneeId);

    List<Ticket> findByAnneeAcademiqueIdAndStatutNot(Long anneeId, StatutTicket statut);

    long countByAnneeAcademiqueIdAndStatutNot(Long anneeId, StatutTicket statut);

    long countByAnneeAcademiqueId(Long anneeId);

    long countByStatut(StatutTicket statut);

    long countByPriorite(Priorite priorite);

    long countByArchiveTrue();

    boolean existsByCategorieId(Long categorieId);

    long countByStatutAndAgentAssigneId(StatutTicket statut, Long agentId);

    long countByPrioriteAndAgentAssigneId(Priorite priorite, Long agentId);

    /**
     * Archive tous les tickets d'une année en une seule requête.
     * Utilisé dans la transaction d'archivage annuel.
     */
    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query("update Ticket t set t.archive = true where t.anneeAcademique.id = :anneeId")
    int archiverTicketsDeLAnnee(@Param("anneeId") Long anneeId);

    @Query("""
            select t.statut as statut, count(t) as nombre
            from Ticket t
            group by t.statut
            """)
    List<RepartitionStatut> compterParStatut();

    @Query("""
            select t.priorite as priorite, count(t) as nombre
            from Ticket t
            group by t.priorite
            """)
    List<RepartitionPriorite> compterParPriorite();

    @Query("""
            select t.categorie.id as categorieId,
                   t.categorie.nom as categorieNom,
                   count(t) as nombre
            from Ticket t
            group by t.categorie.id, t.categorie.nom
            """)
    List<RepartitionCategorie> compterParCategorie();

    @Query("""
            select year(t.dateCreation) as annee,
                   month(t.dateCreation) as mois,
                   count(t) as nombre
            from Ticket t
            group by year(t.dateCreation), month(t.dateCreation)
            order by year(t.dateCreation), month(t.dateCreation)
            """)
    List<EvolutionMensuelle> evolutionMensuelle();

    @Query("""
            select t.agentAssigne.id as agentId,
                   t.agentAssigne.nom as agentNom,
                   count(t) as totalTickets,
                   sum(case when t.statut = :cloture then 1 else 0 end) as ticketsClotures
            from Ticket t
            where t.agentAssigne is not null
            group by t.agentAssigne.id, t.agentAssigne.nom
            """)
    List<StatistiquesAgent> statistiquesParAgent(@Param("cloture") StatutTicket cloture);

    interface RepartitionStatut {
        StatutTicket getStatut();

        long getNombre();
    }

    interface RepartitionPriorite {
        Priorite getPriorite();

        long getNombre();
    }

    interface RepartitionCategorie {
        Long getCategorieId();

        String getCategorieNom();

        long getNombre();
    }

    interface EvolutionMensuelle {
        Integer getAnnee();

        Integer getMois();

        long getNombre();
    }

    interface StatistiquesAgent {
        Long getAgentId();

        String getAgentNom();

        long getTotalTickets();

        long getTicketsClotures();
    }
}
