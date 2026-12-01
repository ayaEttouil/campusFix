package com.campusfix.config;

import com.campusfix.model.Adjoint;
import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Comment;
import com.campusfix.model.Priorite;
import com.campusfix.model.Rapport;
import com.campusfix.model.Role;
import com.campusfix.model.StatutRapport;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.StatusHistory;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.RapportRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.repository.UserRepository;
import jakarta.persistence.EntityManager;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Random;

/**
 * Enrichit la base de démonstration avec des tickets, commentaires, historiques
 * et rapports réalistes. Ne s'exécute que si app.initial-data.enabled=true et
 * app.initial-data.seed-sample-data=true.
 */
@Component
@Order(2)
@ConditionalOnProperty(
        prefix = "app.initial-data",
        name = {"enabled", "seed-sample-data"},
        havingValue = "true"
)
public class SampleDataInitializer implements ApplicationRunner {

    private static final Logger LOGGER = LoggerFactory.getLogger(SampleDataInitializer.class);

    private static final String[] TITRES = {
            "Wifi indisponible en salle B12",
            "Projecteur ne s'allume plus en salle A1",
            "Mot de passe ENT oublié",
            "Climatisation en panne en salle C3",
            "Imprimante bloquée au secrétariat",
            "Câble réseau endommagé au laboratoire",
            "Écran fissuré en salle informatique",
            "Serrure de la porte du laboratoire",
            "Accès VPN impossible",
            "Clavier défectueux en salle B2",
            "Lumière de l'amphithéâtre en panne",
            "Connexion internet très lente",
            "Souris sans fil ne fonctionne plus",
            "Compte étudiant verrouillé",
            "Chauffage bloqué en salle C1",
            "Projecteur affiche uniquement du bleu",
            "Wifi invité inaccessible",
            "Ordinateur ne démarre plus",
            "Porte de la salle B4 coincée",
            "Identifiant de messagerie perdu",
            "Micro de l'amphithéâtre sans son",
            "Câble HDMI manquant",
            "Écran de la salle de réunion",
            "Accès à la plateforme e-learning",
            "Climatisation trop froide en salle A2",
            "Prise électrique endommagée",
            "Imprimante sans toner",
            "Wifi coupe en boucle au 2e étage",
            "Souris cassée en salle informatique",
            "Compte email bloqué",
            "Tableau interactif ne répond pas",
            "Badge d'accès non reconnu",
            "Réseau filaire indisponible",
            "Batterie d'ordinateur portable HS",
            "Chauffage ne s'allume pas",
            "Accès au dossier partagé refusé",
            "Projecteur sans son",
            "Wifi faible au 2e étage",
            "Casque audio défectueux",
            "Porte vitrée ne ferme pas"
    };

    private static final String[] LIEUX = {
            "salle B12",
            "salle A1",
            "bureau des étudiants",
            "salle C3",
            "secrétariat",
            "laboratoire réseau",
            "salle informatique",
            "laboratoire",
            "amphithéâtre",
            "salle de réunion"
    };

    private final InitialDataProperties properties;
    private final UserRepository userRepository;
    private final AgentRepository agentRepository;
    private final CategoryRepository categoryRepository;
    private final AnneeAcademiqueRepository anneeAcademiqueRepository;
    private final TicketRepository ticketRepository;
    private final RapportRepository rapportRepository;
    private final PasswordEncoder passwordEncoder;
    private final EntityManager entityManager;

