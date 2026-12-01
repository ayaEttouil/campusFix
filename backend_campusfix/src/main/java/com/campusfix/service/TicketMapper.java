package com.campusfix.service;

import com.campusfix.dto.ticket.AnneeResume;
import com.campusfix.dto.ticket.CategorieResume;
import com.campusfix.dto.ticket.CommentaireResponse;
import com.campusfix.dto.ticket.HistoriqueStatutResponse;
import com.campusfix.dto.ticket.TicketDetailResponse;
import com.campusfix.dto.ticket.TicketResponse;
import com.campusfix.dto.ticket.UtilisateurResume;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Comment;
import com.campusfix.model.StatusHistory;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class TicketMapper {

    public TicketResponse versResume(Ticket ticket) {
        return new TicketResponse(
                ticket.getId(),
                ticket.getReference(),
                ticket.getTitre(),
                ticket.getDescription(),
                ticket.getDateCreation(),
                ticket.getPriorite(),
                ticket.getStatut(),
                versCategorie(ticket.getCategorie()),
                versUtilisateur(ticket.getCreateur()),
                versUtilisateur(ticket.getAgentAssigne()),
                versAnnee(ticket.getAnneeAcademique()),
                ticket.isArchive()
        );
    }

    public TicketDetailResponse versDetail(
            Ticket ticket,
            List<StatusHistory> historique,
            List<Comment> commentaires
    ) {
        List<HistoriqueStatutResponse> historiqueResponse = historique.stream()
                .map(this::versHistorique)
                .toList();

        List<CommentaireResponse> commentairesResponse = commentaires.stream()
                .map(this::versCommentaire)
                .toList();

        return new TicketDetailResponse(
                versResume(ticket),
                historiqueResponse,
                commentairesResponse
        );
    }

    public HistoriqueStatutResponse versHistorique(StatusHistory historique) {
        return new HistoriqueStatutResponse(
                historique.getId(),
                historique.getAncienStatut(),
                historique.getNouveauStatut(),
                historique.getDateChangement(),
                versUtilisateur(historique.getAuteur())
        );
    }

    public CommentaireResponse versCommentaire(Comment commentaire) {
        return new CommentaireResponse(
                commentaire.getId(),
                commentaire.getTexte(),
                commentaire.getDate(),
                versUtilisateur(commentaire.getAuteur())
        );
    }

    public UtilisateurResume versUtilisateur(User utilisateur) {
        if (utilisateur == null) {
            return null;
        }
        return new UtilisateurResume(
                utilisateur.getId(),
                utilisateur.getNom(),
                utilisateur.getEmail(),
                utilisateur.getRole().name()
        );
    }

    public CategorieResume versCategorie(Category categorie) {
        if (categorie == null) {
            return null;
        }
        return new CategorieResume(categorie.getId(), categorie.getNom());
    }

    public AnneeResume versAnnee(AnneeAcademique annee) {
        if (annee == null) {
            return null;
        }
        return new AnneeResume(annee.getId(), annee.getLibelle());
    }
}
