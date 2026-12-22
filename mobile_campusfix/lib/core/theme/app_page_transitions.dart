import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';

/// Transition latérale douce, commune à toutes les plateformes.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppDurations.slow;

  @override
  Duration get reverseTransitionDuration => AppDurations.normal;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final courbe = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(courbe),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.65, end: 1).animate(courbe),
        child: child,
      ),
    );
  }
}
