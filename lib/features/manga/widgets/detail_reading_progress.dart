import 'package:flutter/material.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// « Où j'en suis » d'un coup d'œil, en tête de la fiche d'un titre en
/// bibliothèque : « Chap. 120 / 150 », une barre, et le chapitre que
/// « Lire en ligne » ouvrira (« Prochain : 121 »).
///
/// [readChapters] = dernier chapitre TERMINÉ (sémantique de
/// `ChapterCommitPolicy`) ; le prochain est donc `readChapters + 1`.
/// Total inconnu (0) → « 120 chapitres lus », sans barre. Tout lu → « À
/// jour » à la place du prochain chapitre.
class DetailReadingProgress extends StatelessWidget {
  final int readChapters;
  final int totalChapters;

  /// Largeur sous laquelle le prochain chapitre passe sous le compteur
  /// (320 dp, texte agrandi, langues longues).
  static const double stackBelowWidth = 360;

  const DetailReadingProgress({
    super.key,
    required this.readChapters,
    required this.totalChapters,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final read = readChapters < 0 ? 0 : readChapters;
    final total = totalChapters < 0 ? 0 : totalChapters;
    final knownTotal = total > 0;
    final caughtUp = knownTotal && read >= total;
    final count = knownTotal && read > 0
        ? l10n.detailProgressCount(read, total)
        : l10n.detailProgressReadCount(read);

    final counter = Text(
      count,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
    );
    final next = _NextPill(
      label: caughtUp
          ? l10n.statusCaughtUp
          : l10n.detailProgressNext(read + 1),
      icon: caughtUp ? Icons.check_circle_outline : Icons.arrow_forward,
    );

    return Semantics(
      container: true,
      label: knownTotal ? l10n.libraryProgressLabel(read, total) : count,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Container(
          padding: AppSpacing.paddingAllM,
          decoration: BoxDecoration(
            color: brightness == Brightness.dark
                ? AppColors.dsSurfaceDark
                : scheme.surface,
            borderRadius: AppRadius.circularXxxl,
            border: Border.all(color: AppColors.dsHairline(brightness)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final icon = Icon(Icons.auto_stories_outlined,
                      color: scheme.primary);
                  if (constraints.maxWidth < stackBelowWidth) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          icon,
                          const SizedBox(width: AppSpacing.s),
                          Expanded(child: counter),
                        ]),
                        const SizedBox(height: AppSpacing.s),
                        next,
                      ],
                    );
                  }
                  return Row(children: [
                    icon,
                    const SizedBox(width: AppSpacing.s),
                    Expanded(child: counter),
                    const SizedBox(width: AppSpacing.s),
                    Flexible(child: next),
                  ]);
                },
              ),
              if (knownTotal) ...[
                const SizedBox(height: AppSpacing.s),
                ClipRRect(
                  borderRadius: AppRadius.circularFull,
                  child: LinearProgressIndicator(
                    value: (read / total).clamp(0.0, 1.0).toDouble(),
                    minHeight: 6,
                    backgroundColor: AppColors.dsBgInset(brightness),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastille « Prochain : 121 » / « À jour ».
class _NextPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _NextPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s + AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadius.circularFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onPrimaryContainer),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
