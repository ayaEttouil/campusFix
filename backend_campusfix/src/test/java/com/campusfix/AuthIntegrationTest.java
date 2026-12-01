package com.campusfix;

import com.campusfix.model.Admin;
import com.campusfix.model.User;
import com.campusfix.repository.UserRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(AuthIntegrationTest.EndpointsTestConfig.class)
class AuthIntegrationTest {

    private static final String EMAIL_USER = "user@test.ma";
    private static final String EMAIL_ADMIN = "admin@test.ma";
    private static final String EMAIL_INACTIF = "inactif@test.ma";
    private static final String MOT_DE_PASSE = "Secret123!";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @BeforeEach
    void initialiser() {
        userRepository.deleteAll();
        userRepository.save(new User(
                "Utilisateur Test",
                EMAIL_USER,
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        userRepository.save(new Admin(
                "Admin Test",
                EMAIL_ADMIN,
                passwordEncoder.encode(MOT_DE_PASSE),
                true
        ));
        userRepository.save(new User(
                "Utilisateur Inactif",
                EMAIL_INACTIF,
                passwordEncoder.encode(MOT_DE_PASSE),
                false
        ));
    }

    @Test
    void connexionReussieRetourneJetonEtProfil() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"user@test.ma","motDePasse":"Secret123!"}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.type").value("Bearer"))
                .andExpect(jsonPath("$.expiresIn").value(3600))
                .andExpect(jsonPath("$.role").value("USER"))
                .andExpect(jsonPath("$.utilisateur.email").value(EMAIL_USER))
                .andExpect(jsonPath("$.utilisateur.actif").value(true));
    }

    @Test
    void connexionAvecMauvaisMotDePasseRetourne401() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"user@test.ma","motDePasse":"MauvaisMotDePasse"}
                                """))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.status").value(401))
                .andExpect(jsonPath("$.erreur").value("Authentification"))
                .andExpect(jsonPath("$.message").value("Email ou mot de passe incorrect."));
    }

    @Test
    void connexionCompteDesactiveRetourne401() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"inactif@test.ma","motDePasse":"Secret123!"}
                                """))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message")
                        .value("Votre compte est désactivé. Contactez l'administrateur."));
    }

    @Test
    void connexionSansDonneesRetourne400() throws Exception {
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"","motDePasse":""}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.erreur").value("Validation"))
                .andExpect(jsonPath("$.details").isNotEmpty());
    }

    @Test
    void accesSansJetonRetourne401Json() throws Exception {
        mockMvc.perform(get("/api/test/protege"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.status").value(401))
                .andExpect(jsonPath("$.erreur").value("Non authentifié"));
    }

    @Test
    void jetonValideAutoriseLAcces() throws Exception {
        String token = obtenirToken(EMAIL_USER);

        mockMvc.perform(get("/api/test/protege")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("ok"));
    }

    @Test
    void roleInsuffisantRetourne403Json() throws Exception {
        String token = obtenirToken(EMAIL_USER);

        mockMvc.perform(get("/api/test/admin")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.status").value(403))
                .andExpect(jsonPath("$.erreur").value("Accès refusé"));
    }

    @Test
    void adminAutoriseSurEndpointAdmin() throws Exception {
        String token = obtenirToken(EMAIL_ADMIN);

        mockMvc.perform(get("/api/test/admin")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("admin"));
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
                .getContentAsString();

        return objectMapper.readTree(reponse).get("token").asText();
    }

    @TestConfiguration
    static class EndpointsTestConfig {

        @Bean
        EndpointsTest endpointsTest() {
            return new EndpointsTest();
        }
    }

    @RestController
    static class EndpointsTest {

        @GetMapping("/api/test/protege")
        public Map<String, String> protege() {
            return Map.of("message", "ok");
        }

        @GetMapping("/api/test/admin")
        @PreAuthorize("hasRole('ADMIN')")
        public Map<String, String> admin() {
            return Map.of("message", "admin");
        }
    }
}
