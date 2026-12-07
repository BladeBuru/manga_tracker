import 'package:flutter/painting.dart' show TextScaler;
import 'package:mangatracker/core/theme/app_breakpoints.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/manga/widgets/manga_card.dart';

/// Dimensions de l'accueil catalogue derivees de la largeur disponible.
///
/// Un seul endroit pour la largeur des cartes, la hauteur des covers (ratio
/// 2:3) et le padding de page : les carrousels, les squelettes et la page
/// « Tout voir » lisent les memes valeurs, donc restent alignes.
class HomeLayoutMetrics {
  /// Hauteur du bloc texte sous la cover d'une [MangaCard] non compacte
  /// (titre sur deux lignes + ligne annee / note), a la taille de texte 1.
  /// Pour la mise en page, passer par [cardTextBlockHeightFor] : le bloc
  /// grandit avec la taille de texte de l'utilisateur.
  static const double cardTextBlockHeight = MangaCard.textBlockHeight;

  /// Bloc texte a la taille de texte de l'utilisateur
  /// (`MediaQuery.textScalerOf(context)`).
  static double cardTextBlockHeightFor(TextScaler textScaler) =>
      MangaCard.textBlockHeightFor(textScaler);

  /// Ecart entre deux cartes d'un carrousel.
  static const double cardGap = AppBreakpoints.gridGap;

  /// Ecart vertical entre deux sections.
  static const double sectionGap = AppSpacing.l;

  final AppBreakpoints breakpoints;

  const HomeLayoutMetrics._(this.breakpoints);

  factory HomeLayoutMetrics.of(double width) =>
      HomeLayoutMetrics._(AppBreakpoints.of(width));

  /// Padding horizontal du contenu (en-tetes, bandeaux, debut des
  /// carrousels). Le centrage grand ecran est assure par `AppContentWidth`.
  double get horizontalPadding {
    if (breakpoints.isWide || breakpoints.isDesktop) return AppSpacing.xl;
    if (breakpoints.isTablet) return AppSpacing.l;
    return AppSpacing.m;
  }

  /// Largeur d'une carte de carrousel : environ 2,6 cartes visibles sur un
  /// telephone, plus grandes et plus nombreuses au-dela
  /// ([AppBreakpoints.carouselCardWidth]).
  double get cardWidth => breakpoints.carouselCardWidth;

  /// Cover au ratio de [MangaCard.coverAspect] (2:3).
  double get coverHeight => MangaCard.coverHeightFor(cardWidth);

  /// Hauteur totale d'une carte (cover + bloc texte a la taille de texte
  /// de l'utilisateur).
  double cardHeightFor(TextScaler textScaler) =>
      coverHeight + cardTextBlockHeightFor(textScaler);

  /// Colonnes de la grille « Tout voir ».
  int get gridColumns => breakpoints.gridColumns;

  /// Ratio largeur/hauteur des cellules de la grille, calcule pour que la
  /// cover garde son 2:3 quelle que soit la largeur de colonne, et que le
  /// bloc texte suive la taille de texte de l'utilisateur.
  double gridAspectRatio(
    double contentWidth, {
    required TextScaler textScaler,
    double spacing = cardGap,
  }) {
    final cellWidth = _gridCellWidth(contentWidth, spacing);
    if (cellWidth <= 0) return 0.62;
    return cellWidth /
        (gridCoverHeight(contentWidth, spacing: spacing) +
            cardTextBlockHeightFor(textScaler));
  }

  /// Hauteur de cover d'une cellule de grille (ratio 2:3).
  double gridCoverHeight(double contentWidth, {double spacing = cardGap}) =>
      MangaCard.coverHeightFor(_gridCellWidth(contentWidth, spacing));

  double _gridCellWidth(double contentWidth, double spacing) =>
      MangaCard.gridCellWidth(
        contentWidth,
        columns: gridColumns,
        spacing: spacing,
      );
}
