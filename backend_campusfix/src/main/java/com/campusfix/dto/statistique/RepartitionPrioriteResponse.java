package com.campusfix.dto.statistique;

import com.campusfix.model.Priorite;

public record RepartitionPrioriteResponse(
        Priorite priorite,
        long nombre
) {
}
