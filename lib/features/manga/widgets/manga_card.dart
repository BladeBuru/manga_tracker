import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:html/parser.dart';
import 'package:mangatracker/core/components/hover_feedback.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/manga/widgets/manga_card_cover.dart';
import 'package:mangatracker/features/manga/widgets/manga_card_meta.dart';
import 'package:mangatracker/features/manga/widgets/manga_card_open.dart';

/// Carte d'un titre : jaquette + titre + ligne d'informations.
///
/// Refonte « aniverse » (2026-12) : jaquette au ratio 2:3 aux coins
/// `AppRadius.cover`, sans ombre ; titre dans la police du thème
/// (`titleSmall`, il n'est plus réécrit en 12-14 px à la main) ; une seule
/// ligne d'informations discrète ; la progression de la bibliothèque est
/// posée en bas de jaquette. Survol (souris) : la jaquette zoome ; appui
/// (doigt) : la carte s'enfonce légèrement.
class MangaCard extends StatelessWidget {
  final String mangaTitle;
  final String muId;

  /// Historiquement nommé « auteur » : porte l'**année** de parution.
  final String mangaAuthor;
  final String? mediumImgPath;
  final String? rating;
  final num? lastChapter;
  final num? readChapter;
  final bool showDownloadedOnly;

  /// Mode « compact bibliothèque » : progression `lus / total` posée en bas
  /// de la jaquette, pas d'année ni de note — focus sur la jaquette et le
  /// titre. `false` (défaut) pour l'accueil, les recos, le détail.
  final bool compactLibrary;

  /// Geste d'appui long optionnel (rejet « pas intéressé / déjà vu » sur les
  /// écrans de recommandations). `null` partout ailleurs.
  final VoidCallback? onLongPress;

  /// Pastille posée en haut à gauche de la jaquette (type d'œuvre).
  final String? badgeLabel;

  /// Le titre est déjà dans la bibliothèque : pastille-icône en haut à
  /// **droite** (jamais en collision avec [badgeLabel]). L'information n'est
  /// pas portée par la seule couleur : icône + annonce traduite.
  final bool inLibrary;

  /// Hauteur de la jaquette. [defaultCoverHeight] par défaut (carte de 120
  /// de large) ; les grilles la dérivent de la largeur de colonne
  /// ([coverHeightFor]) pour garder le ratio quelle que soit la largeur.
  final double coverHeight;

  /// Ratio hauteur / largeur des jaquettes (2:3, celui des couvertures de
  /// manga et d'aniverse ; c'était 3:4 avant la refonte, qui rognait le
  /// haut et le bas des couvertures).
  static const double coverAspect = 3 / 2;

  /// Hauteur de jaquette d'une carte de 120 de large.
  static const double defaultCoverHeight = 180;

  /// Bloc texte sous la jaquette à la taille de texte 1 : écart (8) + titre
  /// sur deux lignes (2 × 14 × 1,25 = 35) + écart (4) + ligne
  /// d'informations (11 × 1,3 ≈ 14,3) = 61,3.
  static const double textBlockHeight = 62;

  /// Bloc texte en mode [compactLibrary] : écart (8) + titre sur deux
  /// lignes (35) — la progression est sur la jaquette.
  static const double compactTextBlockHeight = 44;

  /// Plus petite police du bloc texte (ligne d'informations, `labelSmall`).
  static const double _smallestFontSize = 11;

  /// Interligne du titre de carte.
  static const double _titleHeight = 1.25;

  /// Jaquette au ratio 2:3 pour une carte de largeur [width].
  static double coverHeightFor(double width) =>
      (math.max(0.0, width) * coverAspect).roundToDouble();

  /// Largeur d'une colonne d'une grille de [columns] colonnes.
  static double gridCellWidth(
    double contentWidth, {
    required int columns,
    required double spacing,
  }) => math.max(0.0, (contentWidth - spacing * (columns - 1)) / columns);

  /// Bloc texte agrandi avec la taille de texte de l'utilisateur : sans ça,
  /// à 130 % la deuxième ligne du titre recouvre la ligne d'informations,
  /// ou déborde sur la rangée suivante d'une grille.
  ///
  /// Le facteur est mesuré sur la plus petite police du bloc : la mise à
  /// l'échelle non linéaire (Android 14+) agrandit davantage les petites
  /// polices, `scale(62)` sous-estimerait.
  static double textBlockHeightFor(
    TextScaler textScaler, {
    bool compactLibrary = false,
  }) {
    final base = compactLibrary ? compactTextBlockHeight : textBlockHeight;
    final factor = textScaler.scale(_smallestFontSize) / _smallestFontSize;
    return (base * factor).ceilToDouble();
  }

  const MangaCard({
    super.key,
    required this.mangaTitle,
    required this.muId,
    required this.mangaAuthor,
    this.mediumImgPath,
    this.rating,
    this.lastChapter,
    this.readChapter,
    this.showDownloadedOnly = false,
    this.compactLibrary = false,
    this.onLongPress,
    this.badgeLabel,
    this.inLibrary = false,
    this.coverHeight = defaultCoverHeight,
  });

  /// Année exploitable (≠ "0", "0.0", vide) — l'API renvoie 0 pour les
  /// titres pas encore détaillés.
  String? get _year {
    final y = mangaAuthor.trim();
    return y.isEmpty || y == '0' || y == '0.0' || y == 'null' ? null : y;
  }

  /// Note exploitable (≠ N/A, ≠ 0).
  String? get _rating {
    final r = rating;
    if (r == null || r.isEmpty || r == 'N/A' || r == '0' || r == '0.0') {
      return null;
    }
    return r;
  }

  @override
  Widget build(BuildContext context) {
    // Souris : curseur « main » + jaquette qui zoome. Doigt : enfoncement.
    return HoverFeedback(
      child: PressScale(
        child: GestureDetector(
          onLongPress: onLongPress,
          onTap:
              () => openMangaCard(
                context,
                muId: muId,
                mangaTitle: mangaTitle,
                mediumImgPath: mediumImgPath,
                readChapter: readChapter,
                showDownloadedOnly: showDownloadedOnly,
              ),
          child: _content(context),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final showProgress = compactLibrary && lastChapter != null;
    final showMeta =
        !compactLibrary &&
        MangaCardMeta.hasContent(
          year: _year,
          rating: _rating,
          lastChapter: lastChapter,
        );
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MangaCardCover(
            muId: muId,
            mediumImgPath: mediumImgPath,
            height: coverHeight,
            badgeLabel: badgeLabel,
            inLibrary: inLibrary,
            progressRead: showProgress ? readChapter : null,
            progressTotal: showProgress ? lastChapter : null,
          ),
          const SizedBox(height: AppSpacing.s),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      parseFragment(mangaTitle).text!,
                      style: Theme.of(
                        context,
                      ).textTheme.titleSmall?.copyWith(height: _titleHeight),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  if (showMeta) ...[
                    const SizedBox(height: AppSpacing.xs),
                    MangaCardMeta(
                      year: _year,
                      rating: _rating,
                      readChapter: readChapter,
                      lastChapter: lastChapter,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
