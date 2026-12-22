/// Microcopy partagée de l'application.
abstract final class AppStrings {
  static const String appName = 'CampusFix';
  static const String appVersion = '1.0.0';
  static const String etablissement = 'Université Euromed de Fès';
  static const String slogan = 'Signalez un problème, suivez sa résolution.';

  // Actions générales
  static const String reessayer = 'Réessayer';
  static const String annuler = 'Annuler';
  static const String confirmer = 'Confirmer';
  static const String fermer = 'Fermer';
  static const String comprendre = 'Compris';
  static const String appliquer = 'Appliquer';
  static const String ignorer = 'Ignorer';
  static const String modifier = 'Modifier';
  static const String supprimer = 'Supprimer';
  static const String enregistrer = 'Enregistrer';
  static const String envoyer = 'Envoyer';

  // Chargement et erreurs
  static const String chargement = 'Chargement en cours…';
  static const String erreurSurvenue = 'Une erreur est survenue';
  static const String erreurChargement = 'Impossible de charger les données.';
  static const String serveurInjoignable =
      'Impossible de joindre le serveur. Vérifiez votre connexion.';
  static const String sessionExpiree =
      'Votre session a expiré. Reconnectez-vous.';

  // Recherche et filtres
  static const String rechercherDemande = 'Rechercher une demande…';
  static const String effacerRecherche = 'Effacer la recherche';
  static const String recherche = 'Recherche';
  static const String filtres = 'Filtres';
  static const String reinitialiserFiltres = 'Réinitialiser les filtres';
  static const String aucuneDemande = 'Aucune demande';
  static const String aucuneDemandeCorrespondante =
      'Aucune demande ne correspond à vos critères.';
  static const String aucuneDemandePourMoment =
      'Aucune demande pour le moment.';

  // Connexion et compte
  static const String connexion = 'Connexion';
  static const String seConnecter = 'Se connecter';
  static const String deconnexion = 'Déconnexion';
  static const String email = 'Adresse e-mail';
  static const String motDePasse = 'Mot de passe';
  static const String afficherMotDePasse = 'Afficher le mot de passe';
  static const String masquerMotDePasse = 'Masquer le mot de passe';
  static const String profil = 'Profil';

  // Demandes
  static const String nouvelleDemande = 'Nouvelle demande';
  static const String mesDemandes = 'Mes demandes';
  static const String demandesAttribuees = 'Demandes attribuées';
  static const String toutesLesDemandes = 'Toutes les demandes';
  static const String detailDemande = 'Détail de la demande';
  static const String signalerProbleme = 'Signaler un problème';
  static const String suivreDemande = 'Suivre ma demande';

  // Navigation
  static const String tableauDeBord = 'Tableau de bord';
  static const String rapports = 'Rapports';
  static const String administration = 'Administration';
}
