package com.campusfix.dto.statistique;

import com.campusfix.model.StatutTicket;

public record RepartitionStatutResponse(
        StatutTicket statut,
        long nombre
) {
}
