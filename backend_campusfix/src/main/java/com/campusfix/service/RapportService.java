package com.campusfix.service;

import com.campusfix.dto.rapport.RapportRequest;
import com.campusfix.dto.rapport.RapportResponse;
import com.campusfix.dto.ticket.UtilisateurResume;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.exception.RegleMetierException;
import com.campusfix.exception.RessourceIntrouvableException;
import com.campusfix.model.Adjoint;
import com.campusfix.model.Rapport;
import com.campusfix.model.Role;
import com.campusfix.model.StatutRapport;
import com.campusfix.model.User;
import com.campusfix.repository.RapportRepository;
import com.campusfix.security.CurrentUserService;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Objects;

@Service
public class RapportService {

    private final RapportRepository rapportRepository;
    private final CurrentUserService currentUserService;

    public RapportService(
            RapportRepository rapportRepository,
            CurrentUserService currentUserService
    ) {
        this.rapportRepository = rapportRepository;
        this.currentUserService = currentUserService;
    }

    @Transactional(readOnly = true)
    public List<RapportResponse> lister(StatutRapport statut) {
        User utilisateur = currentUserService.getUtilisateurConnecte();

        List<Rapport> rapports = switch (utilisateur.getRole()) {
            case ADMIN -> rapportRepository.findAllByOrderByDateCreationDesc();
            case ADJOINT -> rapportRepository.findByAuteurIdOrderByDateCreationDesc(
                    utilisateur.getId()
            );
            default -> throw new AccessDeniedException(
                    "Seuls un adjoint ou un administrateur peuvent consulter les rapports."
            );
        };

        return rapports.stream()
                .filter(rapport -> statut == null || rapport.getStatut() == statut)
                .map(this::versResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public RapportResponse detail(Long id) {
        Rapport rapport = charger(id);
        verifierLecture(rapport, currentUserService.getUtilisateurConnecte());
        return versResponse(rapport);
    }

    @Transactional
    public RapportResponse creer(RapportRequest request) {
        User utilisateur = currentUserService.getUtilisateurConnecte();

        if (!(utilisateur instanceof Adjoint auteur)) {
            throw new AccessDeniedException("Seul un adjoint peut rédiger un rapport.");
        }

        Rapport rapport = new Rapport(
                nettoyerTitre(request.titre()),
                nettoyerPeriode(request.periode()),
                nettoyerContenu(request.contenu()),
                auteur
        );

        return versResponse(rapportRepository.save(rapport));
    }

    @Transactional
    public RapportResponse modifier(Long id, RapportRequest request) {
        Rapport rapport = charger(id);
        verifierAuteur(rapport, currentUserService.getUtilisateurConnecte());
        verifierBrouillon(rapport);

        rapport.setTitre(nettoyerTitre(request.titre()));
        rapport.setPeriode(nettoyerPeriode(request.periode()));
        rapport.setContenu(nettoyerContenu(request.contenu()));

        return versResponse(rapport);
    }

    @Transactional
    public void supprimer(Long id) {
        Rapport rapport = charger(id);
        verifierAuteur(rapport, currentUserService.getUtilisateurConnecte());
        verifierBrouillon(rapport);
        rapportRepository.delete(rapport);
    }

    @Transactional
    public RapportResponse envoyer(Long id) {
        Rapport rapport = charger(id);
        verifierAuteur(rapport, currentUserService.getUtilisateurConnecte());
        verifierBrouillon(rapport);
        verifierPeriodeDisponible(rapport);

        rapport.setStatut(StatutRapport.ENVOYE);
        return versResponse(rapport);
    }

    @Transactional
    public RapportResponse marquerLu(Long id) {
        User utilisateur = currentUserService.getUtilisateurConnecte();
        if (utilisateur.getRole() != Role.ADMIN) {
            throw new AccessDeniedException(
                    "Seul un administrateur peut marquer un rapport comme lu."
            );
        }

        Rapport rapport = charger(id);

        if (rapport.getStatut() == StatutRapport.LU) {
            throw new RegleMetierException("Ce rapport est déjà marqué comme lu.");
        }
        if (rapport.getStatut() != StatutRapport.ENVOYE) {
            throw new RegleMetierException(
                    "Un rapport doit être envoyé avant de pouvoir être marqué comme lu."
            );
        }

        rapport.setStatut(StatutRapport.LU);
        return versResponse(rapport);
    }

    private Rapport charger(Long id) {
        return rapportRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Rapport introuvable avec l'identifiant " + id + "."
                ));
    }

    private void verifierLecture(Rapport rapport, User utilisateur) {
        if (utilisateur.getRole() == Role.ADMIN) {
            return;
        }

        if (utilisateur.getRole() == Role.ADJOINT
                && Objects.equals(rapport.getAuteur().getId(), utilisateur.getId())) {
            return;
        }

        throw new AccessDeniedException("Vous n'avez pas accès à ce rapport.");
    }

    private void verifierAuteur(Rapport rapport, User utilisateur) {
        if (!(utilisateur instanceof Adjoint)
                || !Objects.equals(rapport.getAuteur().getId(), utilisateur.getId())) {
            throw new AccessDeniedException(
                    "Seul l'auteur du rapport peut effectuer cette action."
            );
        }
    }

    private void verifierBrouillon(Rapport rapport) {
        if (rapport.getStatut() != StatutRapport.BROUILLON) {
            throw new RegleMetierException(
                    "Seul un rapport au statut BROUILLON peut être modifié, envoyé ou supprimé."
            );
        }
    }

    private void verifierPeriodeDisponible(Rapport rapport) {
        boolean dejaEnvoye = rapportRepository.existsByAuteurIdAndPeriodeAndStatutIn(
                rapport.getAuteur().getId(),
                rapport.getPeriode(),
                List.of(StatutRapport.ENVOYE, StatutRapport.LU)
        );

        if (dejaEnvoye) {
            throw new RegleMetierException(
                    "Un rapport a déjà été envoyé pour la période '"
                            + rapport.getPeriode() + "'."
            );
        }
    }

    private String nettoyerTitre(String titre) {
        if (titre == null || titre.isBlank()) {
            throw new ParametreInvalideException("Le titre du rapport est obligatoire.");
        }
        return titre.trim();
    }

    private String nettoyerPeriode(String periode) {
        if (periode == null || periode.isBlank()) {
            throw new ParametreInvalideException("La période du rapport est obligatoire.");
        }
        return periode.trim().replaceAll("\\s+", " ");
    }

    private String nettoyerContenu(String contenu) {
        if (contenu == null || contenu.isBlank()) {
            throw new ParametreInvalideException("Le contenu du rapport est obligatoire.");
        }
        return contenu.trim();
    }

    private RapportResponse versResponse(Rapport rapport) {
        Adjoint auteur = rapport.getAuteur();

        UtilisateurResume auteurResponse = auteur == null
                ? null
                : new UtilisateurResume(
                        auteur.getId(),
                        auteur.getNom(),
                        auteur.getEmail(),
                        auteur.getRole().name()
                );

        return new RapportResponse(
                rapport.getId(),
                rapport.getTitre(),
                rapport.getPeriode(),
                rapport.getContenu(),
                rapport.getDateCreation(),
                rapport.getStatut(),
                auteurResponse
        );
    }
}
