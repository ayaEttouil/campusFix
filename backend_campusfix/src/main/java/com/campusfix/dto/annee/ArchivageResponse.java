package com.campusfix.dto.annee;

import com.campusfix.model.ChoixArchivage;

public record ArchivageResponse(
        AnneeAcademiqueResponse anneeArchivee,
        AnneeAcademiqueResponse nouvelleAnnee,
        ChoixArchivage choix,
        int ticketsArchives,
        int ticketsCloturesAutomatiquement,
        int ticketsReportes
) {
}
