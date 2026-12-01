package com.campusfix.controller;

import com.campusfix.dto.PageResponse;
import com.campusfix.dto.ticket.AssignationAgentRequest;
import com.campusfix.dto.ticket.ChangementStatutRequest;
import com.campusfix.dto.ticket.CommentaireRequest;
import com.campusfix.dto.ticket.CommentaireResponse;
import com.campusfix.dto.ticket.SuggestionRequest;
import com.campusfix.dto.ticket.SuggestionResponse;
import com.campusfix.dto.ticket.TicketDetailResponse;
import com.campusfix.dto.ticket.TicketFiltre;
import com.campusfix.dto.ticket.TicketRequest;
import com.campusfix.dto.ticket.TicketResponse;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.model.Priorite;
import com.campusfix.model.StatutTicket;
import com.campusfix.service.SuggestionService;
import com.campusfix.service.TicketService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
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
import java.util.Set;

@RestController
@RequestMapping("/api/tickets")
@Tag(name = "Tickets", description = "Création, consultation et traitement des demandes de dépannage")
public class TicketController {

    private static final Set<String> TRIS_AUTORISES = Set.of(
            "dateCreation",
            "reference",
            "priorite",
            "statut",
            "titre"
    );

    private final TicketService ticketService;
    private final SuggestionService suggestionService;

    public TicketController(TicketService ticketService, SuggestionService suggestionService) {
        this.ticketService = ticketService;
        this.suggestionService = suggestionService;
    }

