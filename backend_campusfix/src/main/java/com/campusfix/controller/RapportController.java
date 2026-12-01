package com.campusfix.controller;

import com.campusfix.dto.rapport.RapportRequest;
import com.campusfix.dto.rapport.RapportResponse;
import com.campusfix.model.StatutRapport;
import com.campusfix.service.RapportService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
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
import java.util.List;

@RestController
@RequestMapping("/api/rapports")
@Tag(
        name = "Rapports",
        description = "Rédaction et consultation des rapports statistiques des adjoints"
)
public class RapportController {

    private final RapportService rapportService;

    public RapportController(RapportService rapportService) {
        this.rapportService = rapportService;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADJOINT', 'ADMIN')")
    @Operation(
            summary = "Lister les rapports",
            description = "Un adjoint voit ses propres rapports. Un administrateur voit tous les "
                    + "rapports. Un filtre optionnel par statut est disponible."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "400", description = "Statut invalide"),
            @ApiResponse(responseCode = "403", description = "Accès refusé")
    })
    public List<RapportResponse> lister(
            @RequestParam(required = false) StatutRapport statut
    ) {
        return rapportService.lister(statut);
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADJOINT', 'ADMIN')")
    @Operation(
            summary = "Consulter un rapport",
            description = "Un adjoint ne peut consulter que ses rapports. Un administrateur peut "
                    + "consulter tous les rapports."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Rapport retourné"),
            @ApiResponse(responseCode = "403", description = "Rapport non accessible"),
            @ApiResponse(responseCode = "404", description = "Rapport introuvable")
    })
    public RapportResponse detail(@PathVariable Long id) {
        return rapportService.detail(id);
    }

    @PostMapping
    @PreAuthorize("hasRole('ADJOINT')")
    @Operation(
            summary = "Créer un rapport",
            description = "Crée un rapport au statut BROUILLON pour l'adjoint connecté."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "201", description = "Rapport créé"),
            @ApiResponse(responseCode = "400", description = "Données invalides"),
            @ApiResponse(responseCode = "403", description = "Création non autorisée")
    })
    public ResponseEntity<RapportResponse> creer(
            @Valid @RequestBody RapportRequest request
    ) {
        RapportResponse rapport = rapportService.creer(request);
        return ResponseEntity
                .created(URI.create("/api/rapports/" + rapport.id()))
                .body(rapport);
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADJOINT')")
    @Operation(
            summary = "Modifier un rapport",
            description = "Seul l'auteur peut modifier son rapport tant qu'il est au statut BROUILLON."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Rapport modifié"),
            @ApiResponse(responseCode = "400", description = "Données invalides"),
            @ApiResponse(responseCode = "403", description = "Modification non autorisée"),
            @ApiResponse(responseCode = "404", description = "Rapport introuvable"),
            @ApiResponse(responseCode = "409", description = "Rapport déjà envoyé ou lu")
    })
    public RapportResponse modifier(
            @PathVariable Long id,
            @Valid @RequestBody RapportRequest request
    ) {
        return rapportService.modifier(id, request);
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADJOINT')")
    @Operation(
            summary = "Supprimer un rapport",
            description = "Seul l'auteur peut supprimer son rapport tant qu'il est au statut BROUILLON."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "204", description = "Rapport supprimé"),
            @ApiResponse(responseCode = "403", description = "Suppression non autorisée"),
            @ApiResponse(responseCode = "404", description = "Rapport introuvable"),
            @ApiResponse(responseCode = "409", description = "Rapport déjà envoyé ou lu")
    })
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        rapportService.supprimer(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/envoyer")
    @PreAuthorize("hasRole('ADJOINT')")
    @Operation(
            summary = "Envoyer un rapport",
            description = "Transmet le rapport à l'administration. Un seul rapport peut être envoyé "
                    + "par adjoint et par période."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Rapport envoyé"),
            @ApiResponse(responseCode = "403", description = "Envoi non autorisé"),
            @ApiResponse(responseCode = "404", description = "Rapport introuvable"),
            @ApiResponse(responseCode = "409", description = "Rapport déjà envoyé ou période déjà utilisée")
    })
    public RapportResponse envoyer(@PathVariable Long id) {
        return rapportService.envoyer(id);
    }

    @PatchMapping("/{id}/lu")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(
            summary = "Marquer un rapport comme lu",
            description = "Réservé aux administrateurs. Le rapport doit avoir été envoyé au préalable."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Rapport marqué comme lu"),
            @ApiResponse(responseCode = "403", description = "Action non autorisée"),
            @ApiResponse(responseCode = "404", description = "Rapport introuvable"),
            @ApiResponse(responseCode = "409", description = "Rapport non envoyé ou déjà lu")
    })
    public RapportResponse marquerLu(@PathVariable Long id) {
        return rapportService.marquerLu(id);
    }
}
