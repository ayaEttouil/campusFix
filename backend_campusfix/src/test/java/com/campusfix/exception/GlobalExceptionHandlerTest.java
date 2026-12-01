package com.campusfix.exception;

import com.campusfix.dto.ErreurResponse;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.mock.web.MockHttpServletRequest;

import static org.assertj.core.api.Assertions.assertThat;

class GlobalExceptionHandlerTest {

    private final GlobalExceptionHandler gestionnaire = new GlobalExceptionHandler();

    @Test
    void erreurInattendueRetourne500SansFuiteDeDetails() {
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/api/test");

        ResponseEntity<ErreurResponse> reponse = gestionnaire.gererErreurInattendue(
                new IllegalStateException("détail interne confidentiel"),
                request
        );

        assertThat(reponse.getStatusCode()).isEqualTo(HttpStatus.INTERNAL_SERVER_ERROR);
        assertThat(reponse.getBody()).isNotNull();
        assertThat(reponse.getBody().status()).isEqualTo(500);
        assertThat(reponse.getBody().erreur()).isEqualTo("Erreur interne");
        assertThat(reponse.getBody().message()).isEqualTo(
                "Une erreur interne est survenue. Contactez l'administrateur si le problème persiste."
        );
        assertThat(reponse.getBody().message()).doesNotContain("confidentiel");
        assertThat(reponse.getBody().chemin()).isEqualTo("/api/test");
        assertThat(reponse.getBody().details()).isEmpty();
    }
}
