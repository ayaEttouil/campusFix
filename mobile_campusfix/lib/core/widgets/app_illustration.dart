import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum AppIllustrationType { university, empty, error, tools }

/// Illustration légère, dessinée sans dépendance externe.
class AppIllustration extends StatelessWidget {
  const AppIllustration({
    super.key,
    required this.type,
    this.size = 120,
    this.semanticLabel,
  });

  final AppIllustrationType type;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _AppIllustrationPainter(type),
        ),
      ),
    );
  }
}

class _AppIllustrationPainter extends CustomPainter {
  const _AppIllustrationPainter(this.type);

  final AppIllustrationType type;

  @override
  void paint(Canvas canvas, Size size) {
    final echelle = size.shortestSide / 120;
    canvas.save();
    canvas.scale(echelle);

    final fond = switch (type) {
      AppIllustrationType.university => AppColors.primarySoft,
      AppIllustrationType.empty => AppColors.primarySoft,
      AppIllustrationType.error => AppColors.dangerSoft,
      AppIllustrationType.tools => AppColors.accentSoft,
    };
    canvas.drawCircle(const Offset(60, 60), 58, Paint()..color = fond);

    switch (type) {
      case AppIllustrationType.university:
        _dessinerUniversite(canvas);
      case AppIllustrationType.empty:
        _dessinerVide(canvas);
      case AppIllustrationType.error:
        _dessinerErreur(canvas);
      case AppIllustrationType.tools:
        _dessinerOutils(canvas);
    }

    canvas.restore();
  }

  void _dessinerUniversite(Canvas canvas) {
    final contour = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final batiment = RRect.fromLTRBR(32, 48, 88, 96, const Radius.circular(3));
    canvas.drawRRect(batiment, Paint()..color = AppColors.surface);
    canvas.drawRRect(batiment, contour);

    final toit = Path()
      ..moveTo(26, 52)
      ..lineTo(60, 28)
      ..lineTo(94, 52)
      ..close();
    canvas.drawPath(toit, Paint()..color = AppColors.primary);

    canvas.drawRect(
      const Rect.fromLTWH(58, 18, 18, 6),
      Paint()..color = AppColors.accent,
    );
    canvas.drawLine(
      const Offset(60, 24),
      const Offset(60, 30),
      Paint()
        ..color = AppColors.primaryDark
        ..strokeWidth = 2,
    );

    final colonne = Paint()..color = AppColors.primaryLight;
    for (final x in <double>[38, 46, 74, 82]) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, 58, x + 3, 88, const Radius.circular(1.5)),
        colonne,
      );
    }

    final porte = RRect.fromLTRBR(54, 74, 66, 96, const Radius.circular(6));
    canvas.drawRRect(porte, Paint()..color = AppColors.primarySoft);
    canvas.drawRRect(porte, contour);

    final marches = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(28, 100), const Offset(92, 100), marches);
    canvas.drawLine(const Offset(24, 105), const Offset(96, 105), marches);
  }

  void _dessinerVide(Canvas canvas) {
    final contour = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final document = RRect.fromLTRBR(30, 24, 88, 94, const Radius.circular(7));
    canvas.drawRRect(document, Paint()..color = AppColors.surface);
    canvas.drawRRect(document, contour);

    final trait = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(41, 38), const Offset(77, 38), trait);

    final traitLeger = Paint()
      ..color = AppColors.border
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(41, 50), const Offset(77, 50), traitLeger);
    canvas.drawLine(const Offset(41, 60), const Offset(68, 60), traitLeger);

    final loupe = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(const Offset(77, 76), 15, loupe);
    canvas.drawLine(
      const Offset(88, 87),
      const Offset(100, 99),
      Paint()
        ..color = AppColors.accent
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _dessinerErreur(Canvas canvas) {
    canvas.drawCircle(
      const Offset(60, 60),
      37,
      Paint()..color = AppColors.surface,
    );
    canvas.drawCircle(
      const Offset(60, 60),
      37,
      Paint()
        ..color = AppColors.danger
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final point = Paint()
      ..color = AppColors.danger
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(60, 43), const Offset(60, 66), point);
    canvas.drawCircle(
      const Offset(60, 78),
      3,
      Paint()..color = AppColors.danger,
    );
  }

  void _dessinerOutils(Canvas canvas) {
    final manche = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(42, 92), const Offset(70, 62), manche);

    canvas.drawCircle(
      const Offset(77, 55),
      14,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.drawLine(
      const Offset(68, 47),
      const Offset(74, 41),
      Paint()
        ..color = AppColors.primarySoft
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    canvas.save();
    canvas.translate(81, 88);
    canvas.rotate(-0.7);
    final poignee = RRect.fromLTRBR(-6, -13, 6, 13, const Radius.circular(5));
    canvas.drawRRect(poignee, Paint()..color = AppColors.accentForeground);
    canvas.drawLine(
      const Offset(0, -13),
      const Offset(0, -3),
      Paint()
        ..color = AppColors.accentForeground
        ..strokeWidth = 4,
    );
    canvas.restore();

    canvas.drawLine(
      const Offset(74, 92),
      const Offset(56, 68),
      Paint()
        ..color = AppColors.accentForeground
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _AppIllustrationPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
