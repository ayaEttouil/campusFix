package com.campusfix.model;

/**
 * Rôles applicatifs. La valeur du discriminator JPA correspond au nom de l'enum.
 */
public enum Role {
    USER,
    AGENT,
    ADJOINT,
    ADMIN;

    /**
     * Autorité Spring Security associée (ex. ROLE_ADMIN).
     */
    public String authority() {
        return "ROLE_" + name();
    }
}
