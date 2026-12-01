/// Validateurs de formulaires alignés sur les contraintes du backend.
abstract final class Validators {
  static final RegExp _email = RegExp(
    r'^[\w.+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return "L'email est obligatoire.";
    }
    if (!_email.hasMatch(email)) {
      return "L'email n'est pas valide.";
    }
    return null;
  }

  static String? required(
    String? value, {
    String message = 'Ce champ est obligatoire.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? motDePasse(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire.';
    }
    return null;
  }

  static String? titreTicket(String? value) {
    final titre = value?.trim() ?? '';
    if (titre.isEmpty) {
      return 'Le titre est obligatoire.';
    }
    if (titre.length < 5) {
      return 'Le titre doit contenir au moins 5 caractères.';
    }
    if (titre.length > 100) {
      return 'Le titre ne doit pas dépasser 100 caractères.';
    }
    return null;
  }

  static String? descriptionTicket(String? value) {
    final description = value?.trim() ?? '';
    if (description.isEmpty) {
      return 'La description est obligatoire.';
    }
    if (description.length > 4000) {
      return 'La description ne doit pas dépasser 4000 caractères.';
    }
    return null;
  }

  static String? commentaire(String? value) {
    final texte = value?.trim() ?? '';
    if (texte.isEmpty) {
      return 'Le commentaire est obligatoire.';
    }
    if (texte.length > 2000) {
      return 'Le commentaire ne doit pas dépasser 2000 caractères.';
    }
    return null;
  }

  static String? titreRapport(String? value) {
    final titre = value?.trim() ?? '';
    if (titre.isEmpty) {
      return 'Le titre du rapport est obligatoire.';
    }
    if (titre.length > 150) {
      return 'Le titre du rapport ne doit pas dépasser 150 caractères.';
    }
    return null;
  }

  static String? periodeRapport(String? value) {
    final periode = value?.trim() ?? '';
    if (periode.isEmpty) {
      return 'La période est obligatoire.';
    }
    if (periode.length > 30) {
      return 'La période ne doit pas dépasser 30 caractères.';
    }
    return null;
  }

  static String? contenuRapport(String? value) {
    final contenu = value?.trim() ?? '';
    if (contenu.isEmpty) {
      return 'Le contenu du rapport est obligatoire.';
    }
    if (contenu.length > 20000) {
      return 'Le contenu ne doit pas dépasser 20000 caractères.';
    }
    return null;
  }
}
