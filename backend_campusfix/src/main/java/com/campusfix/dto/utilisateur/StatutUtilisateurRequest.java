package com.campusfix.dto.utilisateur;

import jakarta.validation.constraints.NotNull;

public record StatutUtilisateurRequest(
        @NotNull(message = "Le statut actif est obligatoire")
        Boolean actif
) {
}
