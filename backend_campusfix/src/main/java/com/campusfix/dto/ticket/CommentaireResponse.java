package com.campusfix.dto.ticket;

import java.time.LocalDateTime;

public record CommentaireResponse(
        Long id,
        String texte,
        LocalDateTime date,
        UtilisateurResume auteur
) {
}
