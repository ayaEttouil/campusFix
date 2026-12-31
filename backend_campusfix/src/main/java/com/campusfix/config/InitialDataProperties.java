package com.campusfix.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Configuration du jeu de données de démonstration, activé uniquement en développement.
 */
@ConfigurationProperties(prefix = "app.initial-data")
public class InitialDataProperties {

    private boolean enabled = false;

    private boolean seedSampleData = false;

    private boolean seedNewDataset = false;

    private String anneeLibelle = "2026-2027";

    private LocalDate anneeDateDebut = LocalDate.of(2026, 9, 1);

    private LocalDate anneeDateFin = LocalDate.of(2027, 8, 31);

    private String motDePasseDemo;

    private String adminNom = "Administrateur CampusFix";

    private String adminEmail = "admin@campusfix.ma";

    private String adjointNom = "Adjoint CampusFix";

    private String adjointEmail = "adjoint@campusfix.ma";

    private String agentNom = "Agent CampusFix";

    private String agentEmail = "agent@campusfix.ma";

    private String userNom = "Étudiant CampusFix";

    private String userEmail = "user@campusfix.ma";

    private List<String> categories = new ArrayList<>(List.of(
            "Réseau",
            "Matériel",
            "Compte",
            "Salle",
            "Autre"
    ));

    public boolean isEnabled() {
        return enabled;
    }

    public void setEnabled(boolean enabled) {
        this.enabled = enabled;
    }

    public boolean isSeedSampleData() {
        return seedSampleData;
    }

    public void setSeedSampleData(boolean seedSampleData) {
        this.seedSampleData = seedSampleData;
    }

    public boolean isSeedNewDataset() {
        return seedNewDataset;
    }

    public void setSeedNewDataset(boolean seedNewDataset) {
        this.seedNewDataset = seedNewDataset;
    }

    public String getAnneeLibelle() {
        return anneeLibelle;
    }

    public void setAnneeLibelle(String anneeLibelle) {
        this.anneeLibelle = anneeLibelle;
    }

    public LocalDate getAnneeDateDebut() {
        return anneeDateDebut;
    }

    public void setAnneeDateDebut(LocalDate anneeDateDebut) {
        this.anneeDateDebut = anneeDateDebut;
    }

    public LocalDate getAnneeDateFin() {
        return anneeDateFin;
    }

    public void setAnneeDateFin(LocalDate anneeDateFin) {
        this.anneeDateFin = anneeDateFin;
    }

    public String getMotDePasseDemo() {
        return motDePasseDemo;
    }

    public void setMotDePasseDemo(String motDePasseDemo) {
        this.motDePasseDemo = motDePasseDemo;
    }

    public String getAdminNom() {
        return adminNom;
    }

    public void setAdminNom(String adminNom) {
        this.adminNom = adminNom;
    }

    public String getAdminEmail() {
        return adminEmail;
    }

    public void setAdminEmail(String adminEmail) {
        this.adminEmail = adminEmail;
    }

    public String getAdjointNom() {
        return adjointNom;
    }

    public void setAdjointNom(String adjointNom) {
        this.adjointNom = adjointNom;
    }

    public String getAdjointEmail() {
        return adjointEmail;
    }

    public void setAdjointEmail(String adjointEmail) {
        this.adjointEmail = adjointEmail;
    }

    public String getAgentNom() {
        return agentNom;
    }

    public void setAgentNom(String agentNom) {
        this.agentNom = agentNom;
    }

    public String getAgentEmail() {
        return agentEmail;
    }

    public void setAgentEmail(String agentEmail) {
        this.agentEmail = agentEmail;
    }

    public String getUserNom() {
        return userNom;
    }

    public void setUserNom(String userNom) {
        this.userNom = userNom;
    }

    public String getUserEmail() {
        return userEmail;
    }

    public void setUserEmail(String userEmail) {
        this.userEmail = userEmail;
    }

    public List<String> getCategories() {
        return categories;
    }

    public void setCategories(List<String> categories) {
        this.categories = categories;
    }
}
