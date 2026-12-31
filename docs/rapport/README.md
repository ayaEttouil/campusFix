# Rapport de projet de fin de module — CampusFix

Ce dossier contient le rapport LaTeX et sa version PDF.

## Fichiers

- `rapport_campusfix.tex` : fichier LaTeX principal.
- `preamble.tex` : préambule, palette, styles et commandes.
- `sections/` : chapitres, résumé, bibliographie et annexes.
- `diagrams/` : diagrammes TikZ (architecture bi-frontend, architecture Angular, architecture backend, architecture mobile, états, séquences).
- `images/` : captures d'écran de l'application Flutter, maquette de la console Angular, logos et diagrammes StarUML (cas d'utilisation, classes, séquence).
- `rapport_campusfix.pdf` : rapport compilé (PDF final).

## Compilation

Avec Tectonic (utilisé pour produire le PDF livré) :

```powershell
cd docs\rapport
tectonic -X compile rapport_campusfix.tex
```

Avec une distribution TeX classique (XeLaTeX ou pdfLaTeX) :

```powershell
cd docs\rapport
xelatex rapport_campusfix.tex
xelatex rapport_campusfix.tex
```

## Personnalisation de la page de garde

Les champs de la page de garde se modifient dans `preamble.tex` :

```latex
\newcommand{\etablissement}{Université Euromed de Fès --- EIDIA}
\newcommand{\module}{Web and Mobile DevOps}
\newcommand{\etudiant}{BENNANI GABSI Zineb et ET-TOUIL Aya}
\newcommand{\encadrant}{EL ABDERRAHMANI Abdellatif}
\newcommand{\anneeUniv}{2026--2027}
```

La page de garde reprend les logos `logo/euromed.jpg` et `logo/eidia.png` (hauteur 2,5 cm) et le titre du rapport.

## Contenu

1. Introduction générale
2. Analyse des besoins et étude fonctionnelle (diagramme de cas d'utilisation StarUML)
3. Conception (diagrammes StarUML de classes et de séquence, dictionnaire des données, modèle relationnel)
4. Architecture et réalisation du backend
5. Application mobile Flutter
6. Frontend web Angular : console d'administration
7. Tests, qualité et validation
8. Déploiement, exploitation et intégration continue
9. Conclusion générale et perspectives
10. Bibliographie et annexes (exemples d'API, variables d'environnement, guide de lancement)
