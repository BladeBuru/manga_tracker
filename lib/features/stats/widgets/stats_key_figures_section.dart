import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mangatracker/core/components/pastel_tile.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/stats/dto/stats_activity.dto.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// « En un coup d'œil » : quatre chiffres clés du journal de lecture
/// (7 jours, mois en cours, série de jours, régularité). 2 colonnes, 1 sous
/// 300 px de large (petit écran + grand texte).
class StatsKeyFiguresSection extends StatelessWidget {
  final ReadingActivityDto activity;

  const StatsKeyFiguresSection({super.key, required this.activity});

  static const double _singleColumnBelow = 300;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final average = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(activity.averagePerActiveDay);
    final tiles = [
      _KeyFigure(
        icon: Icons.local_fire_department_outlined,
        color: PastelTileColor.red,
        value: l10n.chaptersCount(activity.chaptersLast7Days),
        label: l10n.statsLast7Days,
      ),
      _KeyFigure(
        icon: Icons.calendar_month_outlined,
        color: PastelTileColor.blue,
        value: l10n.chaptersCount(activity.chaptersThisMonth),
        label: l10n.statsThisMonth,
        detail: l10n.statsPreviousMonthCompare(activity.chaptersPreviousMonth),
      ),
      _KeyFigure(
        icon: Icons.bolt_outlined,
        color: PastelTileColor.yellow,
        value: l10n.statsDaysCount(activity.currentStreakDays),
        label: l10n.statsCurrentStreak,
        detail: l10n.statsLongestStreak(activity.longestStreakDays),
      ),
      _KeyFigure(
        icon: Icons.event_available_outlined,
        color: PastelTileColor.green,
        value: l10n.statsDaysCount(activity.activeDaysLast30),
        label: l10n.statsActiveDays,
        detail: l10n.statsAveragePerDay(average),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.s,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l10n.statsKeyFiguresTitle.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < _singleColumnBelow ? 1 : 2;
            final width =
                (constraints.maxWidth - AppSpacing.s * (columns - 1)) / columns;
            return Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                for (final t in tiles) SizedBox(width: width, child: t),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _KeyFigure extends StatelessWidget {
  final IconData icon;
  final PastelTileColor color;
  final String value;
  final String label;
  final String? detail;

  const _KeyFigure({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s + AppSpacing.xs),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: AppRadius.circularXxxl,
        border: Border.all(color: AppColors.dsHairline(brightness)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PastelTile(icon: icon, color: color, size: 28, iconSize: 16),
          const SizedBox(height: AppSpacing.s),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(
              color: AppColors.dsText2(brightness),
            ),
          ),
          if (detail != null)
            Text(
              detail!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(
                color: AppColors.dsText3(brightness),
              ),
            ),
        ],
      ),
    );
  }
}
