import 'package:flutter/material.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/core/theme/app_typography.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Ligne d'informations sous le titre d'une [MangaCard] (refonte
/// « aniverse », 2026-12) : une seule ligne discrète, comme « Épisode 11 ·
/// il y a 20 heures » chez aniverse — à gauche la progression (ou l'année),
/// à droite la note.
///
/// Remplace l'ancienne pastille orange de 9 px + la ligne année / note de
/// 9-10 px : deux lignes minuscules, dans une autre police que le titre.
class MangaCardMeta extends StatelessWidget {
  final String? year;
  final String? rating;
  final num? readChapter;
  final num? lastChapter;

  const MangaCardMeta({
    super.key,
    this.year,
    this.rating,
    this.readChapter,
    this.lastChapter,
  });

  /// Une ligne est-elle à afficher ?
  static bool hasContent({String? year, String? rating, num? lastChapter}) =>
      lastChapter != null || year != null || rating != null;

  String? _leading(BuildContext context) {
    final total = lastChapter;
    if (total == null) return year;
    final count =
        AppLocalizations.of(context)?.chaptersCount(total) ??
        '$total chapitres';
    return readChapter != null ? '$readChapter / $count' : count;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = AppTypography.tabular(
      theme.textTheme.labelSmall,
    ).copyWith(color: theme.colorScheme.onSurfaceVariant);
    final leading = _leading(context);
    return Row(
      children: [
        Expanded(
          child:
              leading == null
                  ? const SizedBox.shrink()
                  : Text(
                    leading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
        ),
        if (rating != null) ...[
          const SizedBox(width: AppSpacing.xs),
          Icon(
            Icons.star_rounded,
            color: theme.colorScheme.primary,
            size: style.fontSize! + 2,
          ),
          const SizedBox(width: 2),
          Text(rating!, maxLines: 1, style: style),
        ],
      ],
    );
  }
}
