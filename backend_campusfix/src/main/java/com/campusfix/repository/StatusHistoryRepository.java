package com.campusfix.repository;

import com.campusfix.model.StatutTicket;
import com.campusfix.model.StatusHistory;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface StatusHistoryRepository extends JpaRepository<StatusHistory, Long> {

    @EntityGraph(attributePaths = "auteur")
    List<StatusHistory> findByTicketIdOrderByDateChangementAsc(Long ticketId);

    @Query("""
            select t.dateCreation as dateCreation,
                   max(h.dateChangement) as dateCloture
            from StatusHistory h
            join h.ticket t
            where h.nouveauStatut = :statut
            group by t.id, t.dateCreation
            """)
    List<DateCloture> trouverDatesCloture(@Param("statut") StatutTicket statut);

    interface DateCloture {
        LocalDateTime getDateCreation();

        LocalDateTime getDateCloture();
    }
}
