import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_illustration.dart';
import '../../../core/widgets/app_text_field.dart';
import '../application/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _motDePasseController = TextEditingController();

  bool _enChargement = false;
  String? _erreurServeur;

  @override
  void dispose() {
    _emailController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    final formulaire = _formKey.currentState;
    if (formulaire == null || !formulaire.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    ref.read(authControllerProvider.notifier).effacerMessage();

    setState(() {
      _enChargement = true;
      _erreurServeur = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .connecter(
            email: _emailController.text,
            motDePasse: _motDePasseController.text,
          );
    } on ApiException catch (erreur) {
      if (mounted) {
        setState(() => _erreurServeur = erreur.message);
      }
    } on Object {
      if (mounted) {
        setState(() => _erreurServeur = AppStrings.serveurInjoignable);
      }
    } finally {
      if (mounted) {
        setState(() => _enChargement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messageSession = ref.watch(
      authControllerProvider.select((state) => state.message),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xxxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _EnteteConnexion(),
                    const SizedBox(height: AppSpacing.xxl),
                    if (messageSession != null) ...[
                      _BandeauSession(
                        message: messageSession,
                        onFermer: () {
                          ref
                              .read(authControllerProvider.notifier)
                              .effacerMessage();
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            AppStrings.connexion,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Accédez à votre espace CampusFix.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppTextField(
                            fieldKey: const Key('login-email'),
                            controller: _emailController,
                            label: 'Email',
                            hint: 'prenom.nom@campusfix.ma',
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            validator: Validators.email,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            fieldKey: const Key('login-password'),
                            controller: _motDePasseController,
                            label: AppStrings.motDePasse,
                            hint: 'Votre mot de passe',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: Validators.motDePasse,
                            onFieldSubmitted: (_) {
                              if (!_enChargement) {
                                _seConnecter();
                              }
                            },
                          ),
                          if (_erreurServeur != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            _MessageErreur(message: _erreurServeur!),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          AppButton(
                            key: const Key('login-submit'),
                            label: AppStrings.seConnecter,
                            loading: _enChargement,
                            onPressed: _enChargement ? null : _seConnecter,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'CampusFix — gestion des demandes de dépannage',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EnteteConnexion extends StatelessWidget {
  const _EnteteConnexion();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        const AppIllustration(
          type: AppIllustrationType.university,
          size: 116,
          semanticLabel: 'Logo CampusFix',
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.appName,
          style: theme.textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppStrings.etablissement,
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppStrings.slogan,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _BandeauSession extends StatelessWidget {
  const _BandeauSession({required this.message, required this.onFermer});

  final String message;
  final VoidCallback onFermer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            AppIcons.information,
            size: 20,
            color: AppColors.accentForeground,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.accentForeground),
            ),
          ),
          IconButton(
            tooltip: AppStrings.fermer,
            onPressed: onFermer,
            icon: const Icon(
              AppIcons.fermer,
              size: 19,
              color: AppColors.accentForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageErreur extends StatelessWidget {
  const _MessageErreur({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.erreur, size: 20, color: AppColors.danger),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
