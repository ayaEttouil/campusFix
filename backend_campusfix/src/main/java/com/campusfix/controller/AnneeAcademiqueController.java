package com.campusfix.controller;

import com.campusfix.dto.annee.AnneeAcademiqueResponse;
import com.campusfix.dto.annee.ArchivageResponse;
import com.campusfix.dto.annee.PrevisualisationArchivageResponse;
import com.campusfix.dto.ticket.TicketResponse;
import com.campusfix.model.ChoixArchivage;
import com.campusfix.service.AnneeAcademiqueService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/annees")
@PreAuthorize("hasRole('ADMIN')")
@Tag(
        name = "Années académiques",
        description = "Consultation des années, prévisualisation, archivage annuel et export CSV"
)
public class AnneeAcademiqueController {

    private final AnneeAcademiqueService anneeAcademiqueService;

    public AnneeAcademiqueController(AnneeAcademiqueService anneeAcademiqueService) {
        this.anneeAcademiqueService = anneeAcademiqueService;
    }

    @GetMapping
    @Operation(
            summary = "Lister les années académiques",
            description = "Retourne toutes les années académiques, actives ou archivées, triées par "
                    + "date de début décroissante. Réservé aux administrateurs."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "403", description = "Accès refusé")
    })
    public List<AnneeAcademiqueResponse> lister() {
        return anneeAcademiqueService.lister();
    }

    @GetMapping("/archivage/previsualisation")
    @Operation(
            summary = "Prévisualiser l'archivage annuel",
            description = "Retourne le nombre de tickets non clôturés de l'année active et les "
                    + "informations de la nouvelle année qui sera créée."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Prévisualisation retournée"),
            @ApiResponse(responseCode = "403", description = "Accès refusé"),
            @ApiResponse(responseCode = "409", description = "Aucune année active ou année déjà archivée")
    })
    public PrevisualisationArchivageResponse previsualiser() {
        return anneeAcademiqueService.previsualiser();
    }

    @PostMapping("/archiver")
    @Operation(
            summary = "Archiver l'année académique active",
            description = "Archive les tickets de l'année active, crée une nouvelle année active et "
                    + "applique le choix CLOTURER ou REPORTER aux tickets non clôturés. "
                    + "Le paramètre confirmation=true est obligatoire. "
                    + "Les paramètres nouveauLibelle, nouvelleDateDebut et nouvelleDateFin sont "
                    + "optionnels : par défaut, la nouvelle année est déduite de l'année active."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Année archivée"),
            @ApiResponse(responseCode = "400", description = "Confirmation ou choix manquant/invalide"),
            @ApiResponse(responseCode = "403", description = "Accès refusé"),
            @ApiResponse(responseCode = "409", description = "Aucune année active ou libellé déjà utilisé")
    })
    public ArchivageResponse archiver(
            @RequestParam(defaultValue = "false") boolean confirmation,
            @RequestParam(required = false) ChoixArchivage choix,
            @RequestParam(required = false) String nouveauLibelle,
            @RequestParam(required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate nouvelleDateDebut,
            @RequestParam(required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate nouvelleDateFin
    ) {
        return anneeAcademiqueService.archiver(
                confirmation,
                choix,
                nouveauLibelle,
                nouvelleDateDebut,
                nouvelleDateFin
        );
    }

    @GetMapping("/{id}/tickets")
    @Operation(
            summary = "Lister les tickets d'une année",
            description = "Retourne tous les tickets d'une année académique, y compris les tickets "
                    + "archivés, triés par référence. Réservé aux administrateurs."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Liste retournée"),
            @ApiResponse(responseCode = "403", description = "Accès refusé"),
            @ApiResponse(responseCode = "404", description = "Année introuvable")
    })
    public List<TicketResponse> tickets(@PathVariable Long id) {
        return anneeAcademiqueService.ticketsDeLAnnee(id);
    }

    @GetMapping("/{id}/export")
    @Operation(
            summary = "Exporter les tickets d'une année en CSV",
            description = "Retourne un fichier CSV contenant tous les tickets de l'année, "
                    + "archivés ou non. L'export est disponible avant et après l'archivage."
    )
    @ApiResponses({
            @ApiResponse(responseCode = "200", description = "Fichier CSV retourné"),
            @ApiResponse(responseCode = "403", description = "Accès refusé"),
            @ApiResponse(responseCode = "404", description = "Année introuvable")
    })
    public ResponseEntity<byte[]> exporter(@PathVariable Long id) {
        AnneeAcademiqueService.ExportCsv export = anneeAcademiqueService.exporterCsv(id);

        ContentDisposition disposition = ContentDisposition.attachment()
                .filename(export.nomFichier(), StandardCharsets.UTF_8)
                .build();

        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, disposition.toString())
                .contentType(new MediaType("text", "csv", StandardCharsets.UTF_8))
                .body(export.contenu());
    }
}
