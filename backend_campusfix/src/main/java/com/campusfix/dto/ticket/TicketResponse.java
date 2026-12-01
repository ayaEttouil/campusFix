package com.campusfix.dto.ticket;

import com.campusfix.model.Priorite;
import com.campusfix.model.StatutTicket;

import java.time.LocalDateTime;

public record TicketResponse(
        Long id,
        String reference,
        String titre,
        String description,
        LocalDateTime dateCreation,
        Priorite priorite,
        StatutTicket statut,
        CategorieResume categorie,
        UtilisateurResume createur,
        UtilisateurResume agentAssigne,
        AnneeResume anneeAcademique,
        boolean archive
) {
}
