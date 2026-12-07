import 'package:flutter/material.dart';
import 'package:mangatracker/core/components/app_chip.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/profile/widgets/profile_edit_sections.dart';
import 'package:mangatracker/features/stats/dto/user_stats.dto.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

// ╔═══════════════════════════════════════════════════════════════════════╗
// ║  StatsGenresSection — « Genres préférés ».                            ║
// ║  Avec les décomptes (`genreCounts`, nombre de titres de la            ║
// ║  bibliothèque par genre) : barres horizontales proportionnelles.      ║
// ║  Sans décompte (ancienne API) : chips `topGenres` comme avant.        ║
// ╚═══════════════════════════════════════════════════════════════════════╝

/// Section "Genres préférés" — barres si décomptes connus, sinon chips.
class StatsGenresSection extends StatelessWidget {
  final List<String> topGenres;
  final List<GenreCountDto> genreCounts;

  /// Nombre de genres affichés en barres.
  static const int _maxBars = 6;

  const StatsGenresSection({
    super.key,
    required this.topGenres,
    this.genreCounts = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final counted =
        genreCounts.where((g) => g.count > 0).toList()
          ..sort((a, b) => b.count.compareTo(a.count));
    final bars = counted.take(_maxBars).toList();

    final Widget content;
    if (bars.isNotEmpty) {
      final max = bars.first.count;
      content = Column(
        children: [for (final g in bars) _GenreBar(genre: g, maxCount: max)],
      );
    } else if (topGenres.isNotEmpty) {
      content = Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [for (final genre in topGenres) AppChip(label: genre)],
      );
    } else {
      content = Text(
        l10n.statsTopGenresEmpty,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.dsText2(brightness)),
      );
    }
    return ProfileEditSection(
      label: l10n.statsSectionGenres,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.s + AppSpacing.xs,
          ),
          child: content,
        ),
      ],
    );
  }
}

/// Genre, nombre de titres, barre proportionnelle au genre le plus présent.
class _GenreBar extends StatelessWidget {
  final GenreCountDto genre;
  final int maxCount;

  const _GenreBar({required this.genre, required this.maxCount});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  genre.genre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Text(
                '${genre.count}',
                style: text.bodySmall?.copyWith(
                  color: AppColors.dsText2(brightness),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.circularFull,
            child: LinearProgressIndicator(
              value: maxCount == 0 ? 0 : genre.count / maxCount,
              minHeight: AppSpacing.s - 2,
              color: scheme.primary,
              backgroundColor: AppColors.dsBgInset(brightness),
            ),
          ),
        ],
      ),
    );
  }
}
