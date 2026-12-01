package com.campusfix.service;

import com.campusfix.dto.annee.AnneeAcademiqueResponse;
import com.campusfix.dto.annee.ArchivageResponse;
import com.campusfix.dto.annee.PrevisualisationArchivageResponse;
import com.campusfix.dto.ticket.TicketResponse;
import com.campusfix.exception.AucuneAnneeActiveException;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.exception.RegleMetierException;
import com.campusfix.exception.RessourceIntrouvableException;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.ChoixArchivage;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.StatusHistory;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.security.CurrentUserService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Service
public class AnneeAcademiqueService {

    private static final Pattern MOTIF_LIBELLE = Pattern.compile("(\\d{4})\\D+(\\d{4})");
    private static final DateTimeFormatter FORMAT_DATE_HEURE =
            DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    private final AnneeAcademiqueRepository anneeAcademiqueRepository;
    private final TicketRepository ticketRepository;
    private final CurrentUserService currentUserService;
    private final TicketMapper ticketMapper;

    public AnneeAcademiqueService(
            AnneeAcademiqueRepository anneeAcademiqueRepository,
            TicketRepository ticketRepository,
            CurrentUserService currentUserService,
            TicketMapper ticketMapper
    ) {
        this.anneeAcademiqueRepository = anneeAcademiqueRepository;
        this.ticketRepository = ticketRepository;
        this.currentUserService = currentUserService;
        this.ticketMapper = ticketMapper;
    }

    @Transactional(readOnly = true)
    public List<AnneeAcademiqueResponse> lister() {
        return anneeAcademiqueRepository.findAllByOrderByDateDebutDesc().stream()
                .map(this::versResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public PrevisualisationArchivageResponse previsualiser() {
        AnneeAcademique annee = chargerAnneeActive();

        long total = ticketRepository.countByAnneeAcademiqueId(annee.getId());
        long nonClotures = ticketRepository.countByAnneeAcademiqueIdAndStatutNot(
                annee.getId(),
                StatutTicket.CLOTUREE
        );
        NouvelleAnnee nouvelle = calculerNouvelleAnnee(annee, null, null, null);

        return new PrevisualisationArchivageResponse(
                versResponse(annee),
                total,
                total - nonClotures,
                nonClotures,
                nouvelle.libelle(),
                nouvelle.dateDebut(),
                nouvelle.dateFin()
        );
    }

    @Transactional
    public ArchivageResponse archiver(
            boolean confirmation,
            ChoixArchivage choix,
            String nouveauLibelle,
            LocalDate nouvelleDateDebut,
            LocalDate nouvelleDateFin
    ) {
        if (!confirmation) {
            throw new ParametreInvalideException(
                    "L'archivage nécessite une confirmation explicite (confirmation=true)."
            );
        }
        if (choix == null) {
            throw new ParametreInvalideException(
                    "Le choix pour les tickets non clôturés est obligatoire : "
                            + "CLOTURER ou REPORTER."
            );
        }

        AnneeAcademique ancienne = anneeAcademiqueRepository.findActiveForUpdate()
                .orElseThrow(() -> new AucuneAnneeActiveException(
                        "Aucune année académique active à archiver."
                ));

        if (ancienne.isArchivee()) {
            throw new RegleMetierException(
                    "L'année académique active est déjà archivée."
            );
        }

        NouvelleAnnee cible = calculerNouvelleAnnee(
                ancienne,
                nouveauLibelle,
                nouvelleDateDebut,
                nouvelleDateFin
        );

        if (anneeAcademiqueRepository.existsByLibelle(cible.libelle())) {
            throw new RegleMetierException(
                    "Une année académique porte déjà le libellé : "
                            + cible.libelle() + "."
            );
        }

        User administrateur = currentUserService.getUtilisateurConnecte();

        AnneeAcademique nouvelle = anneeAcademiqueRepository.save(
                new AnneeAcademique(
                        cible.libelle(),
                        cible.dateDebut(),
                        cible.dateFin(),
                        true
                )
        );

        List<Ticket> nonClotures = new ArrayList<>(
                ticketRepository.findByAnneeAcademiqueIdAndStatutNot(
                        ancienne.getId(),
                        StatutTicket.CLOTUREE
                )
        );
        nonClotures.sort(Comparator.comparing(Ticket::getId));

        int cloturesAutomatiquement = 0;
        int reportes = 0;

        if (choix == ChoixArchivage.CLOTURER) {
            for (Ticket ticket : nonClotures) {
                StatutTicket ancienStatut = ticket.getStatut();
                ticket.setStatut(StatutTicket.CLOTUREE);
                ticket.ajouterHistorique(new StatusHistory(
                        ticket,
                        ancienStatut,
                        StatutTicket.CLOTUREE,
                        administrateur
                ));
                cloturesAutomatiquement++;
            }
        } else {
            for (Ticket ticket : nonClotures) {
                ticket.setAnneeAcademique(nouvelle);
                ticket.setReference(genererReference(nouvelle));
                ticket.setArchive(false);
                reportes++;
            }
        }

        ancienne.setActive(false);
        ancienne.setArchivee(true);
        anneeAcademiqueRepository.save(ancienne);

        ticketRepository.flush();
        int ticketsArchives = (int) ticketRepository.countByAnneeAcademiqueId(
                ancienne.getId()
        );
        ticketRepository.archiverTicketsDeLAnnee(ancienne.getId());

        return new ArchivageResponse(
                versResponse(ancienne),
                versResponse(nouvelle),
                choix,
                ticketsArchives,
                cloturesAutomatiquement,
                reportes
        );
    }

    @Transactional(readOnly = true)
    public List<TicketResponse> ticketsDeLAnnee(Long id) {
        chargerAnnee(id);
        return ticketRepository.findByAnneeAcademiqueIdOrderByReferenceAsc(id).stream()
                .map(ticketMapper::versResume)
                .toList();
    }

    @Transactional(readOnly = true)
    public ExportCsv exporterCsv(Long id) {
        AnneeAcademique annee = chargerAnnee(id);

        List<TicketResponse> tickets = ticketRepository
                .findByAnneeAcademiqueIdOrderByReferenceAsc(id)
                .stream()
                .map(ticketMapper::versResume)
                .toList();

        StringBuilder contenu = new StringBuilder();
        contenu.append("reference,titre,description,dateCreation,priorite,statut,")
                .append("categorie,createur,agentAssigne,archive\r\n");

        for (TicketResponse ticket : tickets) {
            contenu.append(String.join(
                            ",",
                            champCsv(ticket.reference()),
                            champCsv(ticket.titre()),
                            champCsv(ticket.description()),
                            champCsv(ticket.dateCreation() == null
                                    ? ""
                                    : ticket.dateCreation().format(FORMAT_DATE_HEURE)),
                            champCsv(ticket.priorite() == null
                                    ? ""
                                    : ticket.priorite().name()),
                            champCsv(ticket.statut() == null
                                    ? ""
                                    : ticket.statut().name()),
                            champCsv(ticket.categorie() == null
                                    ? ""
                                    : ticket.categorie().nom()),
                            champCsv(ticket.createur() == null
                                    ? ""
                                    : ticket.createur().email()),
                            champCsv(ticket.agentAssigne() == null
                                    ? ""
                                    : ticket.agentAssigne().email()),
                            champCsv(Boolean.toString(ticket.archive()))
                    ))
                    .append("\r\n");
        }

        return new ExportCsv(
                contenu.toString().getBytes(StandardCharsets.UTF_8),
                nomFichier(annee)
        );
    }

    private AnneeAcademique chargerAnneeActive() {
        AnneeAcademique annee = anneeAcademiqueRepository.findByActiveTrue()
                .orElseThrow(() -> new AucuneAnneeActiveException(
                        "Aucune année académique active."
                ));

        if (annee.isArchivee()) {
            throw new RegleMetierException(
                    "L'année académique active est déjà archivée."
            );
        }

        return annee;
    }

    private AnneeAcademique chargerAnnee(Long id) {
        return anneeAcademiqueRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Année académique introuvable avec l'identifiant " + id + "."
                ));
    }

