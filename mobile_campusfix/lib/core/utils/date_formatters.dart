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

  static DateTime? depuisIso(String? valeur) {
    if (valeur == null || valeur.isEmpty) {
      return null;
    }
    return DateTime.tryParse(valeur);
  }
}
