package com.campusfix.config;

import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Comment;
import com.campusfix.model.Priorite;
import com.campusfix.model.Role;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.StatusHistory;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.repository.UserRepository;
import jakarta.persistence.EntityManager;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Crée un nouveau jeu de données dans l'année académique active, destiné aux
 * démonstrations après l'archivage des années précédentes. Le seed ajoute
 * principalement des demandes traitées et clôturées, ainsi que quelques
 * demandes en cours pour alimenter les tableaux de bord et les filtres.
 *
 * <p>Il ne modifie jamais les tickets des années archivées et ne s'exécute que
 * si {@code app.initial-data.enabled=true} et
 * {@code app.initial-data.seed-new-dataset=true}. L'opération est idempotente :
 * si l'année active contient déjà des tickets, aucun doublon n'est créé.</p>
 */
@Component
@Order(3)
@ConditionalOnProperty(
        prefix = "app.initial-data",
        name = "enabled",
        havingValue = "true"
)
public class NouveauJeuDonneesInitializer implements ApplicationRunner {

    private static final Logger LOGGER = LoggerFactory.getLogger(NouveauJeuDonneesInitializer.class);

    private static final List<ModeleDemande> MODELES = List.of(
            // 20 demandes traitées et clôturées
            new ModeleDemande(
                    "Wifi instable dans le bâtiment B", "Réseau", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "bâtiment B",
                    "Le signal wifi coupe plusieurs fois par heure dans les salles du bâtiment B.",
                    "Point d'accès remplacé et canal wifi ajusté."
            ),
            new ModeleDemande(
                    "Projecteur sans image en salle A12", "Matériel", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "salle A12",
                    "Le projecteur s'allume mais n'affiche aucune image depuis le poste de cours.",
                    "Câble HDMI remplacé et entrée source corrigée."
            ),
            new ModeleDemande(
                    "Compte étudiant verrouillé après erreurs", "Compte", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "scolarité",
                    "Le compte étudiant est verrouillé après plusieurs tentatives de connexion.",
                    "Compte déverrouillé et mot de passe réinitialisé."
            ),
            new ModeleDemande(
                    "Climatisation bloquée en salle C2", "Salle", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "salle C2",
                    "La climatisation souffle de l'air chaud en continu malgré le thermostat.",
                    "Filtre nettoyé et thermostat recalibré."
            ),
            new ModeleDemande(
                    "Imprimante du secrétariat bourrée", "Matériel", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "secrétariat",
                    "L'imprimante bloque à chaque impression et affiche une erreur de bourrage.",
                    "Bourrage retiré et rouleau d'entraînement nettoyé."
            ),
            new ModeleDemande(
                    "Accès VPN refusé aux enseignants", "Réseau", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "bureau des enseignants",
                    "Le client VPN renvoie une erreur d'authentification pour plusieurs comptes.",
                    "Profil VPN renouvelé et certificat mis à jour."
            ),
            new ModeleDemande(
                    "Serrure de la salle B05 bloquée", "Salle", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "salle B05",
                    "La porte de la salle B05 ne se verrouille plus correctement en fin de journée.",
                    "Cylindre remplacé par le service technique."
            ),
            new ModeleDemande(
                    "Écran fissuré en salle informatique 2", "Matériel", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "salle informatique 2",
                    "L'écran du poste 4 présente une fissure et des lignes verticales.",
                    "Écran remplacé par un modèle de stock."
            ),
            new ModeleDemande(
                    "Mot de passe ENT oublié", "Compte", Priorite.BASSE,
                    StatutTicket.CLOTUREE, "accueil",
                    "L'étudiant ne parvient plus à se connecter à son espace ENT.",
                    "Lien de réinitialisation envoyé et compte testé."
            ),
            new ModeleDemande(
                    "Wifi invité inaccessible au hall", "Réseau", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "hall principal",
                    "Le réseau wifi invité n'apparaît plus dans la liste des réseaux.",
                    "Contrôleur redémarré et SSID republié."
            ),
            new ModeleDemande(
                    "Tableau interactif ne répond plus", "Matériel", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "salle A03",
                    "Le tableau interactif ne réagit plus au tactile ni au stylet.",
                    "Firmware mis à jour et câble USB remplacé."
            ),
            new ModeleDemande(
                    "Éclairage de l'amphithéâtre en panne", "Salle", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "amphithéâtre",
                    "Deux rangées de néons ne s'allument plus dans l'amphithéâtre.",
                    "Ballasts et tubes défectueux remplacés."
            ),
            new ModeleDemande(
                    "Partage réseau inaccessible au laboratoire", "Réseau", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "laboratoire réseau",
                    "Le lecteur réseau partagé n'est plus accessible depuis les postes du laboratoire.",
                    "Droits du groupe corrigés et partage remonté."
            ),
            new ModeleDemande(
                    "Clavier défectueux en salle B02", "Matériel", Priorite.BASSE,
                    StatutTicket.CLOTUREE, "salle B02",
                    "Plusieurs touches du clavier ne répondent plus.",
                    "Clavier remplacé."
            ),
            new ModeleDemande(
                    "Badge d'accès non reconnu", "Compte", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "entrée principale",
                    "Le badge est refusé par le lecteur de l'entrée principale.",
                    "Badge réenregistré et synchronisé."
            ),
            new ModeleDemande(
                    "Chauffage bloqué en salle C1", "Salle", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "salle C1",
                    "Le radiateur reste bloqué à haute température et ne répond plus au thermostat.",
                    "Vanne thermostatique remplacée."
            ),
            new ModeleDemande(
                    "Connexion internet très lente", "Réseau", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "bibliothèque",
                    "La navigation est très lente depuis la zone de travail de la bibliothèque.",
                    "Lien saturé identifié et qualité de service ajustée."
            ),
            new ModeleDemande(
                    "Imprimante sans toner", "Matériel", Priorite.BASSE,
                    StatutTicket.CLOTUREE, "salle des professeurs",
                    "Les impressions sortent très pâles et le voyant de toner est allumé.",
                    "Cartouche de toner remplacée."
            ),
            new ModeleDemande(
                    "Portail e-learning indisponible", "Réseau", Priorite.HAUTE,
                    StatutTicket.CLOTUREE, "site universitaire",
                    "Le portail e-learning affiche une erreur 502 depuis la page d'accueil.",
                    "Service redémarré et certificat renouvelé."
            ),
            new ModeleDemande(
                    "Porte vitrée de la salle de réunion", "Salle", Priorite.MOYENNE,
                    StatutTicket.CLOTUREE, "salle de réunion",
                    "La porte vitrée ne ferme plus correctement et reste entrouverte.",
                    "Pêne et ferme-porte réglés."
            ),
            // 5 demandes en cours
            new ModeleDemande(
                    "Micro de l'amphithéâtre sans son", "Matériel", Priorite.HAUTE,
                    StatutTicket.EN_COURS, "amphithéâtre",
                    "Le micro sans fil ne diffuse aucun son dans les enceintes de la salle.",
                    null
            ),
            new ModeleDemande(
                    "Compte email bloqué", "Compte", Priorite.MOYENNE,
                    StatutTicket.EN_COURS, "bureau des étudiants",
                    "La boîte mail est suspendue après un dépassement de quota inhabituel.",
                    null
            ),
            new ModeleDemande(
                    "Ordinateur du bureau 204 ne démarre plus", "Matériel", Priorite.HAUTE,
                    StatutTicket.EN_COURS, "bureau 204",
                    "L'ordinateur reste bloqué sur l'écran de démarrage du fabricant.",
                    null
            ),
            new ModeleDemande(
                    "Réseau filaire coupé en salle A08", "Réseau", Priorite.HAUTE,
                    StatutTicket.EN_COURS, "salle A08",
                    "Les prises murales ne donnent plus de connexion filaire dans la salle A08.",
                    null
            ),
            new ModeleDemande(
                    "Câble réseau abîmé au laboratoire", "Réseau", Priorite.MOYENNE,
                    StatutTicket.EN_COURS, "laboratoire",
                    "Un câble réseau est dénudé près d'une table et la connexion est instable.",
                    null
            ),
            // 3 demandes en attente
            new ModeleDemande(
                    "Souris sans fil ne répond pas", "Matériel", Priorite.BASSE,
                    StatutTicket.EN_ATTENTE, "salle B12",
                    "La souris sans fil ne répond plus malgré le changement des piles.",
                    null
            ),
            new ModeleDemande(
                    "Wifi faible au deuxième étage", "Réseau", Priorite.MOYENNE,
                    StatutTicket.EN_ATTENTE, "deuxième étage",
                    "Le signal wifi est très faible dans les couloirs du deuxième étage.",
                    null
            ),
            new ModeleDemande(
                    "Vidéoprojecteur de la salle C04", "Matériel", Priorite.MOYENNE,
                    StatutTicket.EN_ATTENTE, "salle C04",
                    "L'image du vidéoprojecteur clignote par intermittence pendant les cours.",
                    null
            ),
            // 2 nouvelles demandes
            new ModeleDemande(
                    "Chaise cassée en salle B10", "Salle", Priorite.BASSE,
                    StatutTicket.NOUVELLE, "salle B10",
                    "Un pied de chaise est cassé et la chaise n'est plus stable.",
                    null
            ),
            new ModeleDemande(
                    "Accès à l'imprimante partagée", "Compte", Priorite.BASSE,
                    StatutTicket.NOUVELLE, "salle des professeurs",
                    "Un nouvel utilisateur n'a pas accès à l'imprimante partagée de la salle.",
                    null
            )
    );

