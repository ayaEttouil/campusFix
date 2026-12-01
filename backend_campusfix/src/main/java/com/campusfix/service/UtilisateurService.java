package com.campusfix.service;

import com.campusfix.dto.PageResponse;
import com.campusfix.dto.utilisateur.MotDePasseRequest;
import com.campusfix.dto.utilisateur.StatutUtilisateurRequest;
import com.campusfix.dto.utilisateur.UtilisateurCreationRequest;
import com.campusfix.dto.utilisateur.UtilisateurGestionResponse;
import com.campusfix.dto.utilisateur.UtilisateurModificationRequest;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.exception.RegleMetierException;
import com.campusfix.exception.RessourceIntrouvableException;
import com.campusfix.model.Adjoint;
import com.campusfix.model.Admin;
import com.campusfix.model.Agent;
import com.campusfix.model.Role;
import com.campusfix.model.User;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.UserRepository;
import com.campusfix.repository.UserSpecifications;
import com.campusfix.security.CurrentUserService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.Objects;

@Service
public class UtilisateurService {

    private final UserRepository userRepository;
    private final AgentRepository agentRepository;
    private final PasswordEncoder passwordEncoder;
    private final CurrentUserService currentUserService;

    public UtilisateurService(
            UserRepository userRepository,
            AgentRepository agentRepository,
            PasswordEncoder passwordEncoder,
            CurrentUserService currentUserService
    ) {
        this.userRepository = userRepository;
        this.agentRepository = agentRepository;
        this.passwordEncoder = passwordEncoder;
        this.currentUserService = currentUserService;
    }

    @Transactional(readOnly = true)
    public PageResponse<UtilisateurGestionResponse> lister(
            Role role,
            Boolean actif,
            String recherche,
            Pageable pageable
    ) {
        Specification<User> specification = UserSpecifications.filtres(role, actif, recherche);
        Page<UtilisateurGestionResponse> page = userRepository
                .findAll(specification, pageable)
                .map(this::versResponse);

        return PageResponse.depuis(page);
    }

    @Transactional(readOnly = true)
    public UtilisateurGestionResponse detail(Long id) {
        return versResponse(charger(id));
    }

    @Transactional(readOnly = true)
    public java.util.List<UtilisateurGestionResponse> listerAgentsActifs() {
        return agentRepository.findByActifTrueOrderByNomAsc().stream()
                .map(this::versResponse)
                .toList();
    }

    @Transactional
    public UtilisateurGestionResponse creer(UtilisateurCreationRequest request) {
        String email = normaliserEmail(request.email());
        verifierEmailDisponible(email, null);

        String motDePasse = encoderMotDePasse(request.motDePasse());
        String nom = request.nom().trim();
        boolean actif = request.actif() == null || request.actif();

        User utilisateur = switch (request.role()) {
            case USER -> new User(nom, email, motDePasse, actif);
            case AGENT -> new Agent(nom, email, motDePasse, actif);
            case ADJOINT -> new Adjoint(nom, email, motDePasse, actif);
            case ADMIN -> new Admin(nom, email, motDePasse, actif);
        };

        return versResponse(userRepository.save(utilisateur));
    }

    @Transactional
    public UtilisateurGestionResponse modifier(
            Long id,
            UtilisateurModificationRequest request
    ) {
        User utilisateur = charger(id);
        String email = normaliserEmail(request.email());
        verifierEmailDisponible(email, id);

        utilisateur.setNom(request.nom().trim());
        utilisateur.setEmail(email);

        return versResponse(utilisateur);
    }

    @Transactional
    public UtilisateurGestionResponse changerStatut(
            Long id,
            StatutUtilisateurRequest request
    ) {
        User utilisateur = charger(id);
        boolean actif = request.actif();

        if (!actif) {
            User connecte = currentUserService.getUtilisateurConnecte();
            if (Objects.equals(connecte.getId(), id)) {
                throw new RegleMetierException(
                        "Vous ne pouvez pas désactiver votre propre compte."
                );
            }
        }

        utilisateur.setActif(actif);
        return versResponse(utilisateur);
    }

    @Transactional
    public void reinitialiserMotDePasse(Long id, MotDePasseRequest request) {
        User utilisateur = charger(id);
        utilisateur.setMotDePasse(encoderMotDePasse(request.motDePasse()));
    }

    private User charger(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Utilisateur introuvable avec l'identifiant " + id + "."
                ));
    }

    private void verifierEmailDisponible(String email, Long idExclu) {
        boolean existe = idExclu == null
                ? userRepository.existsByEmailIgnoreCase(email)
                : userRepository.existsByEmailIgnoreCaseAndIdNot(email, idExclu);

        if (existe) {
            throw new RegleMetierException(
                    "Un utilisateur utilise déjà l'email : " + email + "."
            );
        }
    }

    private String normaliserEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private String encoderMotDePasse(String motDePasse) {
        if (motDePasse.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new ParametreInvalideException(
                    "Le mot de passe ne doit pas dépasser 72 octets."
            );
        }
        return passwordEncoder.encode(motDePasse);
    }

    private UtilisateurGestionResponse versResponse(User utilisateur) {
        return new UtilisateurGestionResponse(
                utilisateur.getId(),
                utilisateur.getNom(),
                utilisateur.getEmail(),
                utilisateur.getRole().name(),
                utilisateur.isActif()
        );
    }
}
