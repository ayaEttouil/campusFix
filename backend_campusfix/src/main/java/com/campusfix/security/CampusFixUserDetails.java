package com.campusfix.security;

import com.campusfix.model.Role;
import com.campusfix.model.User;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.LinkedHashSet;
import java.util.Set;

/**
 * Représentation Spring Security d'un utilisateur CampusFix.
 * Les rôles AGENT, ADJOINT et ADMIN conservent toujours ROLE_USER.
 */
public class CampusFixUserDetails implements UserDetails {

    private final Long id;
    private final String nom;
    private final String email;
    private final String motDePasse;
    private final Role role;
    private final boolean actif;

    public CampusFixUserDetails(
            Long id,
            String nom,
            String email,
            String motDePasse,
            Role role,
            boolean actif
    ) {
        this.id = id;
        this.nom = nom;
        this.email = email;
        this.motDePasse = motDePasse;
        this.role = role;
        this.actif = actif;
    }

    public static CampusFixUserDetails from(User utilisateur) {
        return new CampusFixUserDetails(
                utilisateur.getId(),
                utilisateur.getNom(),
                utilisateur.getEmail(),
                utilisateur.getMotDePasse(),
                utilisateur.getRole(),
                utilisateur.isActif()
        );
    }

    public Long getId() {
        return id;
    }

    public String getNom() {
        return nom;
    }

    public Role getRole() {
        return role;
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        Set<GrantedAuthority> autorites = new LinkedHashSet<>();
        autorites.add(new SimpleGrantedAuthority(Role.USER.authority()));
        if (role != Role.USER) {
            autorites.add(new SimpleGrantedAuthority(role.authority()));
        }
        return autorites;
    }

    @Override
    public String getPassword() {
        return motDePasse;
    }

    @Override
    public String getUsername() {
        return email;
    }

    @Override
    public boolean isAccountNonExpired() {
        return true;
    }

    @Override
    public boolean isAccountNonLocked() {
        return true;
    }

    @Override
    public boolean isCredentialsNonExpired() {
        return true;
    }

    @Override
    public boolean isEnabled() {
        return actif;
    }
}
