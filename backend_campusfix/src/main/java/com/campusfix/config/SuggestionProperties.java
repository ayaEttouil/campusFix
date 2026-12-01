package com.campusfix.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Configuration des règles de suggestion (mots-clés -> catégorie / priorité).
 * Les mots-clés sont centralisés ici et dans application.yml, pas dans le service.
 */
@ConfigurationProperties(prefix = "app.suggestion")
public class SuggestionProperties {

    private String categorieDefaut = "Materiel";

    private Map<String, List<String>> categories = new LinkedHashMap<>();

    private List<String> prioriteHaute = new ArrayList<>();

    private List<String> prioriteBasse = new ArrayList<>();

    public String getCategorieDefaut() {
        return categorieDefaut;
    }

    public void setCategorieDefaut(String categorieDefaut) {
        this.categorieDefaut = categorieDefaut;
    }

    public Map<String, List<String>> getCategories() {
        return categories;
    }

    public void setCategories(Map<String, List<String>> categories) {
        this.categories = categories;
    }

    public List<String> getPrioriteHaute() {
        return prioriteHaute;
    }

    public void setPrioriteHaute(List<String> prioriteHaute) {
        this.prioriteHaute = prioriteHaute;
    }

    public List<String> getPrioriteBasse() {
        return prioriteBasse;
    }

    public void setPrioriteBasse(List<String> prioriteBasse) {
        this.prioriteBasse = prioriteBasse;
    }
}
