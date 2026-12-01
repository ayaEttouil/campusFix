package com.campusfix.repository;

import com.campusfix.model.Admin;
import com.campusfix.model.Adjoint;
import com.campusfix.model.Agent;
import com.campusfix.model.Role;
import com.campusfix.model.User;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.jpa.domain.Specification;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * Filtres de recherche utilisés par l'administration des comptes.
 */
public final class UserSpecifications {

    private UserSpecifications() {
    }

    public static Specification<User> filtres(Role role, Boolean actif, String recherche) {
        return (root, query, cb) -> {
            List<Predicate> predicats = new ArrayList<>();

            if (role != null) {
                predicats.add(cb.equal(root.type(), classePourRole(role)));
            }
            if (actif != null) {
                predicats.add(cb.equal(root.get("actif"), actif));
            }
            if (recherche != null && !recherche.isBlank()) {
                String motif = "%" + echapperMotif(
                        recherche.trim().toLowerCase(Locale.ROOT)
                ) + "%";
                predicats.add(cb.or(
                        cb.like(cb.lower(root.get("nom")), motif, '\\'),
                        cb.like(cb.lower(root.get("email")), motif, '\\')
                ));
            }

            return predicats.isEmpty()
                    ? cb.conjunction()
                    : cb.and(predicats.toArray(new Predicate[0]));
        };
    }

    private static Class<? extends User> classePourRole(Role role) {
        return switch (role) {
            case USER -> User.class;
            case AGENT -> Agent.class;
            case ADJOINT -> Adjoint.class;
            case ADMIN -> Admin.class;
        };
    }

    private static String echapperMotif(String valeur) {
        return valeur
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
    }
}
