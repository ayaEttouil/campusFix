package com.campusfix.model;

import jakarta.persistence.DiscriminatorValue;
import jakarta.persistence.Entity;

/**
 * Adjoint : accès aux statistiques agrégées et rédaction de rapports.
 * N'a aucun droit d'écriture sur les tickets.
 */
@Entity
@DiscriminatorValue("ADJOINT")
public class Adjoint extends User {

    public Adjoint() {
    }

    public Adjoint(String nom, String email, String motDePasse, boolean actif) {
        super(nom, email, motDePasse, actif);
    }

    @Override
    public Role getRole() {
        return Role.ADJOINT;
    }
}
