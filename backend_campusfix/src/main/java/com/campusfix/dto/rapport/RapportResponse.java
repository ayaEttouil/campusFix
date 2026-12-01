package com.campusfix.dto.rapport;

import com.campusfix.dto.ticket.UtilisateurResume;
import com.campusfix.model.StatutRapport;

import java.time.LocalDateTime;

public record RapportResponse(
        Long id,
        String titre,
        String periode,
        String contenu,
        LocalDateTime dateCreation,
        StatutRapport statut,
        UtilisateurResume auteur
) {
}
