import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Hiérarchie typographique Inter de CampusFix.
abstract final class AppTypography {
  static const String family = 'Inter';
  static const List<String> fallback = <String>['Roboto', 'sans-serif'];

  static TextTheme textTheme({
    Color primary = AppColors.textPrimary,
    Color secondary = AppColors.textSecondary,
    bool inherit = false,
  }) {
    return TextTheme(
      displayLarge: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 34,
        height: 1.16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: primary,
      ),
      displayMedium: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 30,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: primary,
      ),
      displaySmall: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 28,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: primary,
      ),
      headlineLarge: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 26,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primary,
      ),
      headlineMedium: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 24,
        height: 1.24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      headlineSmall: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 22,
        height: 1.27,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleLarge: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleMedium: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleSmall: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 15,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodyMedium: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodySmall: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 13,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      labelLarge: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelMedium: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelSmall: TextStyle(
        inherit: inherit,
        textBaseline: TextBaseline.alphabetic,
        fontFamily: family,
        fontSize: 11,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondary,
      ),
    );
  }

  static TextStyle secondaryBody(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: AppColors.textSecondary);
  }

  static TextStyle caption(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall!
        .copyWith(color: AppColors.textSecondary);
  }
}