    private final InitialDataProperties properties;
    private final UserRepository userRepository;
    private final AgentRepository agentRepository;
    private final CategoryRepository categoryRepository;
    private final AnneeAcademiqueRepository anneeAcademiqueRepository;
    private final TicketRepository ticketRepository;
    private final EntityManager entityManager;

    public NouveauJeuDonneesInitializer(
            InitialDataProperties properties,
            UserRepository userRepository,
            AgentRepository agentRepository,
            CategoryRepository categoryRepository,
            AnneeAcademiqueRepository anneeAcademiqueRepository,
            TicketRepository ticketRepository,
            EntityManager entityManager
    ) {
        this.properties = properties;
        this.userRepository = userRepository;
        this.agentRepository = agentRepository;
        this.categoryRepository = categoryRepository;
        this.anneeAcademiqueRepository = anneeAcademiqueRepository;
        this.ticketRepository = ticketRepository;
        this.entityManager = entityManager;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!properties.isSeedNewDataset()) {
            return;
        }

        AnneeAcademique annee = anneeAcademiqueRepository.findByActiveTrue().orElse(null);
        if (annee == null || annee.isArchivee()) {
            LOGGER.warn(
                    "Nouveau jeu de données ignoré : aucune année académique active non archivée."
            );
            return;
        }

