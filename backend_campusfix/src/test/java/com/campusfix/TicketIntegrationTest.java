package com.campusfix;

import com.campusfix.model.Adjoint;
import com.campusfix.model.Admin;
import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.repository.UserRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class TicketIntegrationTest {

    private static final String MOT_DE_PASSE = "Secret123!";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private AgentRepository agentRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private AnneeAcademiqueRepository anneeAcademiqueRepository;

    @Autowired
    private TicketRepository ticketRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    private Category reseau;
    private Category materiel;
    private Category compte;

    private AnneeAcademique annee;

    private User utilisateur1;
    private User utilisateur2;
    private Agent agent1;
    private Agent agent2;
    private User adjoint;
    private User admin;

    private String tokenUtilisateur1;
    private String tokenUtilisateur2;
    private String tokenAgent1;
    private String tokenAgent2;
    private String tokenAdjoint;
    private String tokenAdmin;

    @BeforeEach
    void initialiser() throws Exception {
        reseau = categoryRepository.save(new Category("Réseau"));
        materiel = categoryRepository.save(new Category("Matériel"));
        compte = categoryRepository.save(new Category("Compte"));

        annee = anneeAcademiqueRepository.save(new AnneeAcademique(
                "2025-2026",
                LocalDate.of(2025, 9, 1),
                LocalDate.of(2026, 6, 30),
                true
        ));

        utilisateur1 = userRepository.save(new User(
                "Étudiant Un",
                "user1@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        utilisateur2 = userRepository.save(new User(
                "Étudiant Deux",
                "user2@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        agent1 = agentRepository.save(new Agent(
                "Agent Un",
                "agent1@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        agent2 = agentRepository.save(new Agent(
                "Agent Deux",
                "agent2@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        adjoint = userRepository.save(new Adjoint(
                "Adjoint Maintenance",
                "adjoint@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        admin = userRepository.save(new Admin(
                "Administrateur",
                "admin@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));

        tokenUtilisateur1 = obtenirToken("user1@test.ma");
        tokenUtilisateur2 = obtenirToken("user2@test.ma");
        tokenAgent1 = obtenirToken("agent1@test.ma");
        tokenAgent2 = obtenirToken("agent2@test.ma");
        tokenAdjoint = obtenirToken("adjoint@test.ma");
        tokenAdmin = obtenirToken("admin@test.ma");
    }

    @Test
    void creationGenereReferenceUniqueEtHistoriqueInitial() throws Exception {
        JsonNode premier = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus au bâtiment A.",
                "HAUTE",
                reseau.getId()
        );
        JsonNode second = creerTicket(
                tokenUtilisateur1,
                "Projecteur en panne",
                "Le projecteur de la salle 12 ne s'allume plus.",
                "MOYENNE",
                materiel.getId()
        );

        assertThat(premier.get("reference").asText()).isEqualTo("CF-2025-0001");
        assertThat(second.get("reference").asText()).isEqualTo("CF-2025-0002");
        assertThat(premier.get("statut").asText()).isEqualTo("NOUVELLE");
        assertThat(premier.get("createur").get("email").asText()).isEqualTo("user1@test.ma");
        assertThat(premier.get("anneeAcademique").get("libelle").asText()).isEqualTo("2025-2026");

        mockMvc.perform(get("/api/tickets/{id}", premier.get("id").asLong())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.historique.length()").value(1))
                .andExpect(jsonPath("$.historique[0].ancienStatut").doesNotExist())
                .andExpect(jsonPath("$.historique[0].nouveauStatut").value("NOUVELLE"))
                .andExpect(jsonPath("$.historique[0].auteur.email").value("user1@test.ma"))
                .andExpect(jsonPath("$.commentaires").isEmpty());
    }

    @Test
    void titreTropCourtApresNettoyageRetourne400() throws Exception {
        mockMvc.perform(post("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                " abcd ",
                                "Description valide pour le test.",
                                "BASSE",
                                reseau.getId()
                        )))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Paramètre invalide"))
                .andExpect(jsonPath("$.message")
                        .value("Le titre doit contenir au moins 5 caractères."));
    }

    @Test
    void utilisateurNeVoitQueSesPropresTickets() throws Exception {
        JsonNode ticket = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        );

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur2)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(0));

        mockMvc.perform(get("/api/tickets/{id}", ticket.get("id").asLong())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur2)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.erreur").value("Accès refusé"));
    }

    @Test
    void agentVoitSesTicketsAssignesEtSesCreations() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        assigner(id, agent1.getId(), tokenAdjoint);

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent2)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(0));

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        creerTicket(
                tokenAgent2,
                "Souris défectueuse",
                "La souris de mon poste ne fonctionne plus.",
                "BASSE",
                materiel.getId()
        );

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent2)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.contenu[0].createur.email").value("agent2@test.ma"));
    }

    @Test
    void assignationReserveeAuxAdjointsEtAdministrateurs() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        mockMvc.perform(patch("/api/tickets/{id}/assignation", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"agentId\":" + agent1.getId() + "}"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.erreur").value("Accès refusé"));

        mockMvc.perform(patch("/api/tickets/{id}/assignation", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"agentId\":" + agent1.getId() + "}"))
                .andExpect(status().isForbidden());

        assigner(id, agent1.getId(), tokenAdjoint);

        mockMvc.perform(patch("/api/tickets/{id}/assignation", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"agentId\":" + agent1.getId() + "}"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Le ticket est déjà assigné à cet agent."));
    }

    @Test
    void cycleDeVieEtHistoriqueDesStatuts() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        assigner(id, agent1.getId(), tokenAdjoint);

        changerStatut(id, "EN_COURS", tokenAgent1);
        changerStatut(id, "EN_ATTENTE", tokenAgent1);
        changerStatut(id, "CLOTUREE", tokenAgent1);

        mockMvc.perform(get("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ticket.statut").value("CLOTUREE"))
                .andExpect(jsonPath("$.historique.length()").value(4))
                .andExpect(jsonPath("$.historique[0].nouveauStatut").value("NOUVELLE"))
                .andExpect(jsonPath("$.historique[1].ancienStatut").value("NOUVELLE"))
                .andExpect(jsonPath("$.historique[1].nouveauStatut").value("EN_COURS"))
                .andExpect(jsonPath("$.historique[2].nouveauStatut").value("EN_ATTENTE"))
                .andExpect(jsonPath("$.historique[3].nouveauStatut").value("CLOTUREE"));

        mockMvc.perform(patch("/api/tickets/{id}/statut", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"EN_COURS\"}"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.erreur").value("Règle métier"));
    }

    @Test
    void transitionVersEnCoursExigeUnAgentAssigne() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        mockMvc.perform(patch("/api/tickets/{id}/statut", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"EN_COURS\"}"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message")
                        .value("Le ticket doit être assigné à un agent avant de passer au statut EN_COURS."));

        assigner(id, agent1.getId(), tokenAdjoint);
        changerStatut(id, "EN_COURS", tokenAgent1);
    }

    @Test
    void agentNonAssigneEtUtilisateurNePeuventPasChangerLeStatut() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        assigner(id, agent1.getId(), tokenAdjoint);

        mockMvc.perform(patch("/api/tickets/{id}/statut", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent2))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"EN_COURS\"}"))
                .andExpect(status().isForbidden());

        mockMvc.perform(patch("/api/tickets/{id}/statut", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"EN_COURS\"}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void commentaireAjouteEtVisibleDansLeDetail() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        mockMvc.perform(post("/api/tickets/{id}/commentaires", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"texte\":\"Le problème persiste ce matin.\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.texte").value("Le problème persiste ce matin."))
                .andExpect(jsonPath("$.auteur.email").value("user1@test.ma"))
                .andExpect(jsonPath("$.date").isNotEmpty());

        mockMvc.perform(get("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.commentaires.length()").value(1))
                .andExpect(jsonPath("$.commentaires[0].texte")
                        .value("Le problème persiste ce matin."));

        mockMvc.perform(post("/api/tickets/{id}/commentaires", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur2))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"texte\":\"Commentaire interdit.\"}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void ticketClotureEstLectureSeule() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        assigner(id, agent1.getId(), tokenAdjoint);
        changerStatut(id, "EN_COURS", tokenAgent1);
        changerStatut(id, "CLOTUREE", tokenAgent1);

        mockMvc.perform(put("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi toujours indisponible",
                                "Description mise à jour.",
                                "MOYENNE",
                                materiel.getId()
                        )))
                .andExpect(status().isConflict());

        mockMvc.perform(post("/api/tickets/{id}/commentaires", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"texte\":\"Toujours en panne.\"}"))
                .andExpect(status().isConflict());

        mockMvc.perform(patch("/api/tickets/{id}/assignation", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"agentId\":" + agent2.getId() + "}"))
                .andExpect(status().isConflict());

        mockMvc.perform(patch("/api/tickets/{id}/statut", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"EN_COURS\"}"))
                .andExpect(status().isConflict());
    }

    @Test
    void filtresRechercheEtPagination() throws Exception {
        creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        );
        creerTicket(
                tokenUtilisateur1,
                "Projecteur en panne",
                "Le projecteur ne s'allume plus.",
                "BASSE",
                materiel.getId()
        );
        creerTicket(
                tokenUtilisateur1,
                "Mot de passe oublié",
                "Je n'arrive plus à me connecter.",
                "MOYENNE",
                compte.getId()
        );

        mockMvc.perform(get("/api/tickets")
                        .param("priorite", "HAUTE")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        mockMvc.perform(get("/api/tickets")
                        .param("categorieId", materiel.getId().toString())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        mockMvc.perform(get("/api/tickets")
                        .param("recherche", "WIFI")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.contenu[0].titre").value("Wifi indisponible"));

        mockMvc.perform(get("/api/tickets")
                        .param("statut", "NOUVELLE")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(3));

        mockMvc.perform(get("/api/tickets")
                        .param("page", "0")
                        .param("taille", "2")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.contenu.length()").value(2))
                .andExpect(jsonPath("$.totalElements").value(3))
                .andExpect(jsonPath("$.totalPages").value(2))
                .andExpect(jsonPath("$.premiere").value(true))
                .andExpect(jsonPath("$.derniere").value(false));

        mockMvc.perform(get("/api/tickets")
                        .param("page", "1")
                        .param("taille", "2")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.contenu.length()").value(1))
                .andExpect(jsonPath("$.derniere").value(true));

        mockMvc.perform(get("/api/tickets")
                        .param("tri", "inconnu")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Paramètre invalide"));
    }

    @Test
    void suggestionRetourneCategorieEtPriorite() throws Exception {
        mockMvc.perform(post("/api/tickets/suggestion")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"description\":\"Le wifi ne fonctionne plus, c'est urgent.\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.categorieId").value(reseau.getId()))
                .andExpect(jsonPath("$.categorie").value("Réseau"))
                .andExpect(jsonPath("$.priorite").value("HAUTE"));

        mockMvc.perform(post("/api/tickets/suggestion")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"description\":\"Mot de passe oublié pour mon compte.\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.categorieId").value(compte.getId()))
                .andExpect(jsonPath("$.categorie").value("Compte"))
                .andExpect(jsonPath("$.priorite").value("MOYENNE"));
    }

    @Test
    void miseAJourAutoriseeSelonRoleEtStatut() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        mockMvc.perform(put("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi toujours indisponible",
                                "Description mise à jour.",
                                "MOYENNE",
                                materiel.getId()
                        )))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.titre").value("Wifi toujours indisponible"))
                .andExpect(jsonPath("$.priorite").value("MOYENNE"))
                .andExpect(jsonPath("$.categorie.id").value(materiel.getId()));

        mockMvc.perform(put("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur2))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Tentative externe",
                                "Cette modification doit être refusée.",
                                "BASSE",
                                compte.getId()
                        )))
                .andExpect(status().isForbidden());

        assigner(id, agent1.getId(), tokenAdjoint);
        changerStatut(id, "EN_COURS", tokenAgent1);

        mockMvc.perform(put("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Modification tardive",
                                "Le créateur ne peut plus modifier.",
                                "BASSE",
                                compte.getId()
                        )))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(
                        "Un ticket ne peut être modifié par son créateur que tant qu'il est au statut NOUVELLE."
                ));

        mockMvc.perform(put("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi en cours de traitement",
                                "Modification par l'administrateur.",
                                "HAUTE",
                                reseau.getId()
                        )))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.titre").value("Wifi en cours de traitement"));
    }

    @Test
    void suppressionAutoriseeAuCreateurNouveauOuALAdministrateur() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        mockMvc.perform(delete("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur2)))
                .andExpect(status().isForbidden());

        mockMvc.perform(delete("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isNotFound());
    }

    @Test
    void creationRefuseeSansAnneeActive() throws Exception {
        annee.setActive(false);
        anneeAcademiqueRepository.save(annee);

        mockMvc.perform(post("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi indisponible",
                                "Le wifi ne fonctionne plus.",
                                "HAUTE",
                                reseau.getId()
                        )))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.erreur").value("Règle métier"))
                .andExpect(jsonPath("$.message")
                        .value("Aucune année académique active. Contactez l'administrateur."));
    }

    @Test
    void ticketArchiveEstLectureSeuleEtFiltrable() throws Exception {
        long id = creerTicket(
                tokenUtilisateur1,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus.",
                "HAUTE",
                reseau.getId()
        ).get("id").asLong();

        assigner(id, agent1.getId(), tokenAdjoint);

        Ticket ticket = ticketRepository.findById(id).orElseThrow();
        ticket.setArchive(true);

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(0));

        mockMvc.perform(get("/api/tickets")
                        .param("archive", "true")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        mockMvc.perform(put("/api/tickets/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi indisponible",
                                "Le wifi ne fonctionne plus.",
                                "HAUTE",
                                reseau.getId()
                        )))
                .andExpect(status().isConflict());

        mockMvc.perform(post("/api/tickets/{id}/commentaires", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"texte\":\"Commentaire interdit sur un ticket archivé.\"}"))
                .andExpect(status().isConflict());

        mockMvc.perform(patch("/api/tickets/{id}/statut", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent1))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"EN_COURS\"}"))
                .andExpect(status().isConflict());
    }

    private JsonNode creerTicket(
            String token,
            String titre,
            String description,
            String priorite,
            Long categorieId
    ) throws Exception {
        String reponse = mockMvc.perform(post("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(titre, description, priorite, categorieId)))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        return objectMapper.readTree(reponse);
    }

    private void assigner(long ticketId, long agentId, String token) throws Exception {
        mockMvc.perform(patch("/api/tickets/{id}/assignation", ticketId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"agentId\":" + agentId + "}"))
                .andExpect(status().isOk());
    }

    private void changerStatut(long ticketId, String statut, String token) throws Exception {
        mockMvc.perform(patch("/api/tickets/{id}/statut", ticketId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"" + statut + "\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.statut").value(statut));
    }

    private String corpsTicket(
            String titre,
            String description,
            String priorite,
            Long categorieId
    ) throws Exception {
        return objectMapper.writeValueAsString(Map.of(
                "titre", titre,
                "description", description,
                "priorite", priorite,
                "categorieId", categorieId
        ));
    }

    private String obtenirToken(String email) throws Exception {
        String corps = objectMapper.writeValueAsString(Map.of(
                "email", email,
                "motDePasse", MOT_DE_PASSE
        ));

        String reponse = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corps))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        return objectMapper.readTree(reponse).get("token").asText();
    }

    private String bearer(String token) {
        return "Bearer " + token;
    }
}
