package com.campusfix.dto.annee;

import java.time.LocalDate;

public record PrevisualisationArchivageResponse(
        AnneeAcademiqueResponse annee,
        long totalTickets,
        long ticketsClotures,
        long ticketsNonClotures,
        String nouvelleAnneeLibelle,
        LocalDate nouvelleDateDebut,
        LocalDate nouvelleDateFin
) {
}