        String marqueur = MODELES.get(0).titre();
        if (ticketRepository.existsByAnneeAcademiqueIdAndTitreIgnoreCase(
                annee.getId(),
                marqueur
        )) {
            LOGGER.info(
                    "Nouveau jeu de données ignoré : l'année {} le contient déjà.",
                    annee.getLibelle()
            );
            return;
        }

        long ticketsExistants = ticketRepository.countByAnneeAcademiqueId(annee.getId());
        if (ticketsExistants > 0) {
            LOGGER.info(
                    "Nouveau jeu de données ajouté à l'année {} en complément de {} ticket(s) existant(s).",
                    annee.getLibelle(),
                    ticketsExistants
            );
        }

        List<Category> categories = categoryRepository.findAllByOrderByNomAsc();
        List<User> createurs = userRepository.findAllByOrderByNomAsc().stream()
                .filter(utilisateur -> utilisateur.getRole() == Role.USER && utilisateur.isActif())
                .toList();
        List<Agent> agents = agentRepository.findByActifTrueOrderByNomAsc();

        if (categories.isEmpty() || createurs.isEmpty() || agents.isEmpty()) {
            LOGGER.warn(
                    "Nouveau jeu de données ignoré : catégories, utilisateurs ou agents manquants."
            );
            return;
        }

