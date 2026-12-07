import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mangatracker/core/components/app_chip.dart';
import 'package:mangatracker/core/components/refreshable_manga_image.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';
import 'package:mangatracker/features/stats/helpers/reading_history_grouping.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Ligne de l'historique complet : couverture, titre, « Chapitre N »
/// (+ hors-série), heure de lecture. Toucher → fiche du titre.
class ReadingHistoryTile extends StatelessWidget {
  final ReadingHistoryItemDto item;
  final VoidCallback? onTap;

  static const double _coverWidth = AppSpacing.xl + AppSpacing.s;
  static const double _coverHeight = AppSpacing.jumbo + AppSpacing.s;

  const ReadingHistoryTile({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.Hm(locale).format(item.readAt.toLocal());
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: AppRadius.circularXxxl,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s + AppSpacing.xs),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: AppRadius.circularMd,
                child: RefreshableMangaImage(
                  muId: '${item.muId}',
                  originalUrl: item.coverUrl,
                  width: _coverWidth,
                  height: _coverHeight,
                ),
              ),
              const SizedBox(width: AppSpacing.s + AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.mangaTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.s,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${l10n.chapter} ${item.chapterLabel}',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.dsText2(brightness),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (item.isBonus) AppChip(label: l10n.statsBonusTag),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Text(
                time,
                style: text.labelSmall?.copyWith(
                  color: AppColors.dsText3(brightness),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// En-tête de jour : « Aujourd'hui », « Hier » ou la date complète, et le
/// nombre de chapitres lus ce jour-là (parmi ceux chargés).
class ReadingHistoryDayLabel extends StatelessWidget {
  final ReadingHistoryDayHeader header;

  const ReadingHistoryDayLabel({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final label = switch (header.daysAgo) {
      0 => l10n.inboxGroupToday,
      1 => l10n.inboxGroupYesterday,
      _ => DateFormat.yMMMMEEEEd(locale).format(header.day),
    };
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.m,
        AppSpacing.xs,
        AppSpacing.s,
      ),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Text(l10n.chaptersCount(header.count), style: style),
          ],
        ),
      ),
    );
  }
}
