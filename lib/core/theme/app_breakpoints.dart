import 'package:flutter/widgets.dart';

/// Breakpoints responsive unifiés (audit design 2026-06-12).
///
/// Avant, chaque page définissait les siens (home : 1200/600 ; recos :
/// 1200/800/600 ; auth : 1200/900/600) — incohérent. Stratégie unique :
///
/// | Largeur      | Catégorie | Usage typique                          |
/// |--------------|-----------|----------------------------------------|
/// | < 360        | (compact) | petit téléphone — 2 colonnes de covers |
/// | < 600        | mobile    | téléphone — 3 (4 en paysage)           |
/// | 600 - 799    | tablet    | tablette portrait — 4 à 5 colonnes     |
/// | 800 - 1199   | desktop   | tablette paysage / laptop — 5 à 7      |
/// | ≥ 1200       | wide      | web large — 7, contenu borné à 1100    |
///
/// Depuis la refonte « aniverse » (2026-12), le nombre de colonnes n'est
/// plus fixé par palier : il découle de la largeur utile et d'une largeur
/// minimale de cover ([minCoverWidth]), comme les carrousels d'aniverse
/// (`basis-1/2` → `basis-1/7`). Un 320 dp passe à 2 colonnes : avec un
/// texte à 130 %, 3 colonnes de 93 dp ne laissaient pas lire les titres.
///
/// Usage :
/// ```dart
/// LayoutBuilder(builder: (context, constraints) {
///   final bp = AppBreakpoints.of(constraints.maxWidth);
///   return GridView(... crossAxisCount: bp.gridColumns ...);
/// })
/// ```
class AppBreakpoints {
  static const double tablet = 600;
  static const double desktop = 800;
  static const double wide = 1200;

  /// À partir de cette largeur, les carrousels horizontaux affichent des
  /// flèches (souris, grand écran) — cf. `HorizontalScrollArrows`.
  static const double carouselArrows = 768;

  /// Largeur max du contenu centré sur très grand écran (lecture confort).
  static const double contentMaxWidth = 1100;

  final double width;

  const AppBreakpoints.of(this.width);

  bool get isMobile => width < tablet;
  bool get isTablet => width >= tablet && width < desktop;
  bool get isDesktop => width >= desktop && width < wide;
  bool get isWide => width >= wide;

  /// ≥ tablet (600) — utile pour les layouts 2 colonnes.
  bool get isAtLeastTablet => width >= tablet;

  /// Sous cette largeur, téléphone compact (320 dp) : grilles à 2 colonnes.
  static const double compactPhone = 360;

  /// Écart entre deux covers d'une grille ou d'un carrousel.
  static const double gridGap = 12;

  /// Largeur minimale d'une cover de grille selon la catégorie d'écran.
  double get minCoverWidth {
    if (isDesktop || isWide) return 128;
    if (isTablet) return 120;
    return 100;
  }

  /// Largeur utile d'une grille pleine page (contenu borné, padding ôté).
  double get gridContentWidth {
    final bounded = width < contentMaxWidth ? width : contentMaxWidth;
    final side = isMobile ? 12.0 : (isTablet ? 24.0 : 48.0);
    final usable = bounded - 2 * side;
    return usable < 0 ? 0 : usable;
  }

  /// Colonnes de grille pour les covers manga : autant que la largeur en
  /// laisse tenir à [minCoverWidth], bornées à 2..8.
  ///
  /// Sur téléphone, 4 colonnes au plus : sinon un téléphone en paysage
  /// (≈ 580 dp) en afficherait plus qu'une tablette de 600 dp.
  int get gridColumns {
    final n = columnsFor(gridContentWidth, minCoverWidth);
    return isMobile && n > 4 ? 4 : n;
  }

  /// Nombre de colonnes de largeur ≥ [minCellWidth] dans [contentWidth].
  static int columnsFor(
    double contentWidth,
    double minCellWidth, {
    double gap = gridGap,
  }) {
    final n = ((contentWidth + gap) / (minCellWidth + gap)).floor();
    return n.clamp(2, 8);
  }

  /// Largeur d'une carte de carrousel : environ 2,6 cartes visibles sur un
  /// téléphone (la dernière dépasse, elle invite à faire défiler), puis des
  /// cartes plus grandes et plus nombreuses à mesure que l'écran grandit.
  double get carouselCardWidth {
    if (isWide) return 168;
    if (isDesktop) return 152;
    if (isTablet) return 140;
    final fit = (width - 2 * 16) / 2.6;
    return fit.clamp(112.0, 150.0).floorToDouble();
  }

  /// Padding horizontal de page : serré sur mobile, centré au-delà de
  /// [contentMaxWidth] sur très grand écran.
  double get pagePadding {
    if (width >= contentMaxWidth + 96) {
      return (width - contentMaxWidth) / 2;
    }
    if (isDesktop || isWide) return 48;
    if (isTablet) return 24;
    return 12;
  }
}

/// Contraint le contenu à [AppBreakpoints.contentMaxWidth] et le centre —
/// wrapper standard pour rendre une page lisible sur desktop large sans
/// réécrire son layout interne.
class AppContentWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const AppContentWidth({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
