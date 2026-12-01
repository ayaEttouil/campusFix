package com.campusfix.dto.ticket;

import com.campusfix.model.StatutTicket;
import jakarta.validation.constraints.NotNull;

public record ChangementStatutRequest(
        @NotNull(message = "Le nouveau statut est obligatoire")
        StatutTicket statut
) {
}
