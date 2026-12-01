package com.campusfix;

import com.campusfix.model.Priorite;
import com.campusfix.model.Rapport;
import com.campusfix.model.StatutRapport;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.Ticket;
import com.campusfix.repository.CommentRepository;
import com.campusfix.repository.RapportRepository;
import com.campusfix.repository.StatusHistoryRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.EnumSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Vérifie le jeu de données de démonstration enrichi (seed-sample-data).
 */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:campusfix_demo;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "app.initial-data.enabled=true",
        "app.initial-data.seed-sample-data=true",
        "app.initial-data.mot-de-passe-demo=Demo123456!"
})
@ActiveProfiles("test")
@Transactional(readOnly = true)
class DonneesDemonstrationIntegrationTest {

    @Autowired
    private TicketRepository ticketRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RapportRepository rapportRepository;

    @Autowired
    private CommentRepository commentRepository;

    @Autowired
    private StatusHistoryRepository statusHistoryRepository;

    @Autowired
    private com.campusfix.repository.AnneeAcademiqueRepository anneeAcademiqueRepository;

    @Autowired
    private com.campusfix.repository.CategoryRepository categoryRepository;

    @Test
    void leJeuDeDonneesEstRicheEtCohérent() {
        assertThat(ticketRepository.count()).isEqualTo(40);
        assertThat(userRepository.count()).isEqualTo(11);
        assertThat(categoryRepository.count()).isEqualTo(5);
        assertThat(rapportRepository.count()).isEqualTo(6);
        assertThat(commentRepository.count()).isGreaterThan(20);
        assertThat(statusHistoryRepository.count()).isGreaterThanOrEqualTo(40);

        assertThat(userRepository.existsByEmailIgnoreCase("adjoint2@campusfix.ma")).isTrue();
        assertThat(userRepository.existsByEmailIgnoreCase("agent.reseau@campusfix.ma")).isTrue();
        assertThat(userRepository.existsByEmailIgnoreCase("etudiant2@campusfix.ma")).isTrue();

        var annee = anneeAcademiqueRepository.findByActiveTrue().orElseThrow();
        assertThat(annee.getCompteurReference()).isEqualTo(40);

        List<Ticket> tickets = ticketRepository.findAll();

        assertThat(tickets)
                .extracting(Ticket::getStatut)
                .containsAll(EnumSet.allOf(StatutTicket.class));

        assertThat(tickets)
                .extracting(Ticket::getPriorite)
                .containsAll(EnumSet.allOf(Priorite.class));

        assertThat(tickets)
                .allSatisfy(ticket -> assertThat(ticket.getDateCreation()).isNotNull());

        assertThat(
                tickets.stream()
                        .map(ticket -> ticket.getDateCreation().toLocalDate())
                        .distinct()
                        .count()
        ).isGreaterThan(10);

        assertThat(
                tickets.stream()
                        .filter(ticket -> ticket.getAgentAssigne() != null)
                        .count()
        ).isGreaterThan(20);

        assertThat(
                tickets.stream()
                        .map(ticket -> ticket.getCreateur().getId())
                        .distinct()
                        .count()
        ).isGreaterThanOrEqualTo(3);

        Map<StatutRapport, Long> rapportsParStatut = rapportRepository.findAll().stream()
                .collect(Collectors.groupingBy(
                        Rapport::getStatut,
                        Collectors.counting()
                ));

        assertThat(rapportsParStatut.keySet())
                .containsAll(Set.copyOf(EnumSet.allOf(StatutRapport.class)));
    }
}
