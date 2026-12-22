import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Avatar circulaire à initiales, sans image distante.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.radius = 22,
    this.backgroundColor = AppColors.primarySoft,
    this.foregroundColor = AppColors.primary,
    this.semanticLabel,
  });

  final String name;
  final double radius;
  final Color backgroundColor;
  final Color foregroundColor;
  final String? semanticLabel;

  String get _initiales {
    final mots = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((mot) => mot.isNotEmpty)
        .toList();

    if (mots.isEmpty) return '?';
    if (mots.length == 1) {
      final mot = mots.first;
      return mot.length >= 2
          ? mot.substring(0, 2).toUpperCase()
          : mot.toUpperCase();
    }

    return (mots.first.substring(0, 1) + mots.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel ?? 'Avatar de $name',
      image: true,
      child: ExcludeSemantics(
        child: CircleAvatar(
          radius: radius,
          backgroundColor: backgroundColor,
          child: Text(
            _initiales,
            style: theme.textTheme.titleSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
              fontSize: radius * 0.68,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille carrée douce autour d'une icône.
class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    this.size = 40,
    this.iconSize = 20,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.primary,
    this.semanticLabel,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color background;
  final Color foreground;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: iconSize, color: foreground),
      ),
    );
  }
}
