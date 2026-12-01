package com.campusfix.dto.statistique;

public record RepartitionCategorieResponse(
        Long categorieId,
        String categorieNom,
        long nombre
) {
}
