package com.campusfix.dto;

import io.swagger.v3.oas.annotations.media.Schema;

import java.util.List;

/**
 * Format unique des réponses d'erreur de l'API.
 */
@Schema(description = "Réponse d'erreur uniforme de l'API CampusFix")
public record ErreurResponse(
        @Schema(
                description = "Horodatage ISO-8601 de l'erreur",
                example = "2026-11-22T15:00:00Z"
        )
        String timestamp,

        @Schema(description = "Code HTTP de l'erreur", example = "404")
        int status,

        @Schema(description = "Libellé court de l'erreur", example = "Ressource introuvable")
        String erreur,

        @Schema(
                description = "Message lisible décrivant l'erreur",
                example = "Ticket introuvable avec l'identifiant 42."
        )
        String message,

        @Schema(description = "Chemin de la requête ayant échoué", example = "/api/tickets/42")
        String chemin,

        @Schema(description = "Détails complémentaires, notamment les erreurs de validation")
        List<String> details
) {
}
