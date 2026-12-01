package com.campusfix.dto.ticket;

import com.campusfix.model.Priorite;
import com.campusfix.model.StatutTicket;

public record TicketFiltre(
        StatutTicket statut,
        Priorite priorite,
        Long categorieId,
        Boolean archive,
        String recherche
) {
}
