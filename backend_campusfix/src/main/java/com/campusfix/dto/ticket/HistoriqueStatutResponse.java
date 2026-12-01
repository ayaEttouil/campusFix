package com.campusfix.dto.ticket;

import com.campusfix.model.StatutTicket;

import java.time.LocalDateTime;

public record HistoriqueStatutResponse(
        Long id,
        StatutTicket ancienStatut,
        StatutTicket nouveauStatut,
        LocalDateTime dateChangement,
        UtilisateurResume auteur
) {
}
