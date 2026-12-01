package com.campusfix.controller;

import com.campusfix.dto.utilisateur.UtilisateurGestionResponse;
import com.campusfix.service.UtilisateurService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/agents")
@PreAuthorize("hasAnyRole('ADJOINT', 'ADMIN')")
@Tag(
        name = "Agents",
        description = "Agents actifs pouvant être assignés à un ticket"
)
public class AgentController {

    private final UtilisateurService utilisateurService;

    public AgentController(UtilisateurService utilisateurService) {
        this.utilisateurService = utilisateurService;
    }

    @GetMapping
    @Operation(
            summary = "Lister les agents actifs",
            description = "Retourne les agents actifs triés par nom pour l'assignation des tickets. "
                    + "Réservé aux adjoints et aux administrateurs."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "403", description = "Accès refusé")
    })
    public List<UtilisateurGestionResponse> lister() {
        return utilisateurService.listerAgentsActifs();
    }
}
