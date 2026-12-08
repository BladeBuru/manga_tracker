import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mangatracker/core/components/refreshable_manga_image.dart';
import 'package:mangatracker/core/router/route_extras.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/profile/widgets/profile_edit_sections.dart';
import 'package:mangatracker/features/stats/dto/stats_activity.dto.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// « Séries les plus lues » : rang, couverture, titre, chapitres lus.
/// Masquée quand le journal est vide (rien à classer).
class StatsTopSeriesSection extends StatelessWidget {
  final List<TopSeriesDto> series;

  const StatsTopSeriesSection({super.key, required this.series});

  @override
  Widget build(BuildContext context) {
    if (series.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    return ProfileEditSection(
      label: l10n.statsTopSeriesTitle,
      children: [
        for (int i = 0; i < series.length; i++) ...[
          _SeriesRow(rank: i + 1, series: series[i]),
          if (i < series.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.m),
              child: Container(
                height: 1,
                color: AppColors.dsHairline(brightness),
              ),
            ),
        ],
      ],
    );
  }
}

class _SeriesRow extends StatelessWidget {
  final int rank;
  final TopSeriesDto series;

  const _SeriesRow({required this.rank, required this.series});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap:
          series.muId > 0
              ? () => context.push(
                '/manga/${series.muId}',
                extra: MangaDetailExtras(title: series.title),
              )
              : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s + AppSpacing.xs / 2,
        ),
        child: Row(
          children: [
            SizedBox(
              width: AppSpacing.l,
              child: Text(
                '$rank',
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            ClipRRect(
              borderRadius: AppRadius.circularSm,
              child: RefreshableMangaImage(
                muId: '${series.muId}',
                originalUrl: series.coverUrl,
                width: AppSpacing.l + AppSpacing.s,
                height: AppSpacing.xl + AppSpacing.s + AppSpacing.xs,
              ),
            ),
            const SizedBox(width: AppSpacing.s + AppSpacing.xs),
            Expanded(
              child: Text(
                series.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Text(
              l10n.chaptersCount(series.chaptersRead),
              style: text.bodySmall?.copyWith(
                color: AppColors.dsText2(brightness),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