        creerDemandes(annee, categories, createurs, agents);
    }

    private void creerDemandes(
            AnneeAcademique annee,
            List<Category> categories,
            List<User> createurs,
            List<Agent> agents
    ) {
        List<ModeleDemande> cloturees = MODELES.stream()
                .filter(modele -> modele.statut() == StatutTicket.CLOTUREE)
                .toList();
        List<ModeleDemande> actives = MODELES.stream()
                .filter(modele -> modele.statut() != StatutTicket.CLOTUREE)
                .toList();

        LocalDateTime dateMin = annee.getDateDebut().atTime(8, 30);
        LocalDateTime dateMax = annee.getDateFin().atTime(17, 0);
        LocalDateTime maintenant = LocalDateTime.now().minusHours(1);
        if (maintenant.isBefore(dateMax)) {
            dateMax = maintenant;
        }
        if (dateMax.isBefore(dateMin.plusDays(30))) {
            // Année active créée par anticipation : on étale le jeu de données
            // sur les premières semaines de l'année académique.
            dateMax = dateMin.plusDays(45);
        }

        LocalDateTime finCloturees = dateMax.minusDays(13);
        LocalDateTime debutActives = dateMax.minusDays(11);
        LocalDateTime finActives = dateMax.minusDays(2);

        List<Ticket> tickets = new ArrayList<>();
        Map<Ticket, LocalDateTime> datesCreation = new IdentityHashMap<>();
        Map<StatusHistory, LocalDateTime> datesHistorique = new IdentityHashMap<>();
        Map<Comment, LocalDateTime> datesCommentaire = new IdentityHashMap<>();

        int compteur = annee.getCompteurReference();

        for (int index = 0; index < cloturees.size(); index++) {
            ModeleDemande modele = cloturees.get(index);
            LocalDateTime creation = repartir(dateMin, finCloturees, index, cloturees.size());
            String reference = genererReference(annee, compteur);
            compteur = extraireCompteur(reference);

            LocalDateTime priseEnCharge = creation.plusHours(2 + (index % 6));
            boolean viaAttente = index % 4 == 3;
            LocalDateTime miseEnAttente = null;
            LocalDateTime reprise = null;
            LocalDateTime cloture;

            if (viaAttente) {
                miseEnAttente = priseEnCharge.plusHours(10 + (index % 8));
                reprise = miseEnAttente.plusHours(12 + (index % 5) * 4L);
                cloture = reprise.plusHours(8 + (index % 12));
            } else {
                cloture = priseEnCharge.plusHours(18 + (index % 6) * 8L);
            }

            Ticket ticket = nouvelleDemande(
                    reference, annee, modele, categories, createurs, agents, index
            );
            datesCreation.put(ticket, creation);
            User createur = ticket.getCreateur();
            Agent agent = ticket.getAgentAssigne();

            historique(ticket, datesHistorique, null, StatutTicket.NOUVELLE, createur, creation.plusMinutes(5));
            historique(ticket, datesHistorique, StatutTicket.NOUVELLE, StatutTicket.EN_COURS, agent, priseEnCharge);
            commentaire(ticket, datesCommentaire, agent,
                    "Prise en charge de la demande. Diagnostic en cours.",
                    priseEnCharge.plusMinutes(15));

            if (viaAttente) {
                historique(ticket, datesHistorique, StatutTicket.EN_COURS, StatutTicket.EN_ATTENTE,
                        agent, miseEnAttente);
                commentaire(ticket, datesCommentaire, agent,
                        "Intervention en attente : pièce ou validation nécessaire.",
                        miseEnAttente.plusMinutes(10));
                historique(ticket, datesHistorique, StatutTicket.EN_ATTENTE, StatutTicket.EN_COURS,
                        agent, reprise);
            }

            historique(ticket, datesHistorique, StatutTicket.EN_COURS, StatutTicket.CLOTUREE, agent, cloture);
            if (index % 2 == 0) {
                commentaire(ticket, datesCommentaire, createur,
                        "Merci pour votre intervention, le problème est résolu.",
                        cloture.minusHours(2));
            }
            commentaire(ticket, datesCommentaire, agent, modele.resolution(), cloture);
            tickets.add(ticket);
        }

        for (int index = 0; index < actives.size(); index++) {
            ModeleDemande modele = actives.get(index);
            LocalDateTime creation = repartir(debutActives, finActives, index, actives.size());
            String reference = genererReference(annee, compteur);
            compteur = extraireCompteur(reference);

            Ticket ticket = nouvelleDemande(
                    reference, annee, modele, categories, createurs, agents, cloturees.size() + index
            );
            datesCreation.put(ticket, creation);
            User createur = ticket.getCreateur();
            Agent agent = ticket.getAgentAssigne();

            historique(ticket, datesHistorique, null, StatutTicket.NOUVELLE, createur, creation.plusMinutes(5));
            if (modele.statut() == StatutTicket.NOUVELLE) {
                tickets.add(ticket);
                continue;
            }

            LocalDateTime priseEnCharge = creation.plusHours(2 + (index % 5));
            historique(ticket, datesHistorique, StatutTicket.NOUVELLE, StatutTicket.EN_COURS,
                    agent, priseEnCharge);
            commentaire(ticket, datesCommentaire, agent,
                    "Prise en charge de la demande. Diagnostic en cours.",
                    priseEnCharge.plusMinutes(15));

            if (modele.statut() == StatutTicket.EN_ATTENTE) {
                LocalDateTime miseEnAttente = priseEnCharge.plusHours(6 + (index % 8));
                historique(ticket, datesHistorique, StatutTicket.EN_COURS, StatutTicket.EN_ATTENTE,
                        agent, miseEnAttente);
                commentaire(ticket, datesCommentaire, agent,
                        "Intervention en attente : pièce ou validation nécessaire.",
                        miseEnAttente.plusMinutes(10));
            }
            tickets.add(ticket);
        }

        ticketRepository.saveAll(tickets);
        ticketRepository.flush();

        for (Map.Entry<Ticket, LocalDateTime> entree : datesCreation.entrySet()) {
            entityManager.createNativeQuery(
                            "update tickets set date_creation = :date where id = :id"
                    )
                    .setParameter("date", entree.getValue())
                    .setParameter("id", entree.getKey().getId())
                    .executeUpdate();
        }
        for (Map.Entry<StatusHistory, LocalDateTime> entree : datesHistorique.entrySet()) {
            entityManager.createNativeQuery(
                            "update status_history set date_changement = :date where id = :id"
                    )
                    .setParameter("date", entree.getValue())
                    .setParameter("id", entree.getKey().getId())
                    .executeUpdate();
        }
        for (Map.Entry<Comment, LocalDateTime> entree : datesCommentaire.entrySet()) {
            entityManager.createNativeQuery(
                            "update comments set date_commentaire = :date where id = :id"
                    )
                    .setParameter("date", entree.getValue())
                    .setParameter("id", entree.getKey().getId())
                    .executeUpdate();
        }

        annee.setCompteurReference(compteur);
        anneeAcademiqueRepository.save(annee);

        entityManager.flush();
        entityManager.clear();

        long nbCloturees = MODELES.stream()
                .filter(modele -> modele.statut() == StatutTicket.CLOTUREE)
                .count();
        long nbEnCours = MODELES.stream()
                .filter(modele -> modele.statut() == StatutTicket.EN_COURS)
                .count();
        long nbEnAttente = MODELES.stream()
                .filter(modele -> modele.statut() == StatutTicket.EN_ATTENTE)
                .count();
        long nbNouvelles = MODELES.stream()
                .filter(modele -> modele.statut() == StatutTicket.NOUVELLE)
                .count();

        LOGGER.info(
                "Nouveau jeu de données créé pour l'année {} : {} demandes "
                        + "({} clôturées, {} en cours, {} en attente, {} nouvelles).",
                annee.getLibelle(),
                tickets.size(),
                nbCloturees,
                nbEnCours,
                nbEnAttente,
                nbNouvelles
        );
    }

    private Ticket nouvelleDemande(
            String reference,
            AnneeAcademique annee,
            ModeleDemande modele,
            List<Category> categories,
            List<User> createurs,
            List<Agent> agents,
            int index
    ) {
        Ticket ticket = new Ticket();
        ticket.setReference(reference);
        ticket.setTitre(modele.titre());
        ticket.setDescription(
                "Un problème a été signalé : " + modele.probleme()
                        + " Lieu concerné : " + modele.lieu()
                        + ". Merci d'intervenir dans les meilleurs délais."
        );
        ticket.setPriorite(modele.priorite());
        ticket.setStatut(modele.statut());
        ticket.setCategorie(trouverCategorie(categories, modele.categorie(), index));
        ticket.setCreateur(createurs.get(index % createurs.size()));
        ticket.setAgentAssigne(
                modele.statut() == StatutTicket.NOUVELLE
                        ? null
                        : agents.get(index % agents.size())
        );
        ticket.setAnneeAcademique(annee);
        ticket.setArchive(false);
        return ticket;
    }

    private String genererReference(AnneeAcademique annee, int compteur) {
        int prochain = compteur;
        String reference;
        do {
            prochain++;
            reference = String.format(
                    Locale.ROOT,
                    "CF-%d-%04d",
                    annee.getDateDebut().getYear(),
                    prochain
            );
        } while (ticketRepository.existsByReference(reference));
        return reference;
    }

    private int extraireCompteur(String reference) {
        return Integer.parseInt(reference.substring(reference.lastIndexOf('-') + 1));
    }

    private Category trouverCategorie(List<Category> categories, String nom, int index) {
        return categories.stream()
                .filter(categorie -> categorie.getNom().equalsIgnoreCase(nom))
                .findFirst()
                .orElseGet(() -> categories.get(index % categories.size()));
    }

    private LocalDateTime repartir(LocalDateTime debut, LocalDateTime fin, int index, int total) {
        if (total <= 1) {
            return debut;
        }
        long minutes = Math.max(0, ChronoUnit.MINUTES.between(debut, fin));
        LocalDateTime date = debut.plusMinutes((minutes * index) / (total - 1));
        return date.withSecond(0).withNano(0);
    }

    private void historique(
            Ticket ticket,
            Map<StatusHistory, LocalDateTime> dates,
            StatutTicket ancien,
            StatutTicket nouveau,
            User auteur,
            LocalDateTime date
    ) {
        StatusHistory entree = new StatusHistory(ticket, ancien, nouveau, auteur);
        ticket.ajouterHistorique(entree);
        dates.put(entree, date);
    }

    private void commentaire(
            Ticket ticket,
            Map<Comment, LocalDateTime> dates,
            User auteur,
            String texte,
            LocalDateTime date
    ) {
        Comment commentaire = new Comment(ticket, auteur, texte);
        ticket.ajouterCommentaire(commentaire);
        dates.put(commentaire, date);
    }

    private record ModeleDemande(
            String titre,
            String categorie,
            Priorite priorite,
            StatutTicket statut,
            String lieu,
            String probleme,
            String resolution
    ) {
    }
}
