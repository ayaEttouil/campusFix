import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_card.dart';

/// Groupe de squelettes animés par un seul contrôleur (shimmer).
class AppShimmer extends StatefulWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controleur = AnimationController(
    vsync: this,
    duration: AppDurations.shimmer,
  )..repeat();

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controleur,
      builder: (context, child) {
        final progression = _controleur.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.5 + 3 * progression, 0),
              end: Alignment(-0.5 + 3 * progression, 0),
              colors: const [
                AppColors.skeletonBase,
                AppColors.skeletonHighlight,
                AppColors.skeletonBase,
              ],
              stops: const [0.25, 0.5, 0.75],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadii.xs,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class AppSkeletonLine extends StatelessWidget {
  const AppSkeletonLine({
    super.key,
    this.width,
    this.height = 12,
    this.radius = AppRadii.xs,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppSkeletonBox(width: width, height: height, radius: radius);
  }
}

/// Squelette d'une carte de demande.
class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({super.key, this.padding = AppSpacing.card});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: padding,
      shadow: false,
      color: Colors.transparent,
      borderColor: AppColors.skeletonBase,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppSkeletonLine(width: 80, height: 12),
              const Spacer(),
              AppSkeletonBox(width: 72, height: 24, radius: AppRadii.pill),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const AppSkeletonLine(width: 210, height: 18),
          const SizedBox(height: AppSpacing.sm),
          const AppSkeletonLine(width: 150, height: 12),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              AppSkeletonBox(width: 78, height: 24, radius: AppRadii.pill),
              const SizedBox(width: AppSpacing.sm),
              AppSkeletonBox(width: 92, height: 24, radius: AppRadii.pill),
            ],
          ),
        ],
      ),
    );
  }
}

/// Liste de squelettes pour les écrans de chargement.
class AppListSkeleton extends StatelessWidget {
  const AppListSkeleton({
    super.key,
    this.itemCount = 4,
    this.padding = AppSpacing.page,
    this.showSearch = true,
  });

  final int itemCount;
  final EdgeInsetsGeometry padding;
  final bool showSearch;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSearch) ...[
              const AppSkeletonBox(height: 50, radius: AppRadii.md),
              const SizedBox(height: AppSpacing.lg),
            ],
            for (var index = 0; index < itemCount; index++) ...[
              if (index > 0) const SizedBox(height: AppSpacing.cardGap),
              const AppSkeletonCard(),
            ],
          ],
        ),
      ),
    );
  }
}
