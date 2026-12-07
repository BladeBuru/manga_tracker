import 'package:flutter/material.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/profile/widgets/profile_edit_sections.dart';
import 'package:mangatracker/features/stats/helpers/stats_chart_data.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Section titrée avec un petit graphe en barres pur Flutter (même dessin
/// que « Activité de lecture ») : compteur au-dessus, libellé dessous.
/// Sans aucune valeur, un message remplace le graphe.
class StatsBarChartSection extends StatelessWidget {
  final String title;
  final List<StatsBar> bars;
  final String Function(DateTime date) labelOf;

  /// Barre mise en avant (mois courant, jour favori…) ; `null` = aucune.
  final int? highlightIndex;

  const StatsBarChartSection({
    super.key,
    required this.title,
    required this.bars,
    required this.labelOf,
    this.highlightIndex,
  });

  static const double _barMaxHeight = 72;
  static const double _countFontSize = 10;
  static const double _labelFontSize = 9;

  static double _chartHeight(TextScaler scaler) {
    final labels =
        (scaler.scale(_countFontSize) + scaler.scale(_labelFontSize)) * 1.4;
    return _barMaxHeight + labels + AppSpacing.s + AppSpacing.xs;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final maxValue = bars.fold<int>(0, (m, b) => b.value > m ? b.value : m);
    return ProfileEditSection(
      label: title,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child:
              maxValue == 0
                  ? Text(
                    l10n.statsNoHistory,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.dsText2(brightness),
                    ),
                  )
                  : SizedBox(
                    height: _chartHeight(MediaQuery.textScalerOf(context)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < bars.length; i++) ...[
                          Expanded(
                            child: _Bar(
                              value: bars[i].value,
                              maxValue: maxValue,
                              label: labelOf(bars[i].date),
                              color:
                                  i == highlightIndex
                                      ? scheme.tertiary
                                      : scheme.primary,
                            ),
                          ),
                          if (i < bars.length - 1)
                            const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final int value;
  final int maxValue;
  final String label;
  final Color color;

  const _Bar({
    required this.value,
    required this.maxValue,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final height = value / maxValue * StatsBarChartSection._barMaxHeight;
    return Semantics(
      label: '$label : $value',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (value > 0)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                maxLines: 1,
                style: TextStyle(
                  fontSize: StatsBarChartSection._countFontSize,
                  fontWeight: FontWeight.w700,
                  color: AppColors.dsText2(brightness),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          const SizedBox(height: 2),
          Container(
            height: value > 0 && height < 3 ? 3 : height,
            decoration: BoxDecoration(
              color: value > 0 ? color : AppColors.dsBgInset(brightness),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: StatsBarChartSection._labelFontSize,
                color: AppColors.dsText3(brightness),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
