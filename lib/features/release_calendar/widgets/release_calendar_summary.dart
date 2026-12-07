import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';
import 'package:mangatracker/features/release_calendar/helpers/release_calendar_grouping.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Avertissement en tête : ces dates sont des estimations.
class ReleaseCalendarDisclaimer extends StatelessWidget {
  const ReleaseCalendarDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s + AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: AppRadius.circularXxxl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: AppSpacing.m + 2,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.releaseCalendarDisclaimer,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// En-tête de jour : « Aujourd'hui », « Demain » ou la date complète.
class ReleaseCalendarDayLabel extends StatelessWidget {
  final ReleaseCalendarDayHeader header;

  const ReleaseCalendarDayLabel({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final label = switch (header.daysAhead) {
      0 => l10n.inboxGroupToday,
      1 => l10n.releaseCalendarTomorrow,
      _ => DateFormat.yMMMMEEEEd(locale).format(header.day),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.m,
        AppSpacing.xs,
        AppSpacing.s,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

/// Bas de page : les séries de la bibliothèque sans date dans l'horizon,
/// par motif (plus tard, irrégulières, en pause, peu de données, terminées).
class ReleaseCalendarNotPredicted extends StatelessWidget {
  final ReleaseCalendarSummaryDto summary;

  const ReleaseCalendarNotPredicted({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    if (summary.notPredicted == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final text = Theme.of(context).textTheme;
    final lines = [
      if (summary.beyondHorizon > 0)
        l10n.releaseCalendarBeyond(summary.beyondHorizon),
      if (summary.irregular > 0)
        l10n.releaseCalendarIrregular(summary.irregular),
      if (summary.hiatus > 0) l10n.releaseCalendarHiatus(summary.hiatus),
      if (summary.insufficientData > 0)
        l10n.releaseCalendarInsufficient(summary.insufficientData),
      if (summary.completed > 0)
        l10n.releaseCalendarCompleted(summary.completed),
    ];
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.m),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: AppRadius.circularXxxl,
        border: Border.all(color: AppColors.dsHairline(brightness)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.releaseCalendarNotPredictedTitle,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                line,
                style: text.bodySmall?.copyWith(
                  color: AppColors.dsText2(brightness),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
