package com.campusfix.dto.auth;

public record UtilisateurResponse(
        Long id,
        String nom,
        String email,
        String role,
        boolean actif
) {
}
