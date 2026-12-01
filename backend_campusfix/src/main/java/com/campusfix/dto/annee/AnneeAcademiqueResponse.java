package com.campusfix.dto.annee;

import java.time.LocalDate;

public record AnneeAcademiqueResponse(
        Long id,
        String libelle,
        LocalDate dateDebut,
        LocalDate dateFin,
        boolean active,
        boolean archivee,
        int compteurReference
) {
}
