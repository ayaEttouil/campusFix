package com.campusfix;

import com.campusfix.model.User;
import com.campusfix.repository.UserRepository;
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
import java.util.Map;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class GestionErreursIntegrationTest {

    private static final String MOT_DE_PASSE = "Secret123!";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    private String tokenUtilisateur;

    @BeforeEach
    void initialiser() throws Exception {
        userRepository.save(new User(
                "Utilisateur Erreurs",
                "erreurs@test.ma",
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        tokenUtilisateur = obtenirToken("erreurs@test.ma");
    }

    @Test
    void requeteNonAuthentifieeRetourne401AuFormatUniforme() throws Exception {
        mockMvc.perform(get("/api/tickets"))
                .andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.timestamp").isNotEmpty())
                .andExpect(jsonPath("$.status").value(401))
                .andExpect(jsonPath("$.erreur").value("Non authentifié"))
                .andExpect(jsonPath("$.message").isNotEmpty())
                .andExpect(jsonPath("$.chemin").value("/api/tickets"))
                .andExpect(jsonPath("$.details").isArray());
    }

    @Test
    void accesRefuseRetourne403AuFormatUniforme() throws Exception {
        mockMvc.perform(get("/api/annees")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.timestamp").isNotEmpty())
                .andExpect(jsonPath("$.status").value(403))
                .andExpect(jsonPath("$.erreur").value("Accès refusé"))
                .andExpect(jsonPath("$.message").isNotEmpty())
                .andExpect(jsonPath("$.chemin").value("/api/annees"))
                .andExpect(jsonPath("$.details").isArray());
    }

    @Test
    void ressourceIntrouvableRetourne404AuFormatUniforme() throws Exception {
        mockMvc.perform(get("/api/categories/999999")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.timestamp").isNotEmpty())
                .andExpect(jsonPath("$.status").value(404))
                .andExpect(jsonPath("$.erreur").value("Ressource introuvable"))
                .andExpect(jsonPath("$.message", containsString("999999")))
                .andExpect(jsonPath("$.chemin").value("/api/categories/999999"))
                .andExpect(jsonPath("$.details").isArray());
    }

    @Test
    void routeInconnueRetourne404AuFormatUniforme() throws Exception {
        mockMvc.perform(get("/api/route-inexistante")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokenUtilisateur)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404))
                .andExpect(jsonPath("$.erreur").value("Ressource introuvable"))
                .andExpect(jsonPath("$.chemin").value("/api/route-inexistante"));
    }

    @Test
    void methodeNonSupporteeRetourne405AuFormatUniforme() throws Exception {
        mockMvc.perform(put("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isMethodNotAllowed())
                .andExpect(jsonPath("$.status").value(405))
                .andExpect(jsonPath("$.erreur").value("Méthode non autorisée"))
                .andExpect(jsonPath("$.chemin").value("/api/auth/login"));
    }

    @Test
    void typeContenuNonSupporteRetourne415AuFormatUniforme() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.TEXT_PLAIN)
                        .content("email=test@test.ma"))
                .andExpect(status().isUnsupportedMediaType())
                .andExpect(jsonPath("$.status").value(415))
                .andExpect(jsonPath("$.erreur").value("Type de contenu non supporté"))
                .andExpect(jsonPath("$.chemin").value("/api/auth/login"));
    }

    @Test
    void corpsMalFormeRetourne400AuFormatUniforme() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{ \"email\": "))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400))
                .andExpect(jsonPath("$.erreur").value("Requête invalide"))
                .andExpect(jsonPath("$.chemin").value("/api/auth/login"));
    }

    @Test
    void validationRetourne400AvecLeDetailDesChamps() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Validation"))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("email"))))
                .andExpect(jsonPath("$.details[*]", hasItem(containsString("motDePasse"))));
    }

    @Test
    void documentationOpenApiExposeLeSchemaJwt() throws Exception {
        mockMvc.perform(get("/v3/api-docs"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.info.title").value("CampusFix API"))
                .andExpect(jsonPath("$.info.version").value("1.0.0"))
                .andExpect(jsonPath("$.components.securitySchemes.bearerAuth.type").value("http"))
                .andExpect(jsonPath("$.components.securitySchemes.bearerAuth.scheme").value("bearer"))
                .andExpect(jsonPath("$.components.securitySchemes.bearerAuth.bearerFormat").value("JWT"))
                .andExpect(jsonPath("$.paths['/api/tickets']").exists())
                .andExpect(jsonPath("$.paths['/api/annees/archiver']").exists())
                .andExpect(jsonPath("$.paths['/api/auth/login'].post.security").isEmpty());
    }

    @Test
    void swaggerUiEstAccessible() throws Exception {
        mockMvc.perform(get("/swagger-ui.html"))
                .andExpect(status().is3xxRedirection());

        mockMvc.perform(get("/swagger-ui/index.html"))
                .andExpect(status().isOk());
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
