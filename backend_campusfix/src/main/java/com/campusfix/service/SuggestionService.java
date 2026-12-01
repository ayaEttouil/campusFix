package com.campusfix.service;

import com.campusfix.config.SuggestionProperties;
import com.campusfix.dto.ticket.SuggestionRequest;
import com.campusfix.dto.ticket.SuggestionResponse;
import com.campusfix.exception.RegleMetierException;
import com.campusfix.model.Category;
import com.campusfix.model.Priorite;
import com.campusfix.repository.CategoryRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class SuggestionService {

    private final SuggestionProperties properties;
    private final CategoryRepository categoryRepository;

    public SuggestionService(SuggestionProperties properties, CategoryRepository categoryRepository) {
        this.properties = properties;
        this.categoryRepository = categoryRepository;
    }

    @Transactional(readOnly = true)
    public SuggestionResponse suggerer(SuggestionRequest request) {
        String texte = normaliser(request.description());
        Priorite priorite = determinerPriorite(texte);
        String nomCategorie = determinerCategorie(texte);
        Category categorie = trouverCategorie(nomCategorie);

        return new SuggestionResponse(categorie.getId(), categorie.getNom(), priorite);
    }

    private Priorite determinerPriorite(String texte) {
        if (contientUnMotCle(texte, properties.getPrioriteHaute())) {
            return Priorite.HAUTE;
        }
        if (contientUnMotCle(texte, properties.getPrioriteBasse())) {
            return Priorite.BASSE;
        }
        return Priorite.MOYENNE;
    }

    private String determinerCategorie(String texte) {
        Map<String, List<String>> categories = properties.getCategories();
        if (categories == null || categories.isEmpty()) {
            return properties.getCategorieDefaut();
        }

        String meilleureCategorie = null;
        int meilleurScore = 0;

        for (Map.Entry<String, List<String>> entree : categories.entrySet()) {
            int score = 0;
            if (entree.getValue() != null) {
                for (String motCle : entree.getValue()) {
                    if (motCle != null && !motCle.isBlank()
                            && texte.contains(normaliser(motCle))) {
                        score++;
                    }
                }
            }
            if (score > meilleurScore) {
                meilleurScore = score;
                meilleureCategorie = entree.getKey();
            }
        }

        return meilleureCategorie != null ? meilleureCategorie : properties.getCategorieDefaut();
    }

    private Category trouverCategorie(String nomSuggere) {
        List<Category> categories = categoryRepository.findAllByOrderByNomAsc();

        Category categorie = trouverParNomNormalise(categories, nomSuggere);

        if (categorie == null) {
            categorie = trouverParNomNormalise(categories, properties.getCategorieDefaut());
        }

        if (categorie == null) {
            categorie = categories.stream()
                    .findFirst()
                    .orElseThrow(() -> new RegleMetierException(
                            "Aucune catégorie n'est disponible pour la suggestion."
                    ));
        }

        return categorie;
    }

    /**
     * Les clés de configuration sont en ASCII, alors que les catégories
     * en base peuvent contenir des accents ("Réseau", "Matériel").
     */
    private Category trouverParNomNormalise(List<Category> categories, String nom) {
        String cible = normaliser(nom);
        if (cible.isBlank()) {
            return null;
        }
        return categories.stream()
                .filter(categorie -> normaliser(categorie.getNom()).equals(cible))
                .findFirst()
                .orElse(null);
    }

    private boolean contientUnMotCle(String texte, List<String> motsCles) {
        if (motsCles == null) {
            return false;
        }
        return motsCles.stream()
                .filter(mot -> mot != null && !mot.isBlank())
                .map(this::normaliser)
                .anyMatch(texte::contains);
    }

    private String normaliser(String valeur) {
        if (valeur == null) {
            return "";
        }
        return Normalizer.normalize(valeur, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT);
    }
}
