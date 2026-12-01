package com.campusfix.dto.statistique;

public record EvolutionMensuelleResponse(
        int annee,
        int mois,
        long nombre
) {
}
