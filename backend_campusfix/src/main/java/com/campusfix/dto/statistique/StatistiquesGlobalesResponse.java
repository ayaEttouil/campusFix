package com.campusfix.dto.statistique;

import java.util.List;

public record StatistiquesGlobalesResponse(
        long totalTickets,
        long ticketsNonClotures,
        long ticketsClotures,
        long ticketsArchives,
        double delaiMoyenResolutionHeures,
        List<RepartitionStatutResponse> parStatut,
        List<RepartitionPrioriteResponse> parPriorite,
        List<RepartitionCategorieResponse> parCategorie,
        List<EvolutionMensuelleResponse> evolutionMensuelle
) {
}
