/// Une barre de graphique : la date qui sert au libellé, la valeur.
class StatsBar {
  final DateTime date;
  final int value;
  const StatsBar(this.date, this.value);
}

/// Préparation des données des graphiques de `/stats`. Pur, testé seul.
class StatsChartData {
  const StatsChartData._();

  /// Les 12 derniers mois (le courant en dernier), mois vides compris :
  /// un graphe qui saute les trous fausse la lecture temporelle.
  static List<StatsBar> lastTwelveMonths(
    Map<String, int> perMonth,
    DateTime now,
  ) {
    return [
      for (int i = 11; i >= 0; i--)
        () {
          final month = DateTime(now.year, now.month - i);
          final key =
              '${month.year.toString().padLeft(4, '0')}-'
              '${month.month.toString().padLeft(2, '0')}';
          return StatsBar(month, perMonth[key] ?? 0);
        }(),
    ];
  }

  /// Lundi → dimanche (l'API indexe 0 = lundi). Une liste incomplète est
  /// complétée par des zéros, une liste trop longue tronquée.
  static List<StatsBar> weekdays(List<int> byWeekday) {
    // 2024-01-01 est un lundi : seule la date sert, au libellé du jour.
    return [
      for (int i = 0; i < 7; i++)
        StatsBar(
          DateTime(2024, 1, 1 + i),
          i < byWeekday.length ? byWeekday[i] : 0,
        ),
    ];
  }
}
