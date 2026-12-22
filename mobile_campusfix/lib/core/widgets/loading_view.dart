import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'app_states.dart';

/// Chargement sous forme de squelettes, avec message accessible.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return AppLoadingState(
      message: message ?? 'Chargement en cours…',
      itemCount: 3,
      padding: const EdgeInsets.all(AppSpacing.lg),
    );
  }
}
