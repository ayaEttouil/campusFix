package com.campusfix.dto.ticket;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record SuggestionRequest(
        @NotBlank(message = "La description est obligatoire")
        @Size(max = 4000, message = "La description ne doit pas dépasser 4000 caractères")
        String description
) {
}
