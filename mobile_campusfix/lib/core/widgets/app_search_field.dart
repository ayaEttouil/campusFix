import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../utils/strings.dart';

/// Champ de recherche arrondi, avec effacement rapide.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    this.controller,
    this.hint = AppStrings.rechercherDemande,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final bool _controleurInterne = widget.controller == null;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rafraichir);
  }

  @override
  void dispose() {
    _controller.removeListener(_rafraichir);
    if (_controleurInterne) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _rafraichir() {
    if (mounted) {
      setState(() {});
    }
  }

  void _effacer() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: AppStrings.recherche,
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(AppIcons.recherche, size: 21),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: _effacer,
                  tooltip: AppStrings.effacerRecherche,
                  icon: const Icon(
                    AppIcons.fermer,
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                ),
        ),
      ),
    );
  }
}
