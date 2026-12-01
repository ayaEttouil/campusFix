package com.campusfix.dto.ticket;

import com.campusfix.model.Priorite;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record TicketRequest(
        @NotBlank(message = "Le titre est obligatoire")
        @Size(min = 5, max = 100, message = "Le titre doit contenir entre 5 et 100 caractères")
        String titre,

        @NotBlank(message = "La description est obligatoire")
        @Size(max = 4000, message = "La description ne doit pas dépasser 4000 caractères")
        String description,

        @NotNull(message = "La priorité est obligatoire")
        Priorite priorite,

        @NotNull(message = "La catégorie est obligatoire")
        Long categorieId
) {
}
