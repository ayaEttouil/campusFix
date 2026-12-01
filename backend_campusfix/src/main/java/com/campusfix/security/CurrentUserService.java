package com.campusfix.security;

import com.campusfix.exception.AuthentificationException;
import com.campusfix.model.Role;
import com.campusfix.model.User;
import com.campusfix.repository.UserRepository;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

/**
 * Fournit l'utilisateur authentifié à la couche service.
 */
@Service
public class CurrentUserService {

    private final UserRepository userRepository;

    public CurrentUserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public User getUtilisateurConnecte() {
        Authentication authentification = SecurityContextHolder.getContext().getAuthentication();

        if (authentification == null
                || !authentification.isAuthenticated()
                || !(authentification.getPrincipal() instanceof CampusFixUserDetails details)) {
            throw new AuthentificationException("Aucun utilisateur authentifié.");
        }

        return userRepository.findById(details.getId())
                .orElseThrow(() -> new AuthentificationException(
                        "L'utilisateur authentifié n'existe plus."
                ));
    }

    public Role getRoleUtilisateurConnecte() {
        return getUtilisateurConnecte().getRole();
    }
}
