package com.campusfix.dto.ticket;

import com.campusfix.model.Priorite;

public record SuggestionResponse(
        Long categorieId,
        String categorie,
        Priorite priorite
) {
}
