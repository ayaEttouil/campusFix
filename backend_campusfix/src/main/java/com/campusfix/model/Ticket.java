package com.campusfix.model;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Index;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Demande de dépannage. La référence est générée par le service métier.
 */
@Entity
@Table(
        name = "tickets",
        uniqueConstraints = @UniqueConstraint(name = "uk_tickets_reference", columnNames = "reference"),
        indexes = {
                @Index(name = "idx_tickets_createur", columnList = "createur_id"),
                @Index(name = "idx_tickets_agent", columnList = "agent_assigne_id"),
                @Index(name = "idx_tickets_annee", columnList = "annee_academique_id"),
                @Index(name = "idx_tickets_statut", columnList = "statut"),
                @Index(name = "idx_tickets_priorite", columnList = "priorite")
        }
)
public class Ticket {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "La référence est obligatoire")
    @Size(max = 20, message = "La référence ne doit pas dépasser 20 caractères")
    @Column(nullable = false, length = 20)
    private String reference;

    @NotBlank(message = "Le titre est obligatoire")
    @Size(min = 5, max = 100, message = "Le titre doit contenir entre 5 et 100 caractères")
    @Column(nullable = false, length = 100)
    private String titre;

    @NotBlank(message = "La description est obligatoire")
    @Size(max = 4000, message = "La description ne doit pas dépasser 4000 caractères")
    @Column(nullable = false, length = 4000)
    private String description;

    @CreationTimestamp
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    @NotNull(message = "La priorité est obligatoire")
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private Priorite priorite = Priorite.MOYENNE;

    @NotNull(message = "Le statut est obligatoire")
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private StatutTicket statut = StatutTicket.NOUVELLE;

    @NotNull(message = "La catégorie est obligatoire")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "categorie_id", nullable = false)
    private Category categorie;

    @NotNull(message = "Le créateur est obligatoire")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "createur_id", nullable = false)
    private User createur;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "agent_assigne_id")
    private Agent agentAssigne;

    @NotNull(message = "L'année académique est obligatoire")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "annee_academique_id", nullable = false)
    private AnneeAcademique anneeAcademique;

    @Column(nullable = false)
    private boolean archive = false;

    @OneToMany(mappedBy = "ticket", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("dateChangement ASC")
    private List<StatusHistory> historique = new ArrayList<>();

    @OneToMany(mappedBy = "ticket", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("date ASC")
    private List<Comment> commentaires = new ArrayList<>();

    public Ticket() {
    }

    public void ajouterHistorique(StatusHistory entree) {
        historique.add(entree);
        entree.setTicket(this);
    }

    public void ajouterCommentaire(Comment commentaire) {
        commentaires.add(commentaire);
        commentaire.setTicket(this);
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getReference() {
        return reference;
    }

    public void setReference(String reference) {
        this.reference = reference;
    }

    public String getTitre() {
        return titre;
    }

    public void setTitre(String titre) {
        this.titre = titre;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public LocalDateTime getDateCreation() {
        return dateCreation;
    }

    public Priorite getPriorite() {
        return priorite;
    }

    public void setPriorite(Priorite priorite) {
        this.priorite = priorite;
    }

    public StatutTicket getStatut() {
        return statut;
    }

    public void setStatut(StatutTicket statut) {
        this.statut = statut;
    }

    public Category getCategorie() {
        return categorie;
    }

    public void setCategorie(Category categorie) {
        this.categorie = categorie;
    }

    public User getCreateur() {
        return createur;
    }

    public void setCreateur(User createur) {
        this.createur = createur;
    }

    public Agent getAgentAssigne() {
        return agentAssigne;
    }

    public void setAgentAssigne(Agent agentAssigne) {
        this.agentAssigne = agentAssigne;
    }

    public AnneeAcademique getAnneeAcademique() {
        return anneeAcademique;
    }

    public void setAnneeAcademique(AnneeAcademique anneeAcademique) {
        this.anneeAcademique = anneeAcademique;
    }

    public boolean isArchive() {
        return archive;
    }

    public void setArchive(boolean archive) {
        this.archive = archive;
    }

    public List<StatusHistory> getHistorique() {
        return historique;
    }

    public void setHistorique(List<StatusHistory> historique) {
        this.historique = historique;
    }

    public List<Comment> getCommentaires() {
        return commentaires;
    }

    public void setCommentaires(List<Comment> commentaires) {
        this.commentaires = commentaires;
    }
}
