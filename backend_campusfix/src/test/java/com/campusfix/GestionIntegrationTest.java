package com.campusfix;

import com.campusfix.model.Adjoint;
import com.campusfix.model.Admin;
import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.User;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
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
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class GestionIntegrationTest {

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
    private PasswordEncoder passwordEncoder;

    private Category reseau;
    private Category materiel;
    private Category inutilisee;

    private User admin;
    private User adjoint;
    private Agent agent;
    private User utilisateur;

    private String tokenAdmin;
    private String tokenAdjoint;
    private String tokenAgent;
    private String tokenUtilisateur;

    @BeforeEach
    void initialiser() throws Exception {
        reseau = categoryRepository.save(new Category("Réseau"));
        materiel = categoryRepository.save(new Category("Matériel"));
        inutilisee = categoryRepository.save(new Category("Inutilisée"));

        anneeAcademiqueRepository.save(new AnneeAcademique(
                "2025-2026",
                LocalDate.of(2025, 9, 1),
                LocalDate.of(2026, 6, 30),
                true
        ));

        admin = userRepository.save(new Admin(
                "Admin Test",
                "admin@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        adjoint = userRepository.save(new Adjoint(
                "Adjoint Test",
                "adjoint@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        agent = agentRepository.save(new Agent(
                "Agent Test",
                "agent@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        utilisateur = userRepository.save(new User(
                "Étudiant Test",
                "user@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));

        tokenAdmin = obtenirToken("admin@test.ma");
        tokenAdjoint = obtenirToken("adjoint@test.ma");
        tokenAgent = obtenirToken("agent@test.ma");
        tokenUtilisateur = obtenirToken("user@test.ma");
    }

    @Test
    void categoriesLisiblesParTousEtEcritureReserveeAdministrateur() throws Exception {
        mockMvc.perform(get("/api/categories")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].nom", hasItem("Réseau")))
                .andExpect(jsonPath("$[*].nom", hasItem("Matériel")));

        mockMvc.perform(get("/api/categories/{id}", reseau.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nom").value("Réseau"));

        mockMvc.perform(post("/api/categories")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nom\":\"Nouvelle catégorie\"}"))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/categories")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nom\":\"Nouvelle catégorie\"}"))
                .andExpect(status().isCreated())
                .andExpect(header().string("Location", containsString("/api/categories/")))
                .andExpect(jsonPath("$.nom").value("Nouvelle catégorie"));
    }

    @Test
    void categorieDoublonEtSuppressionProtegee() throws Exception {
        mockMvc.perform(post("/api/categories")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nom\":\"RÉSEAU\"}"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.erreur").value("Règle métier"));

        creerTicket(tokenUtilisateur, reseau.getId());

        mockMvc.perform(delete("/api/categories/{id}", reseau.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(
                        "Impossible de supprimer la catégorie 'Réseau' car des tickets y sont rattachés."
                ));

        mockMvc.perform(delete("/api/categories/{id}", inutilisee.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/categories/{id}", inutilisee.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isNotFound());
    }

    @Test
    void categorieModificationEtValidation() throws Exception {
        mockMvc.perform(put("/api/categories/{id}", materiel.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nom\":\"Matériel informatique\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nom").value("Matériel informatique"));

        mockMvc.perform(put("/api/categories/{id}", materiel.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"nom\":\"   \"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Validation"));

        mockMvc.perform(get("/api/categories/{id}", 999999)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isNotFound());
    }

    @Test
    void listeUtilisateursReserveeAdministrateur() throws Exception {
        mockMvc.perform(get("/api/utilisateurs")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/utilisateurs")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(4))
                .andExpect(jsonPath("$.contenu[*].role", hasItem("ADMIN")))
                .andExpect(jsonPath("$.contenu[*].role", hasItem("AGENT")));

        mockMvc.perform(get("/api/utilisateurs/{id}", agent.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value("agent@test.ma"))
                .andExpect(jsonPath("$.role").value("AGENT"));
    }

    @Test
    void creationUtilisateurAvecRoleEtConnexion() throws Exception {
        mockMvc.perform(post("/api/utilisateurs")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "nom", "Nouvel Agent",
                                "email", "Nouvel.Agent@Test.MA",
                                "motDePasse", MOT_DE_PASSE,
                                "role", "AGENT",
                                "actif", true
                        ))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.email").value("nouvel.agent@test.ma"))
                .andExpect(jsonPath("$.role").value("AGENT"))
                .andExpect(jsonPath("$.actif").value(true))
                .andExpect(jsonPath("$.motDePasse").doesNotExist());

        assertThat(obtenirToken("nouvel.agent@test.ma")).isNotBlank();

        mockMvc.perform(post("/api/utilisateurs")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "nom", "Doublon",
                                "email", "NOUVEL.AGENT@test.ma",
                                "motDePasse", MOT_DE_PASSE,
                                "role", "USER"
                        ))))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.erreur").value("Règle métier"));
    }

    @Test
    void creationUtilisateurInvalideRetourne400() throws Exception {
        mockMvc.perform(post("/api/utilisateurs")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "nom": "",
                                  "email": "pas-un-email",
                                  "motDePasse": "court",
                                  "role": "AGENT"
                                }
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Validation"))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("email"))))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("motDePasse"))));
    }

    @Test
    void modificationUtilisateurEtReinitialisationMotDePasse() throws Exception {
        mockMvc.perform(put("/api/utilisateurs/{id}", utilisateur.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "nom": "Étudiant Modifié",
                                  "email": "etudiant.modifie@test.ma"
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nom").value("Étudiant Modifié"))
                .andExpect(jsonPath("$.email").value("etudiant.modifie@test.ma"));

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody("user@test.ma", MOT_DE_PASSE)))
                .andExpect(status().isUnauthorized());

        assertThat(obtenirToken("etudiant.modifie@test.ma")).isNotBlank();

        mockMvc.perform(patch("/api/utilisateurs/{id}/mot-de-passe", utilisateur.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"motDePasse\":\"Nouveau123!\"}"))
                .andExpect(status().isNoContent());

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody("etudiant.modifie@test.ma", MOT_DE_PASSE)))
                .andExpect(status().isUnauthorized());

        assertThat(obtenirToken("etudiant.modifie@test.ma", "Nouveau123!")).isNotBlank();
    }

    @Test
    void desactivationUtilisateurEtInterdictionAutoDesactivation() throws Exception {
        mockMvc.perform(patch("/api/utilisateurs/{id}/statut", utilisateur.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"actif\":false}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.actif").value(false));

        mockMvc.perform(get("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody("user@test.ma", MOT_DE_PASSE)))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(patch("/api/utilisateurs/{id}/statut", utilisateur.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"actif\":true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.actif").value(true));

        assertThat(obtenirToken("user@test.ma")).isNotBlank();

        mockMvc.perform(patch("/api/utilisateurs/{id}/statut", admin.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"actif\":false}"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message")
                        .value("Vous ne pouvez pas désactiver votre propre compte."));
    }

    @Test
    void agentsActifsPourAssignation() throws Exception {
        mockMvc.perform(get("/api/agents")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].email", hasItem("agent@test.ma")))
                .andExpect(jsonPath("$[*].role", hasItem("AGENT")));

        mockMvc.perform(get("/api/agents")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isForbidden());

        mockMvc.perform(patch("/api/utilisateurs/{id}/statut", agent.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"actif\":false}"))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/agents")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isEmpty());
    }

    @Test
    void filtresEtPaginationUtilisateurs() throws Exception {
        mockMvc.perform(get("/api/utilisateurs")
                        .param("role", "AGENT")
                        .param("actif", "true")
                        .param("recherche", "agent")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.contenu[0].email").value("agent@test.ma"));

        mockMvc.perform(get("/api/utilisateurs")
                        .param("role", "USER")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.contenu[0].email").value("user@test.ma"));

        mockMvc.perform(get("/api/utilisateurs")
                        .param("page", "0")
                        .param("taille", "2")
                        .param("tri", "email")
                        .param("direction", "asc")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.taille").value(2))
                .andExpect(jsonPath("$.contenu.length()").value(2))
                .andExpect(jsonPath("$.contenu[0].email").value("adjoint@test.ma"))
                .andExpect(jsonPath("$.contenu[1].email").value("admin@test.ma"));

        mockMvc.perform(get("/api/utilisateurs")
                        .param("tri", "role")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Paramètre invalide"));

        mockMvc.perform(get("/api/utilisateurs")
                        .param("role", "INCONNU")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isBadRequest());
    }

    @Test
    void statistiquesGlobalesAgregees() throws Exception {
        long premier = creerTicket(tokenUtilisateur, reseau.getId());
        creerTicket(tokenUtilisateur, reseau.getId());

        assigner(premier, agent.getId(), tokenAdjoint);
        changerStatut(premier, "EN_COURS", tokenAgent);
        changerStatut(premier, "CLOTUREE", tokenAgent);

        mockMvc.perform(get("/api/statistiques/globales")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalTickets").value(2))
                .andExpect(jsonPath("$.ticketsClotures").value(1))
                .andExpect(jsonPath("$.ticketsNonClotures").value(1))
                .andExpect(jsonPath("$.ticketsArchives").value(0))
                .andExpect(jsonPath("$.parStatut[?(@.statut == 'CLOTUREE')].nombre", hasItem(1)))
                .andExpect(jsonPath("$.parStatut[?(@.statut == 'NOUVELLE')].nombre", hasItem(1)))
                .andExpect(jsonPath("$.parPriorite[?(@.priorite == 'HAUTE')].nombre", hasItem(2)))
                .andExpect(jsonPath("$.parCategorie[?(@.categorieNom == 'Réseau')].nombre", hasItem(2)))
                .andExpect(jsonPath("$.evolutionMensuelle").isNotEmpty())
                .andExpect(jsonPath("$.delaiMoyenResolutionHeures").isNumber());

        mockMvc.perform(get("/api/statistiques")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalTickets").value(2));
    }

    @Test
    void statistiquesGlobalesSansDonnees() throws Exception {
        mockMvc.perform(get("/api/statistiques/globales")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalTickets").value(0))
                .andExpect(jsonPath("$.ticketsClotures").value(0))
                .andExpect(jsonPath("$.ticketsNonClotures").value(0))
                .andExpect(jsonPath("$.ticketsArchives").value(0))
                .andExpect(jsonPath("$.delaiMoyenResolutionHeures").value(0.0))
                .andExpect(jsonPath("$.parStatut.length()").value(4))
                .andExpect(jsonPath("$.parPriorite.length()").value(3))
                .andExpect(jsonPath("$.parCategorie.length()").value(3))
                .andExpect(jsonPath("$.evolutionMensuelle").isEmpty());
    }

    @Test
    void statistiquesAgents() throws Exception {
        long ticket = creerTicket(tokenUtilisateur, materiel.getId());
        assigner(ticket, agent.getId(), tokenAdjoint);
        changerStatut(ticket, "EN_COURS", tokenAgent);
        changerStatut(ticket, "CLOTUREE", tokenAgent);

        mockMvc.perform(get("/api/statistiques/agents")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.agentNom == 'Agent Test')].totalTickets", hasItem(1)))
                .andExpect(jsonPath("$[?(@.agentNom == 'Agent Test')].ticketsClotures", hasItem(1)))
                .andExpect(jsonPath("$[?(@.agentNom == 'Agent Test')].ticketsActifs", hasItem(0)));
    }

    @Test
    void statistiquesReserveesAuxGestionnaires() throws Exception {
        mockMvc.perform(get("/api/statistiques/globales")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/statistiques/agents")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isForbidden());
    }

    private long creerTicket(String token, Long categorieId) throws Exception {
        String reponse = mockMvc.perform(post("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "titre", "Problème de test",
                                "description", "Description suffisamment longue pour le test.",
                                "priorite", "HAUTE",
                                "categorieId", categorieId
                        ))))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        JsonNode ticket = objectMapper.readTree(reponse);
        return ticket.get("id").asLong();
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
                .andExpect(status().isOk());
    }

    private String obtenirToken(String email) throws Exception {
        return obtenirToken(email, MOT_DE_PASSE);
    }

    private String obtenirToken(String email, String motDePasse) throws Exception {
        String reponse = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginBody(email, motDePasse)))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        return objectMapper.readTree(reponse).get("token").asText();
    }

    private String loginBody(String email, String motDePasse) throws Exception {
        return objectMapper.writeValueAsString(Map.of(
                "email", email,
                "motDePasse", motDePasse
        ));
    }

    private String bearer(String token) {
        return "Bearer " + token;
    }
}
