import 'package:material_ui/material_ui.dart';

/// Espacements, rayons, tailles et durées partagés.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double giant = 48;

  static const double pageHorizontal = 20;
  static const double pageVertical = 16;
  static const double sectionGap = 24;
  static const double cardGap = 12;
  static const double touchTarget = 48;
  static const double buttonHeight = 52;
  static const double inputHeight = 52;

  static const EdgeInsets page = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
    vertical: pageVertical,
  );

  static const EdgeInsets pageTop = EdgeInsets.fromLTRB(
    pageHorizontal,
    pageVertical,
    pageHorizontal,
    0,
  );

  static const EdgeInsets card = EdgeInsets.all(lg);
  static const EdgeInsets cardLarge = EdgeInsets.all(xl);
  static const EdgeInsets listTile = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
  static const EdgeInsets sheet = EdgeInsets.fromLTRB(xl, sm, xl, xxl);
}

abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 14;
  static const double xl = 16;
  static const double xxl = 20;
  static const double sheet = 24;
  static const double pill = 999;

  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius card = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlRadius = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius button = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration shimmer = Duration(milliseconds: 1400);
}

abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A101828), blurRadius: 20, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x1A101828), blurRadius: 28, offset: Offset(0, 10)),
  ];
}
