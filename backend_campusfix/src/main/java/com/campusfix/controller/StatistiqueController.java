package com.campusfix.controller;

import com.campusfix.dto.statistique.StatistiquesAgentResponse;
import com.campusfix.dto.statistique.StatistiquesGlobalesResponse;
import com.campusfix.service.StatistiqueService;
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
@RequestMapping("/api/statistiques")
@PreAuthorize("hasAnyRole('ADJOINT', 'ADMIN')")
@Tag(
        name = "Statistiques",
        description = "Indicateurs agrégés sur les tickets et la charge des agents"
)
public class StatistiqueController {

    private final StatistiqueService statistiqueService;

    public StatistiqueController(StatistiqueService statistiqueService) {
        this.statistiqueService = statistiqueService;
    }

    @GetMapping({"", "/globales"})
    @Operation(
            summary = "Statistiques globales",
            description = "Retourne les totaux, les répartitions par statut, priorité et catégorie, "
                    + "l'évolution mensuelle et le délai moyen de résolution. "
                    + "Réservé aux adjoints et aux administrateurs."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Statistiques retournées"),
            @ApiResponse(responseCode = "403", description = "Accès refusé")
    })
    public StatistiquesGlobalesResponse globales() {
        return statistiqueService.globales();
    }

    @GetMapping("/agents")
    @Operation(
            summary = "Statistiques par agent",
            description = "Retourne le nombre de tickets assignés, actifs et clôturés pour chaque agent."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Statistiques retournées"),
            @ApiResponse(responseCode = "403", description = "Accès refusé")
    })
    public List<StatistiquesAgentResponse> agents() {
        return statistiqueService.agents();
    }
}
