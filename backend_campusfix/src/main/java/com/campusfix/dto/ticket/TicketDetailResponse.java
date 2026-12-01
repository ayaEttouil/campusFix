package com.campusfix.dto.ticket;

import java.util.List;

public record TicketDetailResponse(
        TicketResponse ticket,
        List<HistoriqueStatutResponse> historique,
        List<CommentaireResponse> commentaires
) {
}
