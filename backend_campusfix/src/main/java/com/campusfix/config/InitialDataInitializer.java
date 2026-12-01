package com.campusfix.config;

import com.campusfix.model.Adjoint;
import com.campusfix.model.Admin;
import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Role;
import com.campusfix.model.User;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.Set;

/**
 * Crée un jeu de données de démonstration au démarrage, uniquement lorsque
 * app.initial-data.enabled=true. L'opération est idempotente : les données
 * déjà présentes ne sont jamais dupliquées ni écrasées.
 */
@Component
@Order(1)
@ConditionalOnProperty(
        prefix = "app.initial-data",
        name = "enabled",
        havingValue = "true"
)
public class InitialDataInitializer implements ApplicationRunner {

    private static final Logger LOGGER = LoggerFactory.getLogger(InitialDataInitializer.class);

    private final InitialDataProperties properties;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final AnneeAcademiqueRepository anneeAcademiqueRepository;
    private final PasswordEncoder passwordEncoder;

    public InitialDataInitializer(
            InitialDataProperties properties,
            UserRepository userRepository,
            CategoryRepository categoryRepository,
            AnneeAcademiqueRepository anneeAcademiqueRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.properties = properties;
        this.userRepository = userRepository;
        this.categoryRepository = categoryRepository;
        this.anneeAcademiqueRepository = anneeAcademiqueRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        verifierConfiguration();
        LOGGER.warn("Jeu de données de démonstration activé. Ne pas utiliser en production.");

        creerUtilisateurs();
        creerCategories();
        creerAnneeAcademique();

        LOGGER.info(
                "Données initiales CampusFix prêtes : {} utilisateur(s), {} catégorie(s), {} année(s).",
                userRepository.count(),
                categoryRepository.count(),
                anneeAcademiqueRepository.count()
        );
    }

    private void creerUtilisateurs() {
        List<UtilisateurInitial> utilisateurs = List.of(
                new UtilisateurInitial(properties.getAdminNom(), properties.getAdminEmail(), Role.ADMIN),
                new UtilisateurInitial(properties.getAdjointNom(), properties.getAdjointEmail(), Role.ADJOINT),
                new UtilisateurInitial(properties.getAgentNom(), properties.getAgentEmail(), Role.AGENT),
                new UtilisateurInitial(properties.getUserNom(), properties.getUserEmail(), Role.USER)
        );

        boolean manquant = utilisateurs.stream()
                .map(utilisateur -> normaliserEmail(utilisateur.email()))
                .anyMatch(email -> !userRepository.existsByEmailIgnoreCase(email));

        if (!manquant) {
            return;
        }

        String motDePasse = passwordEncoder.encode(properties.getMotDePasseDemo());

        for (UtilisateurInitial utilisateur : utilisateurs) {
            creerUtilisateurSiAbsent(utilisateur, motDePasse);
        }
    }

    private void creerUtilisateurSiAbsent(UtilisateurInitial definition, String motDePasse) {
        String email = normaliserEmail(definition.email());
        Optional<User> existant = userRepository.findByEmailIgnoreCase(email);

        if (existant.isPresent()) {
            if (existant.get().getRole() != definition.role()) {
                LOGGER.warn(
                        "L'utilisateur initial {} existe déjà avec le rôle {} au lieu de {}.",
                        email,
                        existant.get().getRole(),
                        definition.role()
                );
            }
            return;
        }

        User utilisateur = switch (definition.role()) {
            case USER -> new User(definition.nom().trim(), email, motDePasse, true);
            case AGENT -> new Agent(definition.nom().trim(), email, motDePasse, true);
            case ADJOINT -> new Adjoint(definition.nom().trim(), email, motDePasse, true);
            case ADMIN -> new Admin(definition.nom().trim(), email, motDePasse, true);
        };

        userRepository.save(utilisateur);
        LOGGER.info("Utilisateur initial créé : {} ({})", email, definition.role());
    }