    public SampleDataInitializer(
            InitialDataProperties properties,
            UserRepository userRepository,
            AgentRepository agentRepository,
            CategoryRepository categoryRepository,
            AnneeAcademiqueRepository anneeAcademiqueRepository,
            TicketRepository ticketRepository,
            RapportRepository rapportRepository,
            PasswordEncoder passwordEncoder,
            EntityManager entityManager
    ) {
        this.properties = properties;
        this.userRepository = userRepository;
        this.agentRepository = agentRepository;
        this.categoryRepository = categoryRepository;
        this.anneeAcademiqueRepository = anneeAcademiqueRepository;
        this.ticketRepository = ticketRepository;
        this.rapportRepository = rapportRepository;
        this.passwordEncoder = passwordEncoder;
        this.entityManager = entityManager;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        AnneeAcademique annee = anneeAcademiqueRepository.findByActiveTrue().orElse(null);
        List<Category> categories = categoryRepository.findAllByOrderByNomAsc();

        if (annee == null || categories.isEmpty()) {
            LOGGER.warn(
                    "Données de démonstration ignorées : année active ou catégories absentes."
            );
            return;
        }

        creerUtilisateursSupplementaires();

        List<User> createurs = userRepository.findAllByOrderByNomAsc().stream()
                .filter(utilisateur -> utilisateur.getRole() == Role.USER)
                .toList();
        List<Agent> agents = agentRepository.findByActifTrueOrderByNomAsc();

        if (createurs.isEmpty() || agents.isEmpty()) {
            LOGGER.warn(
                    "Données de démonstration ignorées : aucun créateur ou agent disponible."
            );
            return;
        }

        if (ticketRepository.count() == 0) {
            creerTickets(annee, categories, createurs, agents);
        } else {
            LOGGER.info(
                    "Tickets existants détectés ({}), seed des tickets ignoré.",
                    ticketRepository.count()
            );
        }

        if (rapportRepository.count() == 0) {
            creerRapports();
        }
    }

    private void creerUtilisateursSupplementaires() {
        List<UtilisateurDemo> supplementaires = List.of(
                new UtilisateurDemo("Adjoint Deux", "adjoint2@campusfix.ma", Role.ADJOINT),
                new UtilisateurDemo("Agent Réseau", "agent.reseau@campusfix.ma", Role.AGENT),
                new UtilisateurDemo("Agent Matériel", "agent.materiel@campusfix.ma", Role.AGENT),
                new UtilisateurDemo("Agent Salle", "agent.salle@campusfix.ma", Role.AGENT),
                new UtilisateurDemo("Lina Martin", "etudiant2@campusfix.ma", Role.USER),
                new UtilisateurDemo("Youssef Amrani", "etudiant3@campusfix.ma", Role.USER),
                new UtilisateurDemo("Sara Benali", "etudiant4@campusfix.ma", Role.USER)
        );

        String motDePasse = passwordEncoder.encode(properties.getMotDePasseDemo());
        int crees = 0;

        for (UtilisateurDemo definition : supplementaires) {
            String email = normaliserEmail(definition.email());
            if (userRepository.existsByEmailIgnoreCase(email)) {
                continue;
            }

            User utilisateur = switch (definition.role()) {
                case USER -> new User(definition.nom(), email, motDePasse, true);
                case AGENT -> new Agent(definition.nom(), email, motDePasse, true);
                case ADJOINT -> new Adjoint(definition.nom(), email, motDePasse, true);
                case ADMIN -> throw new IllegalStateException(
                        "Aucun administrateur supplémentaire n'est attendu."
                );
            };

            userRepository.save(utilisateur);
            crees++;
        }

        if (crees > 0) {
            LOGGER.info("{} utilisateurs de démonstration supplémentaires créés.", crees);
        }
    }

    private void creerTickets(
            AnneeAcademique annee,
            List<Category> categories,
            List<User> createurs,
            List<Agent> agents
    ) {
        List<StatutTicket> statuts = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            statuts.add(StatutTicket.NOUVELLE);
        }
        for (int i = 0; i < 10; i++) {
            statuts.add(StatutTicket.EN_COURS);
        }
        for (int i = 0; i < 8; i++) {
            statuts.add(StatutTicket.EN_ATTENTE);
        }
        for (int i = 0; i < 12; i++) {
            statuts.add(StatutTicket.CLOTUREE);
        }
        Collections.shuffle(statuts, new Random(20261124L));

        List<Priorite> priorites = new ArrayList<>();
        for (int i = 0; i < 12; i++) {
            priorites.add(Priorite.HAUTE);
        }
        for (int i = 0; i < 20; i++) {
            priorites.add(Priorite.MOYENNE);
        }
        for (int i = 0; i < 8; i++) {
            priorites.add(Priorite.BASSE);
        }
        Collections.shuffle(priorites, new Random(20261124L));

