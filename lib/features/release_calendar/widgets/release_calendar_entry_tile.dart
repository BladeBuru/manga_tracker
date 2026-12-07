import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mangatracker/core/components/app_chip.dart';
import 'package:mangatracker/core/components/refreshable_manga_image.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Une sortie estimée : couverture, titre, chapitre attendu, pastilles
/// « Estimé » + confiance (+ retard), rythme détecté. Toucher → fiche.
class ReleaseCalendarEntryTile extends StatelessWidget {
  final ReleaseCalendarEntryDto entry;
  final VoidCallback? onTap;

  const ReleaseCalendarEntryTile({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: AppRadius.circularXxxl,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s + AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: AppRadius.circularMd,
                child: RefreshableMangaImage(
                  muId: '${entry.muId}',
                  originalUrl: entry.coverUrl,
                  width: AppSpacing.xl + AppSpacing.m,
                  height: AppSpacing.jumbo + AppSpacing.l,
                ),
              ),
              const SizedBox(width: AppSpacing.s + AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.releaseCalendarNextChapter('${entry.nextChapter}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.dsText2(brightness),
                      ),
                    ),
                    Text(
                      _rhythmLabel(context, l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(
                        color: AppColors.dsText3(brightness),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    _Badges(entry: entry),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _rhythmLabel(BuildContext context, AppLocalizations l10n) {
    final weekday = entry.weekday;
    if (weekday != null && entry.intervalDays == 7) {
      final locale = Localizations.localeOf(context).toString();
      // 2024-01-01 est un lundi : jour ISO 1 → 1er janvier.
      final name = DateFormat.EEEE(locale).format(DateTime(2024, 1, weekday));
      return l10n.releaseCalendarRhythmWeekday(name);
    }
    return l10n.releaseCalendarRhythmEvery(entry.intervalDays);
  }
}

class _Badges extends StatelessWidget {
  final ReleaseCalendarEntryDto entry;

  const _Badges({required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final (confidenceLabel, confidenceIcon) = switch (entry.confidence) {
      ReleaseConfidence.high => (
        l10n.releaseCalendarConfidenceHigh,
        Icons.signal_cellular_alt,
      ),
      ReleaseConfidence.medium => (
        l10n.releaseCalendarConfidenceMedium,
        Icons.signal_cellular_alt_2_bar,
      ),
      ReleaseConfidence.low => (
        l10n.releaseCalendarConfidenceLow,
        Icons.signal_cellular_alt_1_bar,
      ),
    };
    return Wrap(
      spacing: AppSpacing.xs + 2,
      runSpacing: AppSpacing.xs + 2,
      children: [
        AppChip.outlined(
          label: l10n.releaseCalendarEstimated,
          icon: Icons.auto_graph_outlined,
        ),
        AppChip(label: confidenceLabel, icon: confidenceIcon),
        if (entry.isLate)
          AppChip(
            label: l10n.releaseCalendarLate,
            icon: Icons.schedule_outlined,
            backgroundColor: scheme.errorContainer,
            foregroundColor: scheme.onErrorContainer,
          ),
      ],
    );
  }
}