    @PostMapping
    @Operation(
            summary = "Créer un ticket",
            description = "Crée un ticket pour l'utilisateur connecté dans l'année académique active."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "201", description = "Ticket créé"),
            @ApiResponse(responseCode = "400", description = "Données invalides"),
            @ApiResponse(responseCode = "401", description = "Authentification requise"),
            @ApiResponse(responseCode = "404", description = "Catégorie introuvable"),
            @ApiResponse(responseCode = "409", description = "Aucune année académique active")
    })
    public ResponseEntity<TicketResponse> creer(@Valid @RequestBody TicketRequest request) {
        TicketResponse ticket = ticketService.creer(request);
        return ResponseEntity
                .created(URI.create("/api/tickets/" + ticket.id()))
                .body(ticket);
    }

    @GetMapping
    @Operation(
            summary = "Lister les tickets",
            description = "Retourne les tickets visibles par l'utilisateur connecté, avec filtres et pagination. "
                    + "Par défaut, seuls les tickets non archivés sont retournés."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "400", description = "Paramètres de filtre ou de pagination invalides"),
            @ApiResponse(responseCode = "401", description = "Authentification requise")
    })
    public PageResponse<TicketResponse> lister(
            @RequestParam(required = false) StatutTicket statut,
            @RequestParam(required = false) Priorite priorite,
            @RequestParam(required = false) Long categorieId,
            @RequestParam(defaultValue = "false") Boolean archive,
            @RequestParam(required = false) String recherche,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int taille,
            @RequestParam(defaultValue = "dateCreation") String tri,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        TicketFiltre filtre = new TicketFiltre(
                statut,
                priorite,
                categorieId,
                archive,
                recherche
        );

        return ticketService.lister(
                filtre,
                construirePageable(page, taille, tri, direction)
        );
    }

    @GetMapping("/{id}")
    @Operation(
            summary = "Consulter un ticket",
            description = "Retourne le ticket avec son historique de statuts et ses commentaires."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Ticket retourné"),
            @ApiResponse(responseCode = "401", description = "Authentification requise"),
            @ApiResponse(responseCode = "403", description = "Ticket non accessible"),
            @ApiResponse(responseCode = "404", description = "Ticket introuvable")
    })
    public TicketDetailResponse detail(@PathVariable Long id) {
        return ticketService.detail(id);
    }

    @PutMapping("/{id}")
    @Operation(
            summary = "Modifier un ticket",
            description = "Le créateur peut modifier son ticket tant qu'il est au statut NOUVELLE. "
                    + "Un adjoint ou un administrateur peut modifier un ticket non clôturé."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Ticket modifié"),
            @ApiResponse(responseCode = "400", description = "Données invalides"),
            @ApiResponse(responseCode = "403", description = "Modification non autorisée"),
            @ApiResponse(responseCode = "404", description = "Ticket ou catégorie introuvable"),
            @ApiResponse(responseCode = "409", description = "Ticket clôturé ou archivé")
    })
    public TicketResponse modifier(
            @PathVariable Long id,
            @Valid @RequestBody TicketRequest request
    ) {
        return ticketService.modifier(id, request);
    }

    @DeleteMapping("/{id}")
    @Operation(
            summary = "Supprimer un ticket",
            description = "Un administrateur peut supprimer un ticket non archivé. "
                    + "Le créateur peut supprimer son ticket tant qu'il est au statut NOUVELLE."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "204", description = "Ticket supprimé"),
            @ApiResponse(responseCode = "403", description = "Suppression non autorisée"),
            @ApiResponse(responseCode = "404", description = "Ticket introuvable"),
            @ApiResponse(responseCode = "409", description = "Ticket archivé")
    })
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        ticketService.supprimer(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/statut")
    @Operation(
            summary = "Changer le statut d'un ticket",
            description = "Applique une transition de statut autorisée et enregistre l'historique. "
                    + "Seul l'agent assigné, un adjoint ou un administrateur peut effectuer cette action."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Statut modifié"),
            @ApiResponse(responseCode = "400", description = "Statut absent ou invalide"),
            @ApiResponse(responseCode = "403", description = "Changement non autorisé"),
            @ApiResponse(responseCode = "404", description = "Ticket introuvable"),
            @ApiResponse(responseCode = "409", description = "Transition interdite, ticket clôturé ou archivé")
    })
    public TicketResponse changerStatut(
            @PathVariable Long id,
            @Valid @RequestBody ChangementStatutRequest request
    ) {
        return ticketService.changerStatut(id, request);
    }

    @PatchMapping("/{id}/assignation")
    @PreAuthorize("hasAnyRole('ADJOINT', 'ADMIN')")
    @Operation(
            summary = "Assigner un agent",
            description = "Assigne un agent actif au ticket. Réservé aux adjoints et aux administrateurs."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Agent assigné"),
            @ApiResponse(responseCode = "400", description = "Identifiant d'agent invalide"),
            @ApiResponse(responseCode = "403", description = "Assignation non autorisée"),
            @ApiResponse(responseCode = "404", description = "Ticket ou agent actif introuvable"),
            @ApiResponse(responseCode = "409", description = "Ticket clôturé ou archivé")
    })
    public TicketResponse assigner(
            @PathVariable Long id,
            @Valid @RequestBody AssignationAgentRequest request
    ) {
        return ticketService.assigner(id, request);
    }

    @PostMapping("/{id}/commentaires")
    @Operation(
            summary = "Ajouter un commentaire",
            description = "Ajoute un commentaire au ticket. Le ticket doit être visible par l'utilisateur, "
                    + "non clôturé et non archivé."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "201", description = "Commentaire ajouté"),
            @ApiResponse(responseCode = "400", description = "Commentaire vide ou trop long"),
            @ApiResponse(responseCode = "403", description = "Ticket non accessible"),
            @ApiResponse(responseCode = "404", description = "Ticket introuvable"),
            @ApiResponse(responseCode = "409", description = "Ticket clôturé ou archivé")
    })
    public ResponseEntity<CommentaireResponse> commenter(
            @PathVariable Long id,
            @Valid @RequestBody CommentaireRequest request
    ) {
        CommentaireResponse commentaire = ticketService.commenter(id, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(commentaire);
    }

    @PostMapping("/suggestion")
    @Operation(
            summary = "Suggérer une catégorie et une priorité",
            description = "Analyse la description du problème et propose une catégorie et une priorité "
                    + "à partir des mots-clés configurés."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Suggestion retournée"),
            @ApiResponse(responseCode = "400", description = "Description invalide"),
            @ApiResponse(responseCode = "401", description = "Authentification requise"),
            @ApiResponse(responseCode = "409", description = "Aucune catégorie disponible")
    })
    public SuggestionResponse suggerer(@Valid @RequestBody SuggestionRequest request) {
        return suggestionService.suggerer(request);
    }

    private Pageable construirePageable(int page, int taille, String tri, String direction) {
        if (page < 0) {
            throw new ParametreInvalideException("Le numéro de page doit être positif ou nul.");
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
