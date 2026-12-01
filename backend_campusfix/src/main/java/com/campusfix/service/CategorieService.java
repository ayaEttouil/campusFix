package com.campusfix.service;

import com.campusfix.dto.categorie.CategorieRequest;
import com.campusfix.dto.categorie.CategorieResponse;
import com.campusfix.exception.ParametreInvalideException;
import com.campusfix.exception.RegleMetierException;
import com.campusfix.exception.RessourceIntrouvableException;
import com.campusfix.model.Category;
import com.campusfix.repository.CategoryRepository;
import com.campusfix.repository.TicketRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class CategorieService {

    private final CategoryRepository categoryRepository;
    private final TicketRepository ticketRepository;

    public CategorieService(
            CategoryRepository categoryRepository,
            TicketRepository ticketRepository
    ) {
        this.categoryRepository = categoryRepository;
        this.ticketRepository = ticketRepository;
    }

    @Transactional(readOnly = true)
    public List<CategorieResponse> lister() {
        return categoryRepository.findAllByOrderByNomAsc().stream()
                .map(this::versResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public CategorieResponse detail(Long id) {
        return versResponse(charger(id));
    }

    @Transactional
    public CategorieResponse creer(CategorieRequest request) {
        String nom = nettoyerNom(request.nom());

        if (categoryRepository.existsByNomIgnoreCase(nom)) {
            throw new RegleMetierException(
                    "Une catégorie porte déjà le nom : " + nom + "."
            );
        }

        return versResponse(categoryRepository.save(new Category(nom)));
    }

    @Transactional
    public CategorieResponse modifier(Long id, CategorieRequest request) {
        Category categorie = charger(id);
        String nom = nettoyerNom(request.nom());

        if (categoryRepository.existsByNomIgnoreCaseAndIdNot(nom, id)) {
            throw new RegleMetierException(
                    "Une autre catégorie porte déjà le nom : " + nom + "."
            );
        }

        categorie.setNom(nom);
        return versResponse(categorie);
    }

    @Transactional
    public void supprimer(Long id) {
        Category categorie = charger(id);

        if (ticketRepository.existsByCategorieId(id)) {
            throw new RegleMetierException(
                    "Impossible de supprimer la catégorie '" + categorie.getNom()
                            + "' car des tickets y sont rattachés."
            );
        }

        categoryRepository.delete(categorie);
    }

    private Category charger(Long id) {
        return categoryRepository.findById(id)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Catégorie introuvable avec l'identifiant " + id + "."
                ));
    }

    private String nettoyerNom(String nom) {
        String valeur = nom.trim();
        if (valeur.isEmpty()) {
            throw new ParametreInvalideException(
                    "Le nom de la catégorie est obligatoire."
            );
        }
        return valeur;
    }

    private CategorieResponse versResponse(Category categorie) {
        return new CategorieResponse(categorie.getId(), categorie.getNom());
    }
}
