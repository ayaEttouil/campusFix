package com.campusfix.service;

import com.campusfix.dto.statistique.EvolutionMensuelleResponse;
import com.campusfix.dto.statistique.RepartitionCategorieResponse;
import com.campusfix.dto.statistique.RepartitionPrioriteResponse;
import com.campusfix.dto.statistique.RepartitionStatutResponse;
import com.campusfix.dto.statistique.StatistiquesAgentResponse;
import com.campusfix.dto.statistique.StatistiquesGlobalesResponse;
import com.campusfix.model.Priorite;
import com.campusfix.model.StatutTicket;
import com.campusfix.repository.AgentRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.StatusHistoryRepository;
import com.campusfix.repository.TicketRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class StatistiqueService {

    private final TicketRepository ticketRepository;
    private final CategoryRepository categoryRepository;
    private final StatusHistoryRepository statusHistoryRepository;
    private final AgentRepository agentRepository;

    public StatistiqueService(
            TicketRepository ticketRepository,
            CategoryRepository categoryRepository,
            StatusHistoryRepository statusHistoryRepository,
            AgentRepository agentRepository
    ) {
        this.ticketRepository = ticketRepository;
        this.categoryRepository = categoryRepository;
        this.statusHistoryRepository = statusHistoryRepository;
        this.agentRepository = agentRepository;
    }

    @Transactional(readOnly = true)
    public StatistiquesGlobalesResponse globales() {
        long total = ticketRepository.count();
        long clotures = ticketRepository.countByStatut(StatutTicket.CLOTUREE);
        long archives = ticketRepository.countByArchiveTrue();

        Map<StatutTicket, Long> compteursStatut = new EnumMap<>(StatutTicket.class);
        for (TicketRepository.RepartitionStatut ligne : ticketRepository.compterParStatut()) {
            compteursStatut.put(ligne.getStatut(), ligne.getNombre());
        }

        Map<Priorite, Long> compteursPriorite = new EnumMap<>(Priorite.class);
        for (TicketRepository.RepartitionPriorite ligne : ticketRepository.compterParPriorite()) {
            compteursPriorite.put(ligne.getPriorite(), ligne.getNombre());
        }

        Map<Long, Long> compteursCategorie = new HashMap<>();
        for (TicketRepository.RepartitionCategorie ligne : ticketRepository.compterParCategorie()) {
            compteursCategorie.put(ligne.getCategorieId(), ligne.getNombre());
        }

        List<RepartitionCategorieResponse> parCategorie = categoryRepository
                .findAllByOrderByNomAsc()
                .stream()
                .map(categorie -> new RepartitionCategorieResponse(
                        categorie.getId(),
                        categorie.getNom(),
                        compteursCategorie.getOrDefault(categorie.getId(), 0L)
                ))
                .sorted(Comparator
                        .comparingLong(RepartitionCategorieResponse::nombre)
                        .reversed()
                        .thenComparing(
                                RepartitionCategorieResponse::categorieNom,
                                String.CASE_INSENSITIVE_ORDER
                        ))
                .toList();

        List<RepartitionStatutResponse> parStatut = Arrays.stream(StatutTicket.values())
                .map(statut -> new RepartitionStatutResponse(
                        statut,
                        compteursStatut.getOrDefault(statut, 0L)
                ))
                .toList();

        List<RepartitionPrioriteResponse> parPriorite = Arrays.stream(Priorite.values())
                .map(priorite -> new RepartitionPrioriteResponse(
                        priorite,
                        compteursPriorite.getOrDefault(priorite, 0L)
                ))
                .toList();

        return new StatistiquesGlobalesResponse(
                total,
                total - clotures,
                clotures,
                archives,
                delaiMoyenResolutionHeures(),
                parStatut,
                parPriorite,
                parCategorie,
                evolutionMensuelle()
        );
    }

    @Transactional(readOnly = true)
    public List<StatistiquesAgentResponse> agents() {
        Map<Long, long[]> compteurs = new HashMap<>();

        for (TicketRepository.StatistiquesAgent ligne
                : ticketRepository.statistiquesParAgent(StatutTicket.CLOTUREE)) {
            compteurs.put(
                    ligne.getAgentId(),
                    new long[]{ligne.getTotalTickets(), ligne.getTicketsClotures()}
            );
        }

        return agentRepository.findAll().stream()
                .map(agent -> {
                    long[] valeurs = compteurs.getOrDefault(agent.getId(), new long[]{0L, 0L});
                    return new StatistiquesAgentResponse(
                            agent.getId(),
                            agent.getNom(),
                            valeurs[0],
                            valeurs[0] - valeurs[1],
                            valeurs[1]
                    );
                })
                .sorted(Comparator
                        .comparingLong(StatistiquesAgentResponse::totalTickets)
                        .reversed()
                        .thenComparing(
                                StatistiquesAgentResponse::agentNom,
                                String.CASE_INSENSITIVE_ORDER
                        ))
                .toList();
    }

    private double delaiMoyenResolutionHeures() {
        List<StatusHistoryRepository.DateCloture> dates = statusHistoryRepository
                .trouverDatesCloture(StatutTicket.CLOTUREE);

        double moyenne = dates.stream()
                .mapToDouble(date -> Duration.between(
                        date.getDateCreation(),
                        date.getDateCloture()
                ).toMinutes() / 60.0)
                .filter(valeur -> valeur >= 0)
                .average()
                .orElse(0.0);

        return Math.round(moyenne * 100.0) / 100.0;
    }

    private List<EvolutionMensuelleResponse> evolutionMensuelle() {
        List<TicketRepository.EvolutionMensuelle> lignes = ticketRepository
                .evolutionMensuelle();

        if (lignes.isEmpty()) {
            return List.of();
        }

        Map<YearMonth, Long> compteurs = new HashMap<>();
        YearMonth premier = null;
        YearMonth dernier = null;

        for (TicketRepository.EvolutionMensuelle ligne : lignes) {
            YearMonth mois = YearMonth.of(ligne.getAnnee(), ligne.getMois());
            compteurs.put(mois, ligne.getNombre());

            if (premier == null || mois.isBefore(premier)) {
                premier = mois;
            }
            if (dernier == null || mois.isAfter(dernier)) {
                dernier = mois;
            }
        }

        List<EvolutionMensuelleResponse> resultat = new ArrayList<>();
        for (YearMonth mois = premier; !mois.isAfter(dernier); mois = mois.plusMonths(1)) {
            resultat.add(new EvolutionMensuelleResponse(
                    mois.getYear(),
                    mois.getMonthValue(),
                    compteurs.getOrDefault(mois, 0L)
            ));
        }

        return resultat;
    }
}
