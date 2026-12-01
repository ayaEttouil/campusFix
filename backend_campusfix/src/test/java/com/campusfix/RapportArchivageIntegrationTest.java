package com.campusfix;

import com.campusfix.model.Adjoint;
import com.campusfix.model.Admin;
import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.StatutTicket;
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
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class RapportArchivageIntegrationTest {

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

    private AnneeAcademique annee;
    private Category reseau;

    private User admin;
    private User adjoint;
    private User adjoint2;
    private Agent agent;
    private User utilisateur;

    private String tokenAdmin;
    private String tokenAdjoint;
    private String tokenAdjoint2;
    private String tokenAgent;
    private String tokenUtilisateur;

    @BeforeEach
    void initialiser() throws Exception {
        annee = anneeAcademiqueRepository.save(new AnneeAcademique(
                "2026-2027",
                LocalDate.of(2026, 9, 1),
                LocalDate.of(2027, 6, 30),
                true
        ));

        reseau = categoryRepository.save(new Category("Réseau"));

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
        adjoint2 = userRepository.save(new Adjoint(
                "Adjoint Deux",
                "adjoint2@test.ma",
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
        tokenAdjoint2 = obtenirToken("adjoint2@test.ma");
        tokenAgent = obtenirToken("agent@test.ma");
        tokenUtilisateur = obtenirToken("user@test.ma");
    }

    @Test
    void adjointCreeEtListeSesRapports() throws Exception {
        long id = creerRapport(
                tokenAdjoint,
                "Bilan réseau",
                "2026-2027",
                "Contenu du bilan réseau."
        );

        mockMvc.perform(get("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].id").value(id))
                .andExpect(jsonPath("$[0].titre").value("Bilan réseau"))
                .andExpect(jsonPath("$[0].statut").value("BROUILLON"))
                .andExpect(jsonPath("$[0].auteur.email").value("adjoint@test.ma"))
                .andExpect(jsonPath("$[0].auteur.role").value("ADJOINT"));

        mockMvc.perform(get("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].auteur.email").value("adjoint@test.ma"));

        mockMvc.perform(get("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsRapport("Rapport admin", "2026-2027", "Contenu")))
                .andExpect(status().isForbidden());
    }

    @Test
    void cycleRapportBrouillonEnvoyeLu() throws Exception {
        long id = creerRapport(
                tokenAdjoint,
                "Bilan annuel",
                "2026-2027",
                "Contenu du bilan annuel."
        );

        mockMvc.perform(patch("/api/rapports/{id}/envoyer", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.statut").value("ENVOYE"));

        mockMvc.perform(patch("/api/rapports/{id}/lu", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isForbidden());

        mockMvc.perform(patch("/api/rapports/{id}/lu", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.statut").value("LU"));

        mockMvc.perform(patch("/api/rapports/{id}/envoyer", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isConflict());

        mockMvc.perform(put("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsRapport("Bilan modifié", "2026-2027", "Contenu modifié")))
                .andExpect(status().isConflict());

        mockMvc.perform(delete("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isConflict());

        mockMvc.perform(patch("/api/rapports/{id}/lu", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isConflict());
    }

    @Test
    void unSeulRapportEnvoyeParPeriode() throws Exception {
        long premier = creerRapport(
                tokenAdjoint,
                "Premier bilan",
                "2026-2027",
                "Premier contenu."
        );
        envoyerRapport(premier, tokenAdjoint);

        long doublon = creerRapport(
                tokenAdjoint,
                "Deuxième bilan",
                " 2026-2027 ",
                "Deuxième contenu."
        );

        mockMvc.perform(patch("/api/rapports/{id}/envoyer", doublon)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message", containsString("déjà été envoyé")));

        long autrePeriode = creerRapport(
                tokenAdjoint,
                "Bilan suivant",
                "2027-2028",
                "Contenu suivant."
        );
        envoyerRapport(autrePeriode, tokenAdjoint);

        marquerRapportLu(premier, tokenAdmin);

        long apresLecture = creerRapport(
                tokenAdjoint,
                "Troisième bilan",
                "2026-2027",
                "Troisième contenu."
        );

        mockMvc.perform(patch("/api/rapports/{id}/envoyer", apresLecture)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isConflict());
    }

    @Test
    void rapportBrouillonModifiableEtSupprimable() throws Exception {
        long id = creerRapport(
                tokenAdjoint,
                "Brouillon initial",
                "2026-2027",
                "Contenu initial."
        );

        mockMvc.perform(put("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsRapport(
                                "Brouillon modifié",
                                "2026-2027",
                                "Contenu modifié."
                        )))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.titre").value("Brouillon modifié"))
                .andExpect(jsonPath("$.statut").value("BROUILLON"));

        mockMvc.perform(delete("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isNotFound());
    }

    @Test
    void rapportVisibleUniquementParSonAuteur() throws Exception {
        long id = creerRapport(
                tokenAdjoint,
                "Rapport privé",
                "2026-2027",
                "Contenu privé."
        );

        mockMvc.perform(get("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint2)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));

        mockMvc.perform(get("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint2)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.titre").value("Rapport privé"));

        mockMvc.perform(get("/api/rapports/{id}", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.titre").value("Rapport privé"));
    }

    @Test
    void validationRapport() throws Exception {
        mockMvc.perform(post("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "titre": "",
                                  "periode": " ",
                                  "contenu": ""
                                }
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Validation"))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("titre"))))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("periode"))))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("contenu"))));
    }

    @Test
    void anneesEtPrevisualisationReserveesAdmin() throws Exception {
        mockMvc.perform(get("/api/annees")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/annees")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].libelle").value("2026-2027"))
                .andExpect(jsonPath("$[0].active").value(true))
                .andExpect(jsonPath("$[0].archivee").value(false));

        mockMvc.perform(get("/api/annees/archivage/previsualisation")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.annee.libelle").value("2026-2027"))
                .andExpect(jsonPath("$.totalTickets").value(0))
                .andExpect(jsonPath("$.ticketsClotures").value(0))
                .andExpect(jsonPath("$.ticketsNonClotures").value(0))
                .andExpect(jsonPath("$.nouvelleAnneeLibelle").value("2027-2028"))
                .andExpect(jsonPath("$.nouvelleDateDebut").value("2027-09-01"))
                .andExpect(jsonPath("$.nouvelleDateFin").value("2028-06-30"));

        mockMvc.perform(get("/api/annees/archivage/previsualisation")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isForbidden());
    }

    @Test
    void archivageExigeConfirmationEtChoix() throws Exception {
        mockMvc.perform(post("/api/annees/archiver")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString("confirmation")));

        mockMvc.perform(post("/api/annees/archiver")
                        .param("confirmation", "true")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString("choix")));

        mockMvc.perform(post("/api/annees/archiver")
                        .param("confirmation", "false")
                        .param("choix", "CLOTURER")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isBadRequest());
    }

    @Test
    void archivageClotureTicketsEtCreeNouvelleAnnee() throws Exception {
        long ancienFerme = creerTicket(
                tokenUtilisateur,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus."
        );
        changerStatut(ancienFerme, "CLOTUREE", tokenAdmin);

        long ancienOuvert = creerTicket(
                tokenUtilisateur,
                "Projecteur cassé",
                "Le projecteur ne s'allume plus."
        );

        mockMvc.perform(get("/api/tickets/{id}", ancienFerme)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ticket.reference").value("CF-2026-0001"));

        mockMvc.perform(get("/api/annees/{id}/export", annee.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(header().string(
                        HttpHeaders.CONTENT_DISPOSITION,
                        containsString("campusfix-2026-2027.csv")
                ))
                .andExpect(content().contentTypeCompatibleWith(
                        MediaType.parseMediaType("text/csv")
                ))
                .andExpect(content().string(containsString("CF-2026-0001")));

        mockMvc.perform(post("/api/annees/archiver")
                        .param("confirmation", "true")
                        .param("choix", "CLOTURER")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.anneeArchivee.libelle").value("2026-2027"))
                .andExpect(jsonPath("$.anneeArchivee.active").value(false))
                .andExpect(jsonPath("$.anneeArchivee.archivee").value(true))
                .andExpect(jsonPath("$.nouvelleAnnee.libelle").value("2027-2028"))
                .andExpect(jsonPath("$.nouvelleAnnee.active").value(true))
                .andExpect(jsonPath("$.nouvelleAnnee.archivee").value(false))
                .andExpect(jsonPath("$.nouvelleAnnee.compteurReference").value(0))
                .andExpect(jsonPath("$.ticketsArchives").value(2))
                .andExpect(jsonPath("$.ticketsCloturesAutomatiquement").value(1))
                .andExpect(jsonPath("$.ticketsReportes").value(0));

        Ticket ferme = ticketRepository.findById(ancienFerme).orElseThrow();
        assertThat(ferme.isArchive()).isTrue();
        assertThat(ferme.getStatut()).isEqualTo(StatutTicket.CLOTUREE);

        Ticket ouvert = ticketRepository.findById(ancienOuvert).orElseThrow();
        assertThat(ouvert.isArchive()).isTrue();
        assertThat(ouvert.getStatut()).isEqualTo(StatutTicket.CLOTUREE);

        mockMvc.perform(get("/api/tickets/{id}", ancienOuvert)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath(
                        "$.historique[?(@.nouveauStatut == 'CLOTUREE')]"
                ).isNotEmpty())
                .andExpect(jsonPath(
                        "$.historique[?(@.auteur.email == 'admin@test.ma')]"
                ).isNotEmpty());

        mockMvc.perform(put("/api/tickets/{id}", ancienFerme)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi indisponible",
                                "Le wifi ne fonctionne plus.",
                                reseau.getId()
                        )))
                .andExpect(status().isConflict());

        long nouveau = creerTicket(
                tokenUtilisateur,
                "Nouveau problème",
                "Un nouveau problème est signalé."
        );

        mockMvc.perform(get("/api/tickets/{id}", nouveau)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ticket.reference").value("CF-2027-0001"))
                .andExpect(jsonPath("$.ticket.anneeAcademique.libelle").value("2027-2028"));

        mockMvc.perform(get("/api/tickets")
                        .param("archive", "true")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(2));

        Long ancienneId = anneeAcademiqueRepository.findByLibelle("2026-2027")
                .orElseThrow()
                .getId();

        mockMvc.perform(get("/api/annees/{id}/tickets", ancienneId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[?(@.archive == true)]", hasSize(2)));

        mockMvc.perform(get("/api/annees/{id}/export", ancienneId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("CF-2026-0001")))
                .andExpect(content().string(containsString("CF-2026-0002")));

        mockMvc.perform(get("/api/annees")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].libelle").value("2027-2028"))
                .andExpect(jsonPath("$[1].libelle").value("2026-2027"));
    }

    @Test
    void archivageReporteTicketsNonClotures() throws Exception {
        long ouvert = creerTicket(
                tokenUtilisateur,
                "Wifi indisponible",
                "Le wifi ne fonctionne plus."
        );
        long ferme = creerTicket(
                tokenUtilisateur,
                "Projecteur cassé",
                "Le projecteur ne s'allume plus."
        );
        changerStatut(ferme, "CLOTUREE", tokenAdmin);

        mockMvc.perform(post("/api/annees/archiver")
                        .param("confirmation", "true")
                        .param("choix", "REPORTER")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ticketsArchives").value(1))
                .andExpect(jsonPath("$.ticketsCloturesAutomatiquement").value(0))
                .andExpect(jsonPath("$.ticketsReportes").value(1))
                .andExpect(jsonPath("$.nouvelleAnnee.compteurReference").value(1));

        Ticket reporte = ticketRepository.findById(ouvert).orElseThrow();
        assertThat(reporte.isArchive()).isFalse();
        assertThat(reporte.getAnneeAcademique().getLibelle()).isEqualTo("2027-2028");
        assertThat(reporte.getReference()).isEqualTo("CF-2027-0001");

        Ticket archive = ticketRepository.findById(ferme).orElseThrow();
        assertThat(archive.isArchive()).isTrue();
        assertThat(archive.getAnneeAcademique().getLibelle()).isEqualTo("2026-2027");

        long nouveau = creerTicket(
                tokenUtilisateur,
                "Nouveau problème",
                "Un nouveau problème est signalé."
        );

        mockMvc.perform(get("/api/tickets/{id}", nouveau)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ticket.reference").value("CF-2027-0002"));

        mockMvc.perform(put("/api/tickets/{id}", ouvert)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(
                                "Wifi toujours indisponible",
                                "Le wifi est toujours indisponible.",
                                reseau.getId()
                        )))
                .andExpect(status().isOk());

        Long ancienneId = anneeAcademiqueRepository.findByLibelle("2026-2027")
                .orElseThrow()
                .getId();
        Long nouvelleId = anneeAcademiqueRepository.findByLibelle("2027-2028")
                .orElseThrow()
                .getId();

        mockMvc.perform(get("/api/annees/{id}/tickets", ancienneId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].reference").value("CF-2026-0002"));

        mockMvc.perform(get("/api/annees/{id}/tickets", nouvelleId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdmin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
    }

    @Test
    void archivageReserveAdmin() throws Exception {
        mockMvc.perform(post("/api/annees/archiver")
                        .param("confirmation", "true")
                        .param("choix", "CLOTURER")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/annees/archiver")
                        .param("confirmation", "true")
                        .param("choix", "CLOTURER")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/annees/{id}/tickets", annee.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAdjoint)))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/annees/{id}/export", annee.getId())
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenAgent)))
                .andExpect(status().isForbidden());
    }

    private long creerRapport(
            String token,
            String titre,
            String periode,
            String contenu
    ) throws Exception {
        String reponse = mockMvc.perform(post("/api/rapports")
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsRapport(titre, periode, contenu)))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        JsonNode rapport = objectMapper.readTree(reponse);
        return rapport.get("id").asLong();
    }

    private long creerTicket(
            String token,
            String titre,
            String description
    ) throws Exception {
        String reponse = mockMvc.perform(post("/api/tickets")
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(corpsTicket(titre, description, reseau.getId())))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        return objectMapper.readTree(reponse).get("id").asLong();
    }

    private void envoyerRapport(long id, String token) throws Exception {
        mockMvc.perform(patch("/api/rapports/{id}/envoyer", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.statut").value("ENVOYE"));
    }

    private void marquerRapportLu(long id, String token) throws Exception {
        mockMvc.perform(patch("/api/rapports/{id}/lu", id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.statut").value("LU"));
    }

    private void changerStatut(long ticketId, String statut, String token) throws Exception {
        mockMvc.perform(patch("/api/tickets/{id}/statut", ticketId)
                        .header(HttpHeaders.AUTHORIZATION, bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"statut\":\"" + statut + "\"}"))
                .andExpect(status().isOk());
    }

    private String corpsRapport(String titre, String periode, String contenu) throws Exception {
        return objectMapper.writeValueAsString(Map.of(
                "titre", titre,
                "periode", periode,
                "contenu", contenu
        ));
    }

    private String corpsTicket(String titre, String description, Long categorieId) throws Exception {
        return objectMapper.writeValueAsString(Map.of(
                "titre", titre,
                "description", description,
                "priorite", "HAUTE",
                "categorieId", categorieId
        ));
    }

    private String obtenirToken(String email) throws Exception {
        String reponse = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", email,
                                "motDePasse", MOT_DE_PASSE
                        ))))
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
