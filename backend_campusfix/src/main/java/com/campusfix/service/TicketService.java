package com.campusfix.service;

import com.campusfix.dto.PageResponse;
import com.campusfix.dto.ticket.ChangementStatutRequest;
import com.campusfix.dto.ticket.CommentaireRequest;
import com.campusfix.dto.ticket.CommentaireResponse;
import com.campusfix.dto.ticket.TicketDetailResponse;
import com.campusfix.dto.ticket.TicketFiltre;
import com.campusfix.dto.ticket.TicketRequest;
import com.campusfix.dto.ticket.TicketResponse;
import com.campusfix.dto.ticket.AssignationAgentRequest;
import com.campusfix.exception.AucuneAnneeActiveException;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.exception.RegleMetierException;
import com.campusfix.exception.RessourceIntrouvableException;
import com.campusfix.exception.TransitionStatutException;
import com.campusfix.model.Agent;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Comment;
import com.campusfix.model.Role;
import com.campusfix.model.StatusHistory;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.CommentRepository;
import com.campusfix.repository.StatusHistoryRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.repository.TicketSpecifications;
import com.campusfix.security.CurrentUserService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;

@Service
public class TicketService {

    private static final Map<StatutTicket, Set<StatutTicket>> TRANSITIONS = Map.of(
            StatutTicket.NOUVELLE, Set.of(StatutTicket.EN_COURS, StatutTicket.CLOTUREE),
            StatutTicket.EN_COURS, Set.of(StatutTicket.EN_ATTENTE, StatutTicket.CLOTUREE),
            StatutTicket.EN_ATTENTE, Set.of(StatutTicket.EN_COURS, StatutTicket.CLOTUREE),
            StatutTicket.CLOTUREE, Set.of()
    );

    private final TicketRepository ticketRepository;
    private final CategoryRepository categoryRepository;
    private final AgentRepository agentRepository;
    private final AnneeAcademiqueRepository anneeAcademiqueRepository;
    private final StatusHistoryRepository statusHistoryRepository;
    private final CommentRepository commentRepository;
    private final CurrentUserService currentUserService;
    private final TicketMapper ticketMapper;

    public TicketService(
            TicketRepository ticketRepository,
            CategoryRepository categoryRepository,
            AgentRepository agentRepository,
            AnneeAcademiqueRepository anneeAcademiqueRepository,
            StatusHistoryRepository statusHistoryRepository,
            CommentRepository commentRepository,
            CurrentUserService currentUserService,
            TicketMapper ticketMapper
    ) {
        this.ticketRepository = ticketRepository;
        this.categoryRepository = categoryRepository;
        this.agentRepository = agentRepository;
        this.anneeAcademiqueRepository = anneeAcademiqueRepository;
        this.statusHistoryRepository = statusHistoryRepository;
        this.commentRepository = commentRepository;
        this.currentUserService = currentUserService;
        this.ticketMapper = ticketMapper;
    }

    @Transactional
    public TicketResponse creer(TicketRequest request) {
        String titre = nettoyerTitre(request.titre());
        String description = request.description().trim();

        User utilisateur = currentUserService.getUtilisateurConnecte();
        Category categorie = chargerCategorie(request.categorieId());

        AnneeAcademique annee = anneeAcademiqueRepository.findActiveForUpdate()
                .orElseThrow(() -> new AucuneAnneeActiveException(
                        "Aucune année académique active. Contactez l'administrateur."
                ));

        if (annee.isArchivee()) {
            throw new AucuneAnneeActiveException(
                    "L'année académique active est archivée. Contactez l'administrateur."
            );
        }

        Ticket ticket = new Ticket();
        ticket.setReference(genererReference(annee));
        ticket.setTitre(titre);
        ticket.setDescription(description);
        ticket.setPriorite(request.priorite());
        ticket.setCategorie(categorie);
        ticket.setCreateur(utilisateur);
        ticket.setAnneeAcademique(annee);
        ticket.setStatut(StatutTicket.NOUVELLE);
        ticket.setArchive(false);
        ticket.ajouterHistorique(new StatusHistory(
                ticket,
                null,
                StatutTicket.NOUVELLE,
                utilisateur
        ));

        return ticketMapper.versResume(ticketRepository.save(ticket));
    }

    @Transactional(readOnly = true)
    public PageResponse<TicketResponse> lister(TicketFiltre filtre, Pageable pageable) {
        User utilisateur = currentUserService.getUtilisateurConnecte();

        Specification<Ticket> specification = Specification.allOf(
                TicketSpecifications.visibilite(utilisateur),
                TicketSpecifications.filtres(filtre)
        );

        Page<TicketResponse> page = ticketRepository.findAll(specification, pageable)
                .map(ticketMapper::versResume);

        return PageResponse.depuis(page);
    }

