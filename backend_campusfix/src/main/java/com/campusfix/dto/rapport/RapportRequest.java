package com.campusfix.dto.rapport;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RapportRequest(
        @NotBlank(message = "Le titre du rapport est obligatoire")
        @Size(max = 150, message = "Le titre du rapport ne doit pas dépasser 150 caractères")
        String titre,

        @NotBlank(message = "La période du rapport est obligatoire")
        @Size(max = 30, message = "La période ne doit pas dépasser 30 caractères")
        String periode,

        @NotBlank(message = "Le contenu du rapport est obligatoire")
        @Size(max = 20000, message = "Le contenu du rapport ne doit pas dépasser 20000 caractères")
        String contenu
) {
}