    private void creerCategories() {
        Set<String> nomsVus = new HashSet<>();

        for (String categorie : properties.getCategories()) {
            String nom = categorie == null ? "" : categorie.trim();
            if (nom.isEmpty()) {
                continue;
            }

            String cle = nom.toLowerCase(Locale.ROOT);
            if (!nomsVus.add(cle)) {
                continue;
            }

            if (!categoryRepository.existsByNomIgnoreCase(nom)) {
                categoryRepository.save(new Category(nom));
                LOGGER.info("Catégorie initiale créée : {}", nom);
            }
        }
    }

    private void creerAnneeAcademique() {
        String libelle = properties.getAnneeLibelle().trim();
        Optional<AnneeAcademique> existante = anneeAcademiqueRepository.findByLibelle(libelle);

        if (existante.isPresent()) {
            if (anneeAcademiqueRepository.findByActiveTrue().isEmpty()
                    && !existante.get().isArchivee()) {
                existante.get().setActive(true);
                LOGGER.info("Année académique initiale réactivée : {}", libelle);
            }
            return;
        }

        boolean aucuneAnnee = anneeAcademiqueRepository.count() == 0;
        boolean aucuneActive = anneeAcademiqueRepository.findByActiveTrue().isEmpty();
        boolean active = aucuneAnnee || aucuneActive;

        anneeAcademiqueRepository.save(new AnneeAcademique(
                libelle,
                properties.getAnneeDateDebut(),
                properties.getAnneeDateFin(),
                active
        ));
        LOGGER.info(
                "Année académique initiale créée : {} ({})",
                libelle,
                active ? "active" : "inactive"
        );
    }

    private void verifierConfiguration() {
        String motDePasse = exigerTexte(
                properties.getMotDePasseDemo(),
                "app.initial-data.mot-de-passe-demo"
        );
        int tailleMotDePasse = motDePasse.getBytes(StandardCharsets.UTF_8).length;
        if (tailleMotDePasse < 8 || tailleMotDePasse > 72) {
            throw new IllegalStateException(
                    "app.initial-data.mot-de-passe-demo doit contenir entre 8 et 72 octets."
            );
        }

        verifierUtilisateur(properties.getAdminNom(), properties.getAdminEmail(), "admin");
        verifierUtilisateur(properties.getAdjointNom(), properties.getAdjointEmail(), "adjoint");
        verifierUtilisateur(properties.getAgentNom(), properties.getAgentEmail(), "agent");
        verifierUtilisateur(properties.getUserNom(), properties.getUserEmail(), "user");

        exigerTexte(properties.getAnneeLibelle(), "app.initial-data.annee-libelle");

        if (properties.getAnneeDateDebut() == null || properties.getAnneeDateFin() == null) {
            throw new IllegalStateException(
                    "Les dates de l'année initiale sont obligatoires."
            );
        }
        if (!properties.getAnneeDateDebut().isBefore(properties.getAnneeDateFin())) {
            throw new IllegalStateException(
                    "app.initial-data.annee-date-debut doit précéder annee-date-fin."
            );
        }

        if (properties.getCategories() == null || properties.getCategories().isEmpty()) {
            throw new IllegalStateException(
                    "app.initial-data.categories doit contenir au moins une catégorie."
            );
        }
    }

    private void verifierUtilisateur(String nom, String email, String prefixe) {
        exigerTexte(nom, "app.initial-data." + prefixe + "-nom");
        String emailNettoye = exigerTexte(
                email,
                "app.initial-data." + prefixe + "-email"
        );
        if (!emailNettoye.contains("@")) {
            throw new IllegalStateException(
                    "app.initial-data." + prefixe + "-email n'est pas une adresse valide."
            );
        }
    }

    private String exigerTexte(String valeur, String propriete) {
        if (valeur == null || valeur.isBlank()) {
            throw new IllegalStateException("La propriété " + propriete + " est obligatoire.");
        }
        return valeur.trim();
    }

    private String normaliserEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private record UtilisateurInitial(String nom, String email, Role role) {
    }
}