        LocalDateTime debut = annee.getDateDebut().atTime(8, 30);
        LocalDateTime fin = LocalDateTime.now().minusHours(2);
        if (fin.isBefore(debut.plusDays(1))) {
            fin = debut.plusDays(1);
        }
        long minutesDisponibles = Math.max(
                ChronoUnit.MINUTES.between(debut, fin),
                TITRES.length
        );

        List<Ticket> tickets = new ArrayList<>();
        List<LocalDateTime> datesCreation = new ArrayList<>();
        int compteur = annee.getCompteurReference();

        for (int index = 0; index < TITRES.length; index++) {
            StatutTicket statut = statuts.get(index);
            Agent agent = statut == StatutTicket.NOUVELLE
                    ? null
                    : agents.get(index % agents.size());
            User createur = createurs.get(index % createurs.size());
            Category categorie = categories.get(index % categories.size());
            LocalDateTime dateCreation = debut.plusMinutes(
                    (minutesDisponibles * index) / Math.max(1, TITRES.length - 1)
            ).plusMinutes(index % 17);

            compteur++;
            Ticket ticket = new Ticket();
            ticket.setReference(String.format(
                    Locale.ROOT,
                    "CF-%d-%04d",
                    annee.getDateDebut().getYear(),
                    compteur
            ));
            ticket.setTitre(TITRES[index]);
            ticket.setDescription(
                    "Un problème a été signalé : " + TITRES[index]
                            + ". Lieu concerné : " + LIEUX[index % LIEUX.length]
                            + ". Merci d'intervenir dans les meilleurs délais."
            );
            ticket.setPriorite(priorites.get(index));
            ticket.setStatut(statut);
            ticket.setCategorie(categorie);
            ticket.setCreateur(createur);
            ticket.setAgentAssigne(agent);
            ticket.setAnneeAcademique(annee);
            ticket.setArchive(false);

            ticket.ajouterHistorique(new StatusHistory(
                    ticket,
                    null,
                    StatutTicket.NOUVELLE,
                    createur
            ));

            if (statut != StatutTicket.NOUVELLE && agent != null) {
                ticket.ajouterHistorique(new StatusHistory(
                        ticket,
                        StatutTicket.NOUVELLE,
                        StatutTicket.EN_COURS,
                        agent
                ));

                if (statut == StatutTicket.EN_ATTENTE) {
                    ticket.ajouterHistorique(new StatusHistory(
                            ticket,
                            StatutTicket.EN_COURS,
                            StatutTicket.EN_ATTENTE,
                            agent
                    ));
                }

                if (statut == StatutTicket.CLOTUREE) {
                    ticket.ajouterHistorique(new StatusHistory(
                            ticket,
                            StatutTicket.EN_COURS,
                            StatutTicket.CLOTUREE,
                            agent
                    ));
                }

                ticket.ajouterCommentaire(new Comment(
                        ticket,
                        agent,
                        "Prise en charge de la demande. Une intervention est planifiée."
                ));

                if (statut == StatutTicket.CLOTUREE) {
                    ticket.ajouterCommentaire(new Comment(
                            ticket,
                            agent,
                            "Problème résolu. Le ticket est clôturé."
                    ));
                }
            }

            if (index % 3 == 0) {
                ticket.ajouterCommentaire(new Comment(
                        ticket,
                        createur,
                        "Merci pour votre retour. Je reste disponible si nécessaire."
                ));
            }

            tickets.add(ticket);
            datesCreation.add(dateCreation);
        }

        ticketRepository.saveAll(tickets);
        ticketRepository.flush();

        annee.setCompteurReference(compteur);
        anneeAcademiqueRepository.save(annee);

