package com.campusfix.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;

/**
 * Année académique. Une seule année est active à la fois.
 * Le compteur de références est propre à chaque année.
 */
@Entity
@Table(
        name = "annees_academiques",
        uniqueConstraints = @UniqueConstraint(name = "uk_annees_academiques_libelle", columnNames = "libelle")
)
public class AnneeAcademique {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "Le libellé de l'année est obligatoire")
    @Size(max = 20, message = "Le libellé ne doit pas dépasser 20 caractères")
    @Column(nullable = false, length = 20)
    private String libelle;

    @NotNull(message = "La date de début est obligatoire")
    @Column(name = "date_debut", nullable = false)
    private LocalDate dateDebut;

    @NotNull(message = "La date de fin est obligatoire")
    @Column(name = "date_fin", nullable = false)
    private LocalDate dateFin;

    @Column(nullable = false)
    private boolean active = false;

    @Column(nullable = false)
    private boolean archivee = false;

    @Min(value = 0, message = "Le compteur de références ne peut pas être négatif")
    @Column(name = "compteur_reference", nullable = false)
    private int compteurReference = 0;

    public AnneeAcademique() {
    }

    public AnneeAcademique(String libelle, LocalDate dateDebut, LocalDate dateFin, boolean active) {
        this.libelle = libelle;
        this.dateDebut = dateDebut;
        this.dateFin = dateFin;
        this.active = active;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getLibelle() {
        return libelle;
    }

    public void setLibelle(String libelle) {
        this.libelle = libelle;
    }

    public LocalDate getDateDebut() {
        return dateDebut;
    }

    public void setDateDebut(LocalDate dateDebut) {
        this.dateDebut = dateDebut;
    }

    public LocalDate getDateFin() {
        return dateFin;
    }

    public void setDateFin(LocalDate dateFin) {
        this.dateFin = dateFin;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean active) {
        this.active = active;
    }

    public boolean isArchivee() {
        return archivee;
    }

    public void setArchivee(boolean archivee) {
        this.archivee = archivee;
    }

    public int getCompteurReference() {
        return compteurReference;
    }

    public void setCompteurReference(int compteurReference) {
        this.compteurReference = compteurReference;
    }
}
