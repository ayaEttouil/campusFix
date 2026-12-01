package com.campusfix.dto.utilisateur;

public record UtilisateurGestionResponse(
        Long id,
        String nom,
        String email,
        String role,
        boolean actif
) {
}
