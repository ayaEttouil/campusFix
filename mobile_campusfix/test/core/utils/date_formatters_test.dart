import 'package:campusfix_mobile/core/utils/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  group('DateFormatters', () {
    test('formate une date en français', () {
      expect(
        DateFormatters.date(DateTime(2026, 9, 1)),
        '01/09/2026',
      );
    });

    test('formate une date et une heure en français', () {
      expect(
        DateFormatters.dateHeure(DateTime(2026, 9, 1, 8, 5)),
        '01/09/2026 08:05',
      );
    });

    test('affiche un tiret pour une date absente', () {
      expect(DateFormatters.date(null), '—');
      expect(DateFormatters.dateHeure(null), '—');
    });

    test('parse une date ISO', () {
      expect(
        DateFormatters.depuisIso('2026-09-01T10:30:00'),
        DateTime(2026, 9, 1, 10, 30),
      );
      expect(DateFormatters.depuisIso('valeur-invalide'), isNull);
    });
  });
}
