package com.campusfix;

import com.campusfix.config.InitialDataInitializer;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Role;
import com.campusfix.model.User;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Vérifie le jeu de données de démonstration sur une base H2 isolée.
 * Le contexte active explicitement app.initial-data.enabled=true.
 */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:campusfix_initialisation;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "app.initial-data.enabled=true",
        "app.initial-data.mot-de-passe-demo=Initialisation123!"
})
@ActiveProfiles("test")
class InitialisationDonneesIntegrationTest {

    private static final String MOT_DE_PASSE_DEMO = "Initialisation123!";

    @Autowired
    private InitialDataInitializer initialDataInitializer;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private AnneeAcademiqueRepository anneeAcademiqueRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Test
    void donneesInitialesCreeesEtInitialisationIdempotente() {
        assertThat(userRepository.count()).isEqualTo(4);

        User admin = userRepository.findByEmailIgnoreCase("admin@campusfix.ma").orElseThrow();
        User adjoint = userRepository.findByEmailIgnoreCase("adjoint@campusfix.ma").orElseThrow();
        User agent = userRepository.findByEmailIgnoreCase("agent@campusfix.ma").orElseThrow();
        User utilisateur = userRepository.findByEmailIgnoreCase("user@campusfix.ma").orElseThrow();

        assertThat(admin.getRole()).isEqualTo(Role.ADMIN);
        assertThat(adjoint.getRole()).isEqualTo(Role.ADJOINT);
        assertThat(agent.getRole()).isEqualTo(Role.AGENT);
        assertThat(utilisateur.getRole()).isEqualTo(Role.USER);

        assertThat(admin.isActif()).isTrue();
        assertThat(passwordEncoder.matches(MOT_DE_PASSE_DEMO, admin.getMotDePasse())).isTrue();
        assertThat(passwordEncoder.matches(MOT_DE_PASSE_DEMO, adjoint.getMotDePasse())).isTrue();
        assertThat(passwordEncoder.matches(MOT_DE_PASSE_DEMO, agent.getMotDePasse())).isTrue();
        assertThat(passwordEncoder.matches(MOT_DE_PASSE_DEMO, utilisateur.getMotDePasse())).isTrue();

        assertThat(categoryRepository.findAll())
                .extracting(category -> category.getNom())
                .containsExactlyInAnyOrder(
                        "Réseau",
                        "Matériel",
                        "Compte",
                        "Salle",
                        "Autre"
                );

        AnneeAcademique annee = anneeAcademiqueRepository.findByLibelle("2026-2027")
                .orElseThrow();
        assertThat(annee.isActive()).isTrue();
        assertThat(annee.isArchivee()).isFalse();

        AnneeAcademique anneeActive = anneeAcademiqueRepository.findByActiveTrue().orElseThrow();
        assertThat(anneeActive.getLibelle()).isEqualTo("2026-2027");

        long nombreUtilisateurs = userRepository.count();
        long nombreCategories = categoryRepository.count();
        long nombreAnnees = anneeAcademiqueRepository.count();

        initialDataInitializer.run(new DefaultApplicationArguments(new String[0]));

        assertThat(userRepository.count()).isEqualTo(nombreUtilisateurs);
        assertThat(categoryRepository.count()).isEqualTo(nombreCategories);
        assertThat(anneeAcademiqueRepository.count()).isEqualTo(nombreAnnees);

        List<AnneeAcademique> anneesActives = anneeAcademiqueRepository.findAll().stream()
                .filter(AnneeAcademique::isActive)
                .toList();
        assertThat(anneesActives).hasSize(1);
    }
}
