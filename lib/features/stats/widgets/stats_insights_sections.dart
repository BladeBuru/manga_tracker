import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mangatracker/features/stats/dto/user_stats.dto.dart';
import 'package:mangatracker/features/stats/helpers/stats_chart_data.dart';
import 'package:mangatracker/features/stats/widgets/stats_bar_chart_section.dart';
import 'package:mangatracker/features/stats/widgets/stats_top_series_section.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Sections ajoutées en 2026-12 sous l'historique : activité sur 12 mois,
/// jours de lecture préférés, séries les plus lues. Chacune suivie de son
/// espacement ; la série la plus lue disparaît quand le journal est vide.
class StatsInsightsSections extends StatelessWidget {
  final UserStatsDto stats;

  static const double _gap = 22;

  const StatsInsightsSections({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final months = StatsChartData.lastTwelveMonths(
      stats.chaptersPerMonth,
      DateTime.now(),
    );
    final weekdays = StatsChartData.weekdays(stats.chaptersByWeekday);
    final monthFmt = DateFormat.MMM(locale);
    final dayFmt = DateFormat.E(locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatsBarChartSection(
          title: l10n.statsMonthlyTitle,
          bars: months,
          labelOf: monthFmt.format,
          highlightIndex: months.length - 1,
        ),
        const SizedBox(height: _gap),
        StatsBarChartSection(
          title: l10n.statsWeekdayTitle,
          bars: weekdays,
          labelOf: dayFmt.format,
          highlightIndex: _favouriteDay(weekdays),
        ),
        const SizedBox(height: _gap),
        if (stats.topSeries.isNotEmpty) ...[
          StatsTopSeriesSection(series: stats.topSeries),
          const SizedBox(height: _gap),
        ],
      ],
    );
  }

  static int? _favouriteDay(List<StatsBar> days) {
    int? best;
    for (int i = 0; i < days.length; i++) {
      if (days[i].value > 0 &&
          (best == null || days[i].value > days[best].value)) {
        best = i;
      }
    }
    return best;
  }
}