        for (int index = 0; index < tickets.size(); index++) {
            Ticket ticket = tickets.get(index);
            LocalDateTime creation = datesCreation.get(index);

            entityManager.createNativeQuery(
                            "update tickets set date_creation = :date where id = :id"
                    )
                    .setParameter("date", creation)
                    .setParameter("id", ticket.getId())
                    .executeUpdate();

            for (StatusHistory historique : ticket.getHistorique()) {
                LocalDateTime dateHistorique = switch (historique.getNouveauStatut()) {
                    case NOUVELLE -> creation.plusMinutes(30);
                    case EN_COURS -> creation.plusHours(5);
                    case EN_ATTENTE -> creation.plusHours(30);
                    case CLOTUREE -> creation.plusHours(72);
                };

                entityManager.createNativeQuery(
                                "update status_history set date_changement = :date where id = :id"
                        )
                        .setParameter("date", dateHistorique)
                        .setParameter("id", historique.getId())
                        .executeUpdate();
            }

            int indexCommentaire = 0;
            for (Comment commentaire : ticket.getCommentaires()) {
                LocalDateTime dateCommentaire = creation.plusHours(
                        8L + indexCommentaire * 24L
                );
                entityManager.createNativeQuery(
                                "update comments set date_commentaire = :date where id = :id"
                        )
                        .setParameter("date", dateCommentaire)
                        .setParameter("id", commentaire.getId())
                        .executeUpdate();
                indexCommentaire++;
            }
        }

        entityManager.flush();
        entityManager.clear();

        LOGGER.info(
                "{} tickets de démonstration créés avec historiques et commentaires.",
                tickets.size()
        );
    }

    private void creerRapports() {
        List<Adjoint> adjoints = userRepository.findAllByOrderByNomAsc().stream()
                .filter(utilisateur -> utilisateur instanceof Adjoint)
                .map(utilisateur -> (Adjoint) utilisateur)
                .toList();

        if (adjoints.isEmpty()) {
            LOGGER.warn("Aucun adjoint disponible pour les rapports de démonstration.");
            return;
        }

        Adjoint principal = adjoints.get(0);
        Adjoint second = adjoints.size() > 1 ? adjoints.get(1) : principal;

        List<Rapport> rapports = List.of(
                new Rapport(
                        "Bilan réseau — novembre",
                        "2026-2027",
                        "Synthèse des interventions réseau du mois. "
                                + "Les incidents wifi restent la priorité principale.",
                        principal
                ),
                new Rapport(
                        "Bilan matériel — octobre",
                        "2025-2026",
                        "Remplacement de plusieurs projecteurs et claviers. "
                                + "Le stock de câbles HDMI est à réapprovisionner.",
                        principal
                ),
                new Rapport(
                        "Bilan annuel — 2024-2025",
                        "2024-2025",
                        "Rapport annuel des interventions. "
                                + "Les délais de traitement se sont améliorés au second semestre.",
                        principal
                ),
                new Rapport(
                        "Bilan réseau — trimestre 1",
                        "2026-2027",
                        "Suivi des incidents réseau et des accès VPN. "
                                + "Une campagne de vérification des prises est prévue.",
                        second
                ),
                new Rapport(
                        "Bilan des salles — 2025-2026",
                        "2025-2026",
                        "État des équipements des salles de cours et des salles de réunion.",
                        second
                ),
                new Rapport(
                        "Bilan de démonstration",
                        "2024-2025",
                        "Brouillon de travail pour le prochain bilan annuel.",
                        second
                )
        );

        rapports.get(0).setStatut(StatutRapport.BROUILLON);
        rapports.get(1).setStatut(StatutRapport.ENVOYE);
        rapports.get(2).setStatut(StatutRapport.LU);
        rapports.get(3).setStatut(StatutRapport.ENVOYE);
        rapports.get(4).setStatut(StatutRapport.LU);
        rapports.get(5).setStatut(StatutRapport.BROUILLON);

        rapportRepository.saveAll(rapports);
        rapportRepository.flush();

        LocalDateTime base = LocalDateTime.now().minusDays(45);
        for (int index = 0; index < rapports.size(); index++) {
            entityManager.createNativeQuery(
                            "update rapports set date_creation = :date where id = :id"
                    )
                    .setParameter("date", base.plusDays(index * 7L))
                    .setParameter("id", rapports.get(index).getId())
                    .executeUpdate();
        }

        entityManager.flush();
        entityManager.clear();

        LOGGER.info("{} rapports de démonstration créés.", rapports.size());
    }

    private String normaliserEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private record UtilisateurDemo(String nom, String email, Role role) {
    }
}
