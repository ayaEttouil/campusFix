package com.campusfix;

import com.campusfix.config.InitialDataProperties;
import com.campusfix.config.NouveauJeuDonneesInitializer;
import com.campusfix.model.AnneeAcademique;
import com.campusfix.model.Category;
import com.campusfix.model.Priorite;
import com.campusfix.model.StatutTicket;
import com.campusfix.model.StatusHistory;
import com.campusfix.model.Ticket;
import com.campusfix.model.User;
import com.campusfix.repository.AnneeAcademiqueRepository;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.CommentRepository;
import com.campusfix.repository.StatusHistoryRepository;
import com.campusfix.repository.TicketRepository;
import com.campusfix.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Vérifie le nouveau jeu de données de demandes traitées/clôturées. Le test
 * place volontairement un ticket dans une année archivée pour s'assurer que
 * l'archivage des données précédentes ne bloque pas le nouveau seed.
 */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:campusfix_new_dataset;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "app.initial-data.enabled=true",
        "app.initial-data.seed-sample-data=false",
        "app.initial-data.seed-new-dataset=false",
        "app.initial-data.mot-de-passe-demo=Demo123456!"
})
@ActiveProfiles("test")
class NouveauJeuDonneesIntegrationTest {

    @Autowired
    private NouveauJeuDonneesInitializer initializer;

    @Autowired
    private InitialDataProperties properties;

    @Autowired
    private TicketRepository ticketRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private AnneeAcademiqueRepository anneeAcademiqueRepository;

    @Autowired
    private CommentRepository commentRepository;

    @Autowired
    private StatusHistoryRepository statusHistoryRepository;

