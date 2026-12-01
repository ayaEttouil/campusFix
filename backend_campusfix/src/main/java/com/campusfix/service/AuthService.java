package com.campusfix.service;

import com.campusfix.dto.auth.LoginRequest;
import com.campusfix.dto.auth.LoginResponse;
import com.campusfix.dto.auth.UtilisateurResponse;
import com.campusfix.exception.AuthentificationException;
import com.campusfix.security.CampusFixUserDetails;
import com.campusfix.security.JwtService;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.stereotype.Service;

@Service
public class AuthService {

    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    public AuthService(AuthenticationManager authenticationManager, JwtService jwtService) {
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
    }

    public LoginResponse connecter(LoginRequest request) {
        Authentication authentification;

        try {
            authentification = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.email().trim(),
                            request.motDePasse()
                    )
            );
        } catch (DisabledException ex) {
            throw new AuthentificationException(
                    "Votre compte est désactivé. Contactez l'administrateur."
            );
        } catch (AuthenticationException ex) {
            throw new AuthentificationException("Email ou mot de passe incorrect.");
        }

        if (!(authentification.getPrincipal() instanceof CampusFixUserDetails utilisateur)) {
            throw new AuthentificationException("Authentification invalide.");
        }

        String token = jwtService.genererToken(utilisateur);

        UtilisateurResponse profil = new UtilisateurResponse(
                utilisateur.getId(),
                utilisateur.getNom(),
                utilisateur.getUsername(),
                utilisateur.getRole().name(),
                utilisateur.isEnabled()
        );

        return new LoginResponse(
                token,
                "Bearer",
                jwtService.getExpirationMs() / 1000,
                utilisateur.getRole().name(),
                profil
        );
    }
}
