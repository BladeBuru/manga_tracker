import 'package:flutter/material.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/core/theme/app_typography.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Bas de la cover en mode `compactLibrary` (refonte « aniverse », 2026-12) :
/// dégradé sombre, compteur `lus / total` (ou « Terminé ») et fine barre de
/// progression collée au bord bas de la jaquette.
///
/// Avant, la barre était sous la cover : elle prenait une ligne du bloc
/// texte et séparait le titre de son image.
class MangaCardProgressOverlay extends StatelessWidget {
  final num? readChapter;
  final num lastChapter;

  /// Épaisseur de la barre de progression.
  static const double barHeight = 3;

  const MangaCardProgressOverlay({
    super.key,
    required this.readChapter,
    required this.lastChapter,
  });

  @override
  Widget build(BuildContext context) {
    final read = readChapter ?? 0;
    final isFinished = read >= lastChapter && lastChapter > 0;
    final ratio =
        lastChapter > 0 ? (read / lastChapter).clamp(0.0, 1.0).toDouble() : 0.0;
    final style = AppTypography.tabular(
      Theme.of(context).textTheme.labelSmall,
    ).copyWith(color: AppColors.onCover, fontWeight: FontWeight.w700);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, AppColors.coverScrim],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s,
                AppSpacing.m,
                AppSpacing.s,
                AppSpacing.xs + 2,
              ),
              // Compteur réduit plutôt que débordant : « 1024 / 1100 » ne
              // tenait pas dans une colonne de 320 dp avec un texte agrandi.
              child: Row(
                children: [
                  if (isFinished) ...[
                    Icon(
                      Icons.check_circle_outline,
                      color: AppColors.onCover,
                      size: style.fontSize,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)?.completed ?? 'Terminé',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                  ] else
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '$read / $lastChapter',
                          maxLines: 1,
                          style: style,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (lastChapter > 0) _ProgressLine(ratio: ratio),
          ],
        ),
      ),
    );
  }
}

/// Barre fine au ras du bord bas de la jaquette. `LinearProgressIndicator`
/// pour garder la valeur annoncée aux lecteurs d'écran.
class _ProgressLine extends StatelessWidget {
  final double ratio;

  const _ProgressLine({required this.ratio});

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: ratio,
      minHeight: MangaCardProgressOverlay.barHeight,
      backgroundColor: AppColors.onCoverHairline,
      color: Theme.of(context).colorScheme.primary,
    );
  }
}
