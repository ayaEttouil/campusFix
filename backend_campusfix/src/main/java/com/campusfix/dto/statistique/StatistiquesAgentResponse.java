package com.campusfix.dto.statistique;

public record StatistiquesAgentResponse(
        Long agentId,
        String agentNom,
        long totalTickets,
        long ticketsActifs,
        long ticketsClotures
) {
}