    private NouvelleAnnee calculerNouvelleAnnee(
            AnneeAcademique ancienne,
            String libelleDemande,
            LocalDate dateDebutDemandee,
            LocalDate dateFinDemandee
    ) {
        String libelle = libelleDemande == null || libelleDemande.isBlank()
                ? deriverLibelle(ancienne)
                : libelleDemande.trim();

        if (libelle.length() > 20) {
            throw new ParametreInvalideException(
                    "Le libellé de la nouvelle année ne doit pas dépasser 20 caractères."
            );
        }

        LocalDate dateDebut = dateDebutDemandee != null
                ? dateDebutDemandee
                : ancienne.getDateDebut().plusYears(1);
        LocalDate dateFin = dateFinDemandee != null
                ? dateFinDemandee
                : ancienne.getDateFin().plusYears(1);

        if (!dateDebut.isBefore(dateFin)) {
            throw new ParametreInvalideException(
                    "La date de début de la nouvelle année doit précéder sa date de fin."
            );
        }

        return new NouvelleAnnee(libelle, dateDebut, dateFin);
    }

    private String deriverLibelle(AnneeAcademique ancienne) {
        Matcher matcher = MOTIF_LIBELLE.matcher(ancienne.getLibelle());

        if (matcher.matches()) {
            int debut = Integer.parseInt(matcher.group(1)) + 1;
            int fin = Integer.parseInt(matcher.group(2)) + 1;
            return debut + "-" + fin;
        }

        return (ancienne.getDateDebut().getYear() + 1)
                + "-"
                + (ancienne.getDateFin().getYear() + 1);
    }

    private String genererReference(AnneeAcademique annee) {
        int compteur = annee.getCompteurReference();
        String reference;

        do {
            if (compteur == Integer.MAX_VALUE) {
                throw new RegleMetierException(
                        "Le compteur de références de l'année académique est épuisé."
                );
            }
            compteur++;
            reference = String.format(
                    Locale.ROOT,
                    "CF-%d-%04d",
                    annee.getDateDebut().getYear(),
                    compteur
            );
        } while (ticketRepository.existsByReference(reference));

        annee.setCompteurReference(compteur);
        return reference;
    }

    private String champCsv(String valeur) {
        String texte = valeur == null ? "" : valeur;
        return "\"" + texte.replace("\"", "\"\"") + "\"";
    }

    private String nomFichier(AnneeAcademique annee) {
        String base = annee.getLibelle().replaceAll("[^A-Za-z0-9._-]+", "-");
        return "campusfix-" + base + ".csv";
    }

    private AnneeAcademiqueResponse versResponse(AnneeAcademique annee) {
        return new AnneeAcademiqueResponse(
                annee.getId(),
                annee.getLibelle(),
                annee.getDateDebut(),
                annee.getDateFin(),
                annee.isActive(),
                annee.isArchivee(),
                annee.getCompteurReference()
        );
    }

    private record NouvelleAnnee(String libelle, LocalDate dateDebut, LocalDate dateFin) {
    }

    public record ExportCsv(byte[] contenu, String nomFichier) {
    }
}