    @Transactional(readOnly = true)
    public TicketDetailResponse detail(Long id) {
        User utilisateur = currentUserService.getUtilisateurConnecte();
        Ticket ticket = chargerTicket(id);
        verifierVisibilite(ticket, utilisateur);

        List<StatusHistory> historique = statusHistoryRepository
                .findByTicketIdOrderByDateChangementAsc(id);
        List<Comment> commentaires = commentRepository
                .findByTicketIdOrderByDateAsc(id);

        return ticketMapper.versDetail(ticket, historique, commentaires);
    }

    @Transactional
    public TicketResponse modifier(Long id, TicketRequest request) {
        String titre = nettoyerTitre(request.titre());
        String description = request.description().trim();

        User utilisateur = currentUserService.getUtilisateurConnecte();
        Ticket ticket = chargerTicket(id);

        verifierVisibilite(ticket, utilisateur);
        verifierNonArchive(ticket);

        if (ticket.getStatut() == StatutTicket.CLOTUREE) {
            throw new RegleMetierException("Un ticket clôturé ne peut plus être modifié.");
        }

        boolean gestionnaire = estGestionnaire(utilisateur);
        boolean createur = estCreateur(ticket, utilisateur);

        if (!gestionnaire && !createur) {
            throw new AccessDeniedException(
                    "Vous n'avez pas les droits nécessaires pour modifier ce ticket."
            );
        }

        if (!gestionnaire && ticket.getStatut() != StatutTicket.NOUVELLE) {
            throw new RegleMetierException(
                    "Un ticket ne peut être modifié par son créateur que tant qu'il est au statut NOUVELLE."
            );
        }

        Category categorie = chargerCategorie(request.categorieId());

        ticket.setTitre(titre);
        ticket.setDescription(description);
        ticket.setPriorite(request.priorite());
        ticket.setCategorie(categorie);

        return ticketMapper.versResume(ticket);
    }

    @Transactional
    public void supprimer(Long id) {
        User utilisateur = currentUserService.getUtilisateurConnecte();
        Ticket ticket = chargerTicket(id);

        verifierVisibilite(ticket, utilisateur);
        verifierNonArchive(ticket);

        boolean administrateur = utilisateur.getRole() == Role.ADMIN;
        boolean createurNouveau = estCreateur(ticket, utilisateur)
                && ticket.getStatut() == StatutTicket.NOUVELLE;

        if (!administrateur && !createurNouveau) {
            throw new AccessDeniedException(
                    "Seul le créateur d'un ticket encore au statut NOUVELLE ou un administrateur peut le supprimer."
            );
        }

        ticketRepository.delete(ticket);
    }

    @Transactional
    public TicketResponse changerStatut(Long id, ChangementStatutRequest request) {
        User utilisateur = currentUserService.getUtilisateurConnecte();
        Ticket ticket = chargerTicket(id);

        verifierVisibilite(ticket, utilisateur);
        verifierNonArchive(ticket);

        if (ticket.getStatut() == StatutTicket.CLOTUREE) {
            throw new RegleMetierException("Un ticket clôturé ne peut plus changer de statut.");
        }

        verifierDroitChangementStatut(ticket, utilisateur);

        StatutTicket ancienStatut = ticket.getStatut();
        StatutTicket nouveauStatut = request.statut();

        verifierTransitionAutorisee(ancienStatut, nouveauStatut);

        if (nouveauStatut == StatutTicket.EN_COURS) {
            Agent agent = ticket.getAgentAssigne();
            if (agent == null) {
                throw new RegleMetierException(
                        "Le ticket doit être assigné à un agent avant de passer au statut EN_COURS."
                );
            }
            if (!agent.isActif()) {
                throw new RegleMetierException(
                        "L'agent assigné est désactivé. Assignez un agent actif avant de reprendre le ticket."
                );
            }
        }

        ticket.setStatut(nouveauStatut);
        ticket.ajouterHistorique(new StatusHistory(
                ticket,
                ancienStatut,
                nouveauStatut,
                utilisateur
        ));

        return ticketMapper.versResume(ticket);
    }

