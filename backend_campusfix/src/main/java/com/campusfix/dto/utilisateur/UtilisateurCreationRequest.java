package com.campusfix.dto.utilisateur;

import com.campusfix.model.Role;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record UtilisateurCreationRequest(
        @NotBlank(message = "Le nom est obligatoire")
        @Size(max = 100, message = "Le nom ne doit pas dépasser 100 caractères")
        String nom,

        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "L'email doit être valide")
        @Size(max = 180, message = "L'email ne doit pas dépasser 180 caractères")
        String email,

        @NotBlank(message = "Le mot de passe est obligatoire")
        @Size(
                min = 8,
                max = 72,
                message = "Le mot de passe doit contenir entre 8 et 72 caractères"
        )
        String motDePasse,

        @NotNull(message = "Le rôle est obligatoire")
        Role role,

        Boolean actif
) {
}
