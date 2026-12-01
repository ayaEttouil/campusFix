package com.campusfix.controller;

import com.campusfix.dto.categorie.CategorieRequest;
import com.campusfix.dto.categorie.CategorieResponse;
import com.campusfix.service.CategorieService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/categories")
@Tag(
        name = "Catégories",
        description = "Référentiel des catégories de demandes de dépannage"
)
public class CategorieController {

    private final CategorieService categorieService;

    public CategorieController(CategorieService categorieService) {
        this.categorieService = categorieService;
    }

    @GetMapping
    @Operation(
            summary = "Lister les catégories",
            description = "Retourne toutes les catégories triées par nom. Accessible à tout utilisateur connecté."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "401", description = "Authentification requise")
    })
    public List<CategorieResponse> lister() {
        return categorieService.lister();
    }

    @GetMapping("/{id}")
    @Operation(summary = "Consulter une catégorie")
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Catégorie retournée"),
            @ApiResponse(responseCode = "401", description = "Authentification requise"),
            @ApiResponse(responseCode = "404", description = "Catégorie introuvable")
    })
    public CategorieResponse detail(@PathVariable Long id) {
        return categorieService.detail(id);
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(
            summary = "Créer une catégorie",
            description = "Réservé aux administrateurs. Le nom doit être unique, sans tenir compte de la casse."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "201", description = "Catégorie créée"),
            @ApiResponse(responseCode = "400", description = "Nom invalide"),
            @ApiResponse(responseCode = "403", description = "Création non autorisée"),
            @ApiResponse(responseCode = "409", description = "Nom déjà utilisé")
    })
    public ResponseEntity<CategorieResponse> creer(
            @Valid @RequestBody CategorieRequest request
    ) {
        CategorieResponse categorie = categorieService.creer(request);
        return ResponseEntity
                .created(URI.create("/api/categories/" + categorie.id()))
                .body(categorie);
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Modifier une catégorie")
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Catégorie modifiée"),
            @ApiResponse(responseCode = "400", description = "Nom invalide"),
            @ApiResponse(responseCode = "403", description = "Modification non autorisée"),
            @ApiResponse(responseCode = "404", description = "Catégorie introuvable"),
            @ApiResponse(responseCode = "409", description = "Nom déjà utilisé")
    })
    public CategorieResponse modifier(
            @PathVariable Long id,
            @Valid @RequestBody CategorieRequest request
    ) {
        return categorieService.modifier(id, request);
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(
            summary = "Supprimer une catégorie",
            description = "Réservé aux administrateurs. Une catégorie rattachée à des tickets ne peut pas être supprimée."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "204", description = "Catégorie supprimée"),
            @ApiResponse(responseCode = "403", description = "Suppression non autorisée"),
            @ApiResponse(responseCode = "404", description = "Catégorie introuvable"),
            @ApiResponse(responseCode = "409", description = "Catégorie utilisée par des tickets")
    })
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        categorieService.supprimer(id);
        return ResponseEntity.noContent().build();
    }
}
