import 'package:campusfix_mobile/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('les thèmes CampusFix peuvent être interpolés', () {
    final premier = AppTheme.light();
    final second = AppTheme.light();

    expect(() => ThemeData.lerp(premier, second, 0.5), returnsNormally);
  });

  test('les styles de texte sont complets et interpolables', () {
    final styles = AppTypography.textTheme();
    final tous = <TextStyle?>[
      styles.displayLarge,
      styles.displayMedium,
      styles.displaySmall,
      styles.headlineLarge,
      styles.headlineMedium,
      styles.headlineSmall,
      styles.titleLarge,
      styles.titleMedium,
      styles.titleSmall,
      styles.bodyLarge,
      styles.bodyMedium,
      styles.bodySmall,
      styles.labelLarge,
      styles.labelMedium,
      styles.labelSmall,
    ];

    for (final style in tous) {
      expect(style, isNotNull);
      expect(style!.inherit, isFalse);
      expect(style.fontFamily, AppTypography.family);
    }

    final theme = AppTheme.light();
    expect(theme.textTheme.labelLarge?.inherit, isFalse);
    expect(theme.textTheme.bodyMedium?.inherit, isFalse);
    expect(theme.textTheme.bodyLarge?.inherit, isFalse);
    expect(theme.textTheme.bodyLarge?.textBaseline, TextBaseline.alphabetic);
    expect(theme.textTheme.bodyMedium?.textBaseline, TextBaseline.alphabetic);
    expect(theme.primaryTextTheme.labelLarge?.inherit, isFalse);
    expect(
      theme.primaryTextTheme.labelLarge?.textBaseline,
      TextBaseline.alphabetic,
    );
  });
}
