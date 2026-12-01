package com.campusfix.exception;

/**
 * Violation d'une règle métier : ticket archivé, ticket clôturé,
 * transition interdite, agent inactif, etc. (HTTP 409).
 */
public class RegleMetierException extends RuntimeException {

    public RegleMetierException(String message) {
        super(message);
    }
}
