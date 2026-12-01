package com.campusfix.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/**
 * Rapport statistique rédigé par un adjoint sur une période donnée.
 */
@Entity
@Table(name = "rapports")
public class Rapport {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "Le titre du rapport est obligatoire")
    @Size(max = 150, message = "Le titre du rapport ne doit pas dépasser 150 caractères")
    @Column(nullable = false, length = 150)
    private String titre;

    @NotBlank(message = "La période du rapport est obligatoire")
    @Size(max = 30, message = "La période ne doit pas dépasser 30 caractères")
    @Column(nullable = false, length = 30)
    private String periode;

    @NotBlank(message = "Le contenu du rapport est obligatoire")
    @Size(max = 20000, message = "Le contenu du rapport ne doit pas dépasser 20000 caractères")
    @Column(nullable = false, length = 20000)
    private String contenu;

    @CreationTimestamp
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    @NotNull
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "auteur_id", nullable = false)
    private Adjoint auteur;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private StatutRapport statut = StatutRapport.BROUILLON;

    public Rapport() {
    }

    public Rapport(String titre, String periode, String contenu, Adjoint auteur) {
        this.titre = titre;
        this.periode = periode;
        this.contenu = contenu;
        this.auteur = auteur;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getTitre() {
        return titre;
    }

    public void setTitre(String titre) {
        this.titre = titre;
    }

    public String getPeriode() {
        return periode;
    }

    public void setPeriode(String periode) {
        this.periode = periode;
    }

    public String getContenu() {
        return contenu;
    }

    public void setContenu(String contenu) {
        this.contenu = contenu;
    }

    public LocalDateTime getDateCreation() {
        return dateCreation;
    }

    public Adjoint getAuteur() {
        return auteur;
    }

    public void setAuteur(Adjoint auteur) {
        this.auteur = auteur;
    }

    public StatutRapport getStatut() {
        return statut;
    }

    public void setStatut(StatutRapport statut) {
        this.statut = statut;
    }
}