    @Transactional
    public TicketResponse assigner(Long id, AssignationAgentRequest request) {
        User utilisateur = currentUserService.getUtilisateurConnecte();

        if (!estGestionnaire(utilisateur)) {
            throw new AccessDeniedException(
                    "Seuls un adjoint ou un administrateur peuvent assigner un ticket."
            );
        }

        Ticket ticket = chargerTicket(id);
        verifierNonArchive(ticket);

        if (ticket.getStatut() == StatutTicket.CLOTUREE) {
            throw new RegleMetierException("Un ticket clôturé ne peut plus être assigné.");
        }

        Agent agent = agentRepository.findByIdAndActifTrue(request.agentId())
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Agent actif introuvable avec l'identifiant " + request.agentId() + "."
                ));

        if (ticket.getAgentAssigne() != null
                && Objects.equals(ticket.getAgentAssigne().getId(), agent.getId())) {
            throw new RegleMetierException("Le ticket est déjà assigné à cet agent.");
        }

        ticket.setAgentAssigne(agent);

        return ticketMapper.versResume(ticket);
    }

    @Transactional
    public CommentaireResponse commenter(Long id, CommentaireRequest request) {
        User utilisateur = currentUserService.getUtilisateurConnecte();
        Ticket ticket = chargerTicket(id);

        verifierVisibilite(ticket, utilisateur);
        verifierNonArchive(ticket);

        if (ticket.getStatut() == StatutTicket.CLOTUREE) {
            throw new RegleMetierException("Un ticket clôturé ne peut plus recevoir de commentaires.");
        }

        Comment commentaire = new Comment(ticket, utilisateur, request.texte().trim());
        Comment enregistre = commentRepository.save(commentaire);

        return ticketMapper.versCommentaire(enregistre);
    }

    private Ticket chargerTicket(Long id) {
        return ticketRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Ticket introuvable avec l'identifiant " + id + "."
                ));
    }

    private Category chargerCategorie(Long id) {
        return categoryRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Catégorie introuvable avec l'identifiant " + id + "."
                ));
    }

    private String nettoyerTitre(String titre) {
        String valeur = titre.trim();
        if (valeur.length() < 5) {
            throw new ParametreInvalideException(
                    "Le titre doit contenir au moins 5 caractères."
            );
        }
        return valeur;
    }

    private String genererReference(AnneeAcademique annee) {
        int compteur = annee.getCompteurReference();
        String reference;

        do {
            if (compteur == Integer.MAX_VALUE) {
                throw new RegleMetierException(
                        "Le compteur de références de l'année académique est épuisé."
                );
            }
            compteur++;
            reference = String.format(
                    Locale.ROOT,
                    "CF-%d-%04d",
                    annee.getDateDebut().getYear(),
                    compteur
            );
        } while (ticketRepository.existsByReference(reference));

        annee.setCompteurReference(compteur);
        return reference;
    }

    private void verifierVisibilite(Ticket ticket, User utilisateur) {
        boolean autorise = switch (utilisateur.getRole()) {
            case ADMIN, ADJOINT -> true;
            case AGENT -> estCreateur(ticket, utilisateur) || estAgentAssigne(ticket, utilisateur);
            case USER -> estCreateur(ticket, utilisateur);
        };

        if (!autorise) {
            throw new AccessDeniedException("Vous n'avez pas accès à ce ticket.");
        }
    }

    private void verifierDroitChangementStatut(Ticket ticket, User utilisateur) {
        Role role = utilisateur.getRole();

        if (role == Role.ADMIN || role == Role.ADJOINT) {
            return;
        }

        if (role == Role.AGENT && estAgentAssigne(ticket, utilisateur)) {
            return;
        }

        throw new AccessDeniedException(
                "Seul l'agent assigné, un adjoint ou un administrateur peut changer le statut de ce ticket."
        );
    }

    private void verifierTransitionAutorisee(StatutTicket ancienStatut, StatutTicket nouveauStatut) {
        if (ancienStatut == nouveauStatut) {
            throw new TransitionStatutException(
                    "Le ticket est déjà au statut " + ancienStatut + "."
            );
        }

        Set<StatutTicket> statutsAutorises = TRANSITIONS.getOrDefault(ancienStatut, Set.of());

        if (!statutsAutorises.contains(nouveauStatut)) {
            throw new TransitionStatutException(
                    "Transition de statut non autorisée : " + ancienStatut + " -> " + nouveauStatut + "."
            );
        }
    }

    private void verifierNonArchive(Ticket ticket) {
        if (ticket.isArchive()) {
            throw new RegleMetierException(
                    "Ce ticket est archivé et ne peut plus être modifié."
            );
        }
    }

    private boolean estGestionnaire(User utilisateur) {
        return utilisateur.getRole() == Role.ADMIN || utilisateur.getRole() == Role.ADJOINT;
    }

    private boolean estCreateur(Ticket ticket, User utilisateur) {
        return ticket.getCreateur() != null
                && Objects.equals(ticket.getCreateur().getId(), utilisateur.getId());
    }

    private boolean estAgentAssigne(Ticket ticket, User utilisateur) {
        return ticket.getAgentAssigne() != null
                && Objects.equals(ticket.getAgentAssigne().getId(), utilisateur.getId());
    }
}