    @Test
    void leNouveauJeuEstCreeDansLAnneeActiveSansToucherAuxDonneesArchivees() {
        // Données archivées existantes : elles ne doivent jamais être modifiées.
        AnneeAcademique archivee = new AnneeAcademique(
                "2025-2026",
                LocalDate.of(2025, 9, 1),
                LocalDate.of(2026, 8, 31),
                false
        );
        archivee.setArchivee(true);
        anneeAcademiqueRepository.save(archivee);

        User createurArchive = userRepository.findByEmailIgnoreCase("user@campusfix.ma").orElseThrow();
        Category categorieArchive = categoryRepository.findAllByOrderByNomAsc().get(0);
        Ticket ticketArchive = new Ticket();
        ticketArchive.setReference("CF-2025-0001");
        ticketArchive.setTitre("Ticket de l'année archivée");
        ticketArchive.setDescription("Ce ticket appartient à une année déjà archivée.");
        ticketArchive.setPriorite(Priorite.BASSE);
        ticketArchive.setStatut(StatutTicket.CLOTUREE);
        ticketArchive.setCategorie(categorieArchive);
        ticketArchive.setCreateur(createurArchive);
        ticketArchive.setAnneeAcademique(archivee);
        ticketArchive.setArchive(true);
        ticketRepository.save(ticketArchive);

        // Un ancien ticket encore présent dans l'année active ne doit pas non
        // plus empêcher l'ajout du nouveau jeu de données.
        AnneeAcademique active = anneeAcademiqueRepository.findByActiveTrue().orElseThrow();
        Ticket ancienActif = new Ticket();
        ancienActif.setReference("CF-2026-0001");
        ancienActif.setTitre("Ancienne demande active");
        ancienActif.setDescription("Ticket déjà présent avant le nouveau seed.");
        ancienActif.setPriorite(Priorite.BASSE);
        ancienActif.setStatut(StatutTicket.NOUVELLE);
        ancienActif.setCategorie(categorieArchive);
        ancienActif.setCreateur(createurArchive);
        ancienActif.setAnneeAcademique(active);
        ancienActif.setArchive(false);
        ticketRepository.save(ancienActif);
        active.setCompteurReference(1);
        anneeAcademiqueRepository.save(active);
        ticketRepository.flush();

        assertThat(ticketRepository.count()).isEqualTo(2);

        properties.setSeedNewDataset(true);
        initializer.run(new DefaultApplicationArguments(new String[0]));

        AnneeAcademique activeApres = anneeAcademiqueRepository.findByActiveTrue().orElseThrow();
        assertThat(activeApres.getLibelle()).isEqualTo("2026-2027");
        assertThat(activeApres.isArchivee()).isFalse();
        assertThat(activeApres.getCompteurReference()).isEqualTo(31);

        assertThat(ticketRepository.count()).isEqualTo(32);
        assertThat(ticketRepository.countByAnneeAcademiqueId(activeApres.getId())).isEqualTo(31);

        Ticket ancienRelu = ticketRepository.findByReference("CF-2025-0001").orElseThrow();
        assertThat(ancienRelu.isArchive()).isTrue();
        assertThat(ancienRelu.getAnneeAcademique().getId()).isEqualTo(archivee.getId());

        Ticket ancienActifRelu = ticketRepository.findByReference("CF-2026-0001").orElseThrow();
        assertThat(ancienActifRelu.getTitre()).isEqualTo("Ancienne demande active");
        assertThat(ancienActifRelu.getStatut()).isEqualTo(StatutTicket.NOUVELLE);
        assertThat(ancienActifRelu.isArchive()).isFalse();

        List<Ticket> tickets = ticketRepository
                .findByAnneeAcademiqueIdOrderByReferenceAsc(activeApres.getId())
                .stream()
                .filter(ticket -> !ticket.getReference().equals("CF-2026-0001"))
                .toList();
        assertThat(tickets).hasSize(30);
        assertThat(tickets)
                .allSatisfy(ticket -> {
                    assertThat(ticket.getReference()).startsWith("CF-2026-");
                    assertThat(ticket.isArchive()).isFalse();
                    assertThat(ticket.getAnneeAcademique().getId()).isEqualTo(activeApres.getId());
                    assertThat(ticket.getDateCreation()).isNotNull();
                });

        Set<String> references = tickets.stream()
                .map(Ticket::getReference)
                .collect(Collectors.toSet());
        assertThat(references).hasSize(30);
        assertThat(references).contains("CF-2026-0002", "CF-2026-0031");

        Map<StatutTicket, Long> parStatut = tickets.stream()
                .collect(Collectors.groupingBy(Ticket::getStatut, Collectors.counting()));
        assertThat(parStatut.get(StatutTicket.CLOTUREE)).isEqualTo(20);
        assertThat(parStatut.get(StatutTicket.EN_COURS)).isEqualTo(5);
        assertThat(parStatut.get(StatutTicket.EN_ATTENTE)).isEqualTo(3);
        assertThat(parStatut.get(StatutTicket.NOUVELLE)).isEqualTo(2);

        assertThat(tickets)
                .extracting(Ticket::getPriorite)
                .containsAll(Set.of(Priorite.HAUTE, Priorite.MOYENNE, Priorite.BASSE));

        long ticketsAvecAgent = tickets.stream()
                .filter(ticket -> ticket.getAgentAssigne() != null)
                .count();
        assertThat(ticketsAvecAgent).isEqualTo(28);

        assertThat(statusHistoryRepository.count()).isGreaterThanOrEqualTo(60);
        assertThat(commentRepository.count()).isGreaterThanOrEqualTo(30);

        List<Ticket> cloturees = tickets.stream()
                .filter(ticket -> ticket.getStatut() == StatutTicket.CLOTUREE)
                .toList();
        assertThat(cloturees).hasSize(20);
        assertThat(cloturees).allSatisfy(ticket -> {
            List<StatusHistory> historique = statusHistoryRepository
                    .findByTicketIdOrderByDateChangementAsc(ticket.getId());
            assertThat(historique).isNotEmpty();
            assertThat(historique.get(historique.size() - 1).getNouveauStatut())
                    .isEqualTo(StatutTicket.CLOTUREE);
            assertThat(historique)
                    .extracting(StatusHistory::getDateChangement)
                    .isSorted();
            assertThat(commentRepository.findByTicketIdOrderByDateAsc(ticket.getId()))
                    .isNotEmpty();
        });

        // Une deuxième exécution ne crée aucun doublon.
        initializer.run(new DefaultApplicationArguments(new String[0]));
        assertThat(ticketRepository.count()).isEqualTo(32);
        assertThat(ticketRepository.countByAnneeAcademiqueId(activeApres.getId())).isEqualTo(31);
    }
}
