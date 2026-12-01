package com.campusfix.exception;

/**
 * Paramètre de requête invalide (pagination, tri, etc.) : HTTP 400.
 */
public class ParametreInvalideException extends RuntimeException {

    public ParametreInvalideException(String message) {
        super(message);
    }
}
