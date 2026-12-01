package com.campusfix.repository;

import com.campusfix.dto.ticket.TicketFiltre;
import com.campusfix.model.Agent;
import com.campusfix.model.Role;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.JoinType;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.jpa.domain.Specification;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * Spécifications JPA utilisées pour les filtres et la visibilité des tickets.
 */
public final class TicketSpecifications {

    private TicketSpecifications() {
    }

    /**
     * L'administrateur et l'adjoint voient tous les tickets.
     * L'agent voit les tickets qui lui sont assignés et ceux qu'il a créés.
     * L'utilisateur ne voit que ses propres tickets.
     */
    public static Specification<Ticket> visibilite(User utilisateur) {
        return (root, query, cb) -> {
            Role role = utilisateur.getRole();

            if (role == Role.ADMIN || role == Role.ADJOINT) {
                return cb.conjunction();
            }

            if (role == Role.USER) {
                return cb.equal(root.get("createur").get("id"), utilisateur.getId());
            }

            if (role == Role.AGENT) {
                // Jointure explicite à gauche : un ticket créé par l'agent
                // mais non encore assigné doit rester visible.
                Join<Ticket, Agent> agent = root.join("agentAssigne", JoinType.LEFT);
                return cb.or(
                        cb.equal(agent.get("id"), utilisateur.getId()),
                        cb.equal(root.get("createur").get("id"), utilisateur.getId())
                );
            }

            return cb.disjunction();
        };
    }

    public static Specification<Ticket> filtres(TicketFiltre filtre) {
        return (root, query, cb) -> {
            if (filtre == null) {
                return cb.conjunction();
            }

            List<Predicate> predicats = new ArrayList<>();

            if (filtre.statut() != null) {
                predicats.add(cb.equal(root.get("statut"), filtre.statut()));
            }
            if (filtre.priorite() != null) {
                predicats.add(cb.equal(root.get("priorite"), filtre.priorite()));
            }
            if (filtre.categorieId() != null) {
                predicats.add(cb.equal(root.get("categorie").get("id"), filtre.categorieId()));
            }
            if (filtre.archive() != null) {
                predicats.add(cb.equal(root.get("archive"), filtre.archive()));
            }
            if (filtre.recherche() != null && !filtre.recherche().isBlank()) {
                String motif = "%" + echapperMotif(filtre.recherche().trim().toLowerCase(Locale.ROOT)) + "%";
                predicats.add(cb.or(
                        cb.like(cb.lower(root.get("titre")), motif, '\\'),
                        cb.like(cb.lower(root.get("description")), motif, '\\'),
                        cb.like(cb.lower(root.get("reference")), motif, '\\')
                ));
            }

            return predicats.isEmpty()
                    ? cb.conjunction()
                    : cb.and(predicats.toArray(new Predicate[0]));
        };
    }

    private static String echapperMotif(String valeur) {
        return valeur
                .replace("\\", "\\\\")
                .replace("%", "\\%")
                .replace("_", "\\_");
    }
}
