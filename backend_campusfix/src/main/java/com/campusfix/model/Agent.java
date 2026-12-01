package com.campusfix.model;

import jakarta.persistence.DiscriminatorValue;
import jakarta.persistence.Entity;

/**
 * Agent de maintenance : peut traiter les tickets qui lui sont attribués.
 */
@Entity
@DiscriminatorValue("AGENT")
public class Agent extends User {

    public Agent() {
    }

    public Agent(String nom, String email, String motDePasse, boolean actif) {
        super(nom, email, motDePasse, actif);
    }

    @Override
    public Role getRole() {
        return Role.AGENT;
    }
}
