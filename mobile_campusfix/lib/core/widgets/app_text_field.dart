import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../utils/strings.dart';

/// Champ de formulaire avec libellé au-dessus et validation intégrée.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.fieldKey,
    this.label,
    this.hint,
    this.helper,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.prefixIcon,
    this.suffix,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.autofillHints,
    this.autovalidateMode,
    this.autofocus = false,
  });

  final Key? fieldKey;
  final String? label;
  final String? hint;
  final String? helper;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int? maxLength;
  final int? minLines;
  final int? maxLines;
  final Iterable<String>? autofillHints;
  final AutovalidateMode? autovalidateMode;
  final bool autofocus;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.obscureText;

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscure = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final suffixIcon = _construireSuffixe(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: AppSpacing.xs),
            child: Text(
              widget.label!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
        TextFormField(
          key: widget.fieldKey,
          controller: widget.controller,
          focusNode: widget.focusNode,
          initialValue: widget.initialValue,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          obscureText: _obscure,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          maxLength: widget.maxLength,
          minLines: widget.minLines,
          maxLines: widget.maxLines,
          autofillHints: widget.autofillHints,
          autovalidateMode: widget.autovalidateMode,
          autofocus: widget.autofocus,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(widget.prefixIcon, size: 21),
            suffixIcon: suffixIcon,
          ),
        ),
        if (widget.helper != null)
          Padding(
            padding: const EdgeInsets.only(left: 2, top: AppSpacing.xs),
            child: Text(widget.helper!, style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }

  Widget? _construireSuffixe(BuildContext context) {
    if (!widget.obscureText && widget.suffix == null) {
      return null;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.suffix != null) widget.suffix!,
        if (widget.obscureText)
          IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            tooltip: _obscure
                ? AppStrings.afficherMotDePasse
                : AppStrings.masquerMotDePasse,
            icon: Icon(
              _obscure ? AppIcons.visibility : AppIcons.visibilityOff,
              size: 21,
            ),
          ),
      ],
    );
  }
}
