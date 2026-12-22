import 'package:intl/intl.dart';

/// Formatage des dates en français.
abstract final class DateFormatters {
  static final DateFormat _date = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final DateFormat _dateHeure = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  static String date(DateTime? valeur) {
    if (valeur == null) {
      return '—';
    }
    return _date.format(valeur.toLocal());
  }

  static String dateHeure(DateTime? valeur) {
    if (valeur == null) {
      return '—';
    }
    return _dateHeure.format(valeur.toLocal());
  }

  /// Date relative courte, utile dans les listes.
  static String relative(DateTime? valeur) {
    if (valeur == null) {
      return '—';
    }

    final local = valeur.toLocal();
    final maintenant = DateTime.now();
    final aujourdHui = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );
    final jour = DateTime(local.year, local.month, local.day);
    final difference = aujourdHui.difference(jour).inDays;

    if (difference == 0) {
      return "Aujourd'hui";
    }
    if (difference == 1) {
      return 'Hier';
    }
    if (difference > 1 && difference < 7) {
      return 'Il y a $difference jours';
    }
    return date(local);
  }

  static DateTime? depuisIso(String? valeur) {
    if (valeur == null || valeur.isEmpty) {
      return null;
    }
    return DateTime.tryParse(valeur);
  }
}
