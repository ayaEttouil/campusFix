import 'package:material_ui/material_ui.dart';

import 'app_states.dart';

/// État vide réutilisable, avec action optionnelle.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.title = 'Aucun élément',
    this.icon,
    this.action,
  });

  final String title;
  final String message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: title,
      message: message,
      icon: icon,
      action: action,
    );
  }
}
