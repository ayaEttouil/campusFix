package com.campusfix.exception;

import com.campusfix.dto.ErreurResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.ConstraintViolationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.MessageSourceResolvable;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.orm.ObjectOptimisticLockingFailureException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.HttpMediaTypeNotAcceptableException;
import org.springframework.web.HttpMediaTypeNotSupportedException;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.HandlerMethodValidationException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.NoHandlerFoundException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * Gestionnaire commun des erreurs de l'API.
 * Toutes les réponses respectent le format ErreurResponse :
 * timestamp, status, erreur, message, chemin, details.
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger LOGGER = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(AuthentificationException.class)
    public ResponseEntity<ErreurResponse> gererAuthentification(
            AuthentificationException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.UNAUTHORIZED,
                "Authentification",
                ex.getMessage(),
                request,
                List.of()
        );
    }

    @ExceptionHandler(RessourceIntrouvableException.class)
    public ResponseEntity<ErreurResponse> gererRessourceIntrouvable(
            RessourceIntrouvableException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.NOT_FOUND,
                "Ressource introuvable",
                ex.getMessage(),
                request,
                List.of()
        );
    }

    @ExceptionHandler(RegleMetierException.class)
    public ResponseEntity<ErreurResponse> gererRegleMetier(
            RegleMetierException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.CONFLICT,
                "Règle métier",
                ex.getMessage(),
                request,
                List.of()
        );
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<ErreurResponse> gererAccesRefuse(
            AccessDeniedException ex,
            HttpServletRequest request
    ) {
        String message = ex.getMessage() == null
                ? "Vous n'avez pas les droits nécessaires pour effectuer cette action."
                : ex.getMessage();
        return reponse(
                HttpStatus.FORBIDDEN,
                "Accès refusé",
                message,
                request,
                List.of()
        );
    }

    @ExceptionHandler(ParametreInvalideException.class)
    public ResponseEntity<ErreurResponse> gererParametreInvalide(
            ParametreInvalideException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.BAD_REQUEST,
                "Paramètre invalide",
                ex.getMessage(),
                request,
                List.of()
        );
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ErreurResponse> gererTypeParametreInvalide(
            MethodArgumentTypeMismatchException ex,
            HttpServletRequest request
    ) {
        String valeur = ex.getValue() == null ? "null" : String.valueOf(ex.getValue());
        return reponse(
                HttpStatus.BAD_REQUEST,
                "Paramètre invalide",
                "Le paramètre de requête est invalide.",
                request,
                List.of(ex.getName() + " : valeur invalide (" + valeur + ")")
        );
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErreurResponse> gererValidation(
            MethodArgumentNotValidException ex,
            HttpServletRequest request
    ) {
        List<String> details = ex.getBindingResult().getFieldErrors().stream()
                .map(erreur -> erreur.getField() + " : "
                        + (erreur.getDefaultMessage() == null
                        ? "valeur invalide"
                        : erreur.getDefaultMessage()))
                .distinct()
                .toList();

        return reponse(
                HttpStatus.BAD_REQUEST,
                "Validation",
                "Les données fournies sont invalides.",
                request,
                details
        );
    }

    @ExceptionHandler(HandlerMethodValidationException.class)
    public ResponseEntity<ErreurResponse> gererValidationParametres(
            HandlerMethodValidationException ex,
            HttpServletRequest request
    ) {
        List<String> details = ex.getAllErrors().stream()
                .map(MessageSourceResolvable::getDefaultMessage)
                .filter(Objects::nonNull)
                .distinct()
                .toList();

        return reponse(
                HttpStatus.BAD_REQUEST,
                "Validation",
                "Les paramètres de la requête sont invalides.",
                request,
                details
        );
    }

    @ExceptionHandler(ConstraintViolationException.class)
    public ResponseEntity<ErreurResponse> gererViolationContrainte(
            ConstraintViolationException ex,
            HttpServletRequest request
    ) {
        List<String> details = ex.getConstraintViolations().stream()
                .map(violation -> violation.getPropertyPath() + " : " + violation.getMessage())
                .distinct()
                .toList();

        return reponse(
                HttpStatus.BAD_REQUEST,
                "Validation",
                "Les données fournies sont invalides.",
                request,
                details
        );
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ErreurResponse> gererCorpsInvalide(
            HttpMessageNotReadableException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.BAD_REQUEST,
                "Requête invalide",
                "Le corps de la requête est absent ou mal formé.",
                request,
                List.of()
        );
    }

    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ResponseEntity<ErreurResponse> gererParametreManquant(
            MissingServletRequestParameterException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.BAD_REQUEST,
                "Paramètre invalide",
                "Un paramètre de requête obligatoire est absent.",
                request,
                List.of(ex.getParameterName() + " : paramètre obligatoire")
        );
    }

    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public ResponseEntity<ErreurResponse> gererMethodeNonSupportee(
            HttpRequestMethodNotSupportedException ex,
            HttpServletRequest request
    ) {
        String[] methodes = ex.getSupportedMethods();
        List<String> details = methodes == null || methodes.length == 0
                ? List.of()
                : List.of("Méthodes autorisées : " + String.join(", ", methodes));

        return reponse(
                HttpStatus.METHOD_NOT_ALLOWED,
                "Méthode non autorisée",
                "La méthode HTTP " + ex.getMethod()
                        + " n'est pas supportée pour cette ressource.",
                request,
                details
        );
    }

    @ExceptionHandler(HttpMediaTypeNotSupportedException.class)
    public ResponseEntity<ErreurResponse> gererTypeContenuNonSupporte(
            HttpMediaTypeNotSupportedException ex,
            HttpServletRequest request
    ) {
        List<String> details = ex.getSupportedMediaTypes().isEmpty()
                ? List.of()
                : List.of("Types de contenu supportés : "
                        + ex.getSupportedMediaTypes().stream()
                        .map(MediaType::toString)
                        .collect(Collectors.joining(", ")));

        return reponse(
                HttpStatus.UNSUPPORTED_MEDIA_TYPE,
                "Type de contenu non supporté",
                "Le type de contenu de la requête n'est pas supporté.",
                request,
                details
        );
    }

    @ExceptionHandler(HttpMediaTypeNotAcceptableException.class)
    public ResponseEntity<ErreurResponse> gererTypeReponseNonSupportee(
            HttpMediaTypeNotAcceptableException ex,
            HttpServletRequest request
    ) {
        List<String> details = ex.getSupportedMediaTypes().isEmpty()
                ? List.of()
                : List.of("Types de réponse supportés : "
                        + ex.getSupportedMediaTypes().stream()
                        .map(MediaType::toString)
                        .collect(Collectors.joining(", ")));

        return reponse(
                HttpStatus.NOT_ACCEPTABLE,
                "Type de réponse non supporté",
                "Le format de réponse demandé n'est pas supporté.",
                request,
                details
        );
    }

    @ExceptionHandler({NoResourceFoundException.class, NoHandlerFoundException.class})
    public ResponseEntity<ErreurResponse> gererRouteIntrouvable(
            Exception ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.NOT_FOUND,
                "Ressource introuvable",
                "La ressource demandée est introuvable.",
                request,
                List.of()
        );
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ErreurResponse> gererConflitDonnees(
            DataIntegrityViolationException ex,
            HttpServletRequest request
    ) {
        LOGGER.warn("Conflit d'intégrité des données sur {} {} : {}",
                request.getMethod(), request.getRequestURI(), ex.getMostSpecificCause().getMessage());
        return reponse(
                HttpStatus.CONFLICT,
                "Conflit de données",
                "L'opération entre en conflit avec des données existantes.",
                request,
                List.of()
        );
    }

    @ExceptionHandler(ObjectOptimisticLockingFailureException.class)
    public ResponseEntity<ErreurResponse> gererVerrouOptimiste(
            ObjectOptimisticLockingFailureException ex,
            HttpServletRequest request
    ) {
        return reponse(
                HttpStatus.CONFLICT,
                "Conflit de données",
                "La ressource a été modifiée simultanément. Veuillez réessayer.",
                request,
                List.of()
        );
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErreurResponse> gererErreurInattendue(
            Exception ex,
            HttpServletRequest request
    ) {
        LOGGER.error(
                "Erreur inattendue lors du traitement de {} {}",
                request.getMethod(),
                request.getRequestURI(),
                ex
        );
        return reponse(
                HttpStatus.INTERNAL_SERVER_ERROR,
                "Erreur interne",
                "Une erreur interne est survenue. Contactez l'administrateur si le problème persiste.",
                request,
                List.of()
        );
    }

    private ResponseEntity<ErreurResponse> reponse(
            HttpStatus statut,
            String erreur,
            String message,
            HttpServletRequest request,
            List<String> details
    ) {
        ErreurResponse corps = new ErreurResponse(
                OffsetDateTime.now().toString(),
                statut.value(),
                erreur,
                message,
                request.getRequestURI(),
                details
        );
        return ResponseEntity.status(statut).body(corps);
    }
}
