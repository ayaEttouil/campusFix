package com.campusfix.controller;

import com.campusfix.dto.PageResponse;
import com.campusfix.dto.utilisateur.MotDePasseRequest;
import com.campusfix.dto.utilisateur.StatutUtilisateurRequest;
import com.campusfix.dto.utilisateur.UtilisateurCreationRequest;
import com.campusfix.dto.utilisateur.UtilisateurGestionResponse;
import com.campusfix.dto.utilisateur.UtilisateurModificationRequest;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.model.Role;
import com.campusfix.service.UtilisateurService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.util.Set;

@RestController
@RequestMapping("/api/utilisateurs")
@PreAuthorize("hasRole('ADMIN')")
@Tag(
        name = "Utilisateurs",
        description = "Administration des comptes utilisateurs, agents, adjoints et administrateurs"
)
public class UtilisateurController {

    private static final Set<String> TRIS_AUTORISES = Set.of(
            "id",
            "nom",
            "email",
            "actif"
    );

    private final UtilisateurService utilisateurService;

    public UtilisateurController(UtilisateurService utilisateurService) {
        this.utilisateurService = utilisateurService;
    }

    @GetMapping
    @Operation(
            summary = "Lister les utilisateurs",
            description = "Retourne les comptes avec filtres par rôle, statut et recherche textuelle. "
                    + "Réservé aux administrateurs."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "400", description = "Paramètres invalides"),
            @ApiResponse(responseCode = "403", description = "Accès refusé")
    })
    public PageResponse<UtilisateurGestionResponse> lister(
            @RequestParam(required = false) Role role,
            @RequestParam(required = false) Boolean actif,
            @RequestParam(required = false) String recherche,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int taille,
            @RequestParam(defaultValue = "nom") String tri,
            @RequestParam(defaultValue = "asc") String direction
    ) {
        return utilisateurService.lister(
                role,
                actif,
                recherche,
                construirePageable(page, taille, tri, direction)
        );
    }

    @GetMapping("/{id}")
    @Operation(summary = "Consulter un utilisateur")
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Utilisateur retourné"),
            @ApiResponse(responseCode = "403", description = "Accès refusé"),
            @ApiResponse(responseCode = "404", description = "Utilisateur introuvable")
    })
    public UtilisateurGestionResponse detail(@PathVariable Long id) {
        return utilisateurService.detail(id);
    }

    @PostMapping
    @Operation(
            summary = "Créer un utilisateur",
            description = "Crée un compte avec le rôle demandé. Le mot de passe est stocké sous forme BCrypt."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "201", description = "Utilisateur créé"),
            @ApiResponse(responseCode = "400", description = "Données invalides"),
            @ApiResponse(responseCode = "403", description = "Création non autorisée"),
            @ApiResponse(responseCode = "409", description = "Email déjà utilisé")
    })
    public ResponseEntity<UtilisateurGestionResponse> creer(
            @Valid @RequestBody UtilisateurCreationRequest request
    ) {
        UtilisateurGestionResponse utilisateur = utilisateurService.creer(request);
        return ResponseEntity
                .created(URI.create("/api/utilisateurs/" + utilisateur.id()))
                .body(utilisateur);
    }

    @PutMapping("/{id}")
    @Operation(
            summary = "Modifier un utilisateur",
            description = "Met à jour le nom et l'email. Le rôle n'est pas modifiable afin de préserver "
                    + "la cohérence des tickets et des affectations."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Utilisateur modifié"),
            @ApiResponse(responseCode = "400", description = "Données invalides"),
            @ApiResponse(responseCode = "403", description = "Modification non autorisée"),
            @ApiResponse(responseCode = "404", description = "Utilisateur introuvable"),
            @ApiResponse(responseCode = "409", description = "Email déjà utilisé")
    })
    public UtilisateurGestionResponse modifier(
            @PathVariable Long id,
            @Valid @RequestBody UtilisateurModificationRequest request
    ) {
        return utilisateurService.modifier(id, request);
    }

    @PatchMapping("/{id}/statut")
    @Operation(
            summary = "Activer ou désactiver un utilisateur",
            description = "Un administrateur ne peut pas désactiver son propre compte. "
                    + "La désactivation invalide immédiatement les jetons JWT du compte."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Statut modifié"),
            @ApiResponse(responseCode = "400", description = "Statut absent"),
            @ApiResponse(responseCode = "403", description = "Modification non autorisée"),
            @ApiResponse(responseCode = "404", description = "Utilisateur introuvable"),
            @ApiResponse(responseCode = "409", description = "Auto-désactivation interdite")
    })
    public UtilisateurGestionResponse changerStatut(
            @PathVariable Long id,
            @Valid @RequestBody StatutUtilisateurRequest request
    ) {
        return utilisateurService.changerStatut(id, request);
    }

    @PatchMapping("/{id}/mot-de-passe")
    @Operation(
            summary = "Réinitialiser le mot de passe",
            description = "Définit un nouveau mot de passe BCrypt pour le compte ciblé."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "204", description = "Mot de passe réinitialisé"),
            @ApiResponse(responseCode = "400", description = "Mot de passe invalide"),
            @ApiResponse(responseCode = "403", description = "Réinitialisation non autorisée"),
            @ApiResponse(responseCode = "404", description = "Utilisateur introuvable")
    })
    public ResponseEntity<Void> reinitialiserMotDePasse(
            @PathVariable Long id,
            @Valid @RequestBody MotDePasseRequest request
    ) {
        utilisateurService.reinitialiserMotDePasse(id, request);
        return ResponseEntity.noContent().build();
    }

    private Pageable construirePageable(int page, int taille, String tri, String direction) {
        if (page < 0) {
            throw new ParametreInvalideException(
                    "Le numéro de page doit être positif ou nul."
            );
        }
        if (taille < 1 || taille > 100) {
            throw new ParametreInvalideException(
                    "La taille de page doit être comprise entre 1 et 100."
            );
        }
        if (tri == null || !TRIS_AUTORISES.contains(tri)) {
            throw new ParametreInvalideException(
                    "Le paramètre de tri est invalide. Valeurs autorisées : "
                            + String.join(", ", TRIS_AUTORISES) + "."
            );
        }

        Sort.Direction sens;
        try {
            sens = Sort.Direction.fromString(direction);
        } catch (IllegalArgumentException ex) {
            throw new ParametreInvalideException(
                    "La direction de tri doit être 'asc' ou 'desc'."
            );
        }

        return PageRequest.of(page, taille, Sort.by(sens, tri));
    }
}
