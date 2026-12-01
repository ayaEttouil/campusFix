package com.campusfix.model;

import jakarta.persistence.DiscriminatorValue;
import jakarta.persistence.Entity;

/**
 * Administrateur : dispose de tous les droits.
 */
@Entity
@DiscriminatorValue("ADMIN")
public class Admin extends User {

    public Admin() {
    }

    public Admin(String nom, String email, String motDePasse, boolean actif) {
        super(nom, email, motDePasse, actif);
    }

    @Override
    public Role getRole() {
        return Role.ADMIN;
    }
}
