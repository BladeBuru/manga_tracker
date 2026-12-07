import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';

/// Élément de la liste aplatie de l'historique : un en-tête de jour ou une
/// ligne. Aplatie pour un seul `ListView.builder` (défilement infini).
sealed class ReadingHistoryEntry {
  const ReadingHistoryEntry();
}

class ReadingHistoryDayHeader extends ReadingHistoryEntry {
  /// Jour LOCAL (minuit), pour le libellé.
  final DateTime day;

  /// 0 = aujourd'hui, 1 = hier, sinon plus ancien.
  final int daysAgo;
  final int count;

  const ReadingHistoryDayHeader({
    required this.day,
    required this.daysAgo,
    required this.count,
  });
}

class ReadingHistoryItemEntry extends ReadingHistoryEntry {
  final ReadingHistoryItemDto item;
  const ReadingHistoryItemEntry(this.item);
}

/// Regroupement par jour calendaire local. Pur, testé seul.
class ReadingHistoryGrouping {
  const ReadingHistoryGrouping._();

  static DateTime dayOf(DateTime readAt) {
    final local = readAt.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Écart en jours calendaires (insensible au changement d'heure).
  static int daysBetween(DateTime day, DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final d = DateTime.utc(day.year, day.month, day.day);
    return today.difference(d).inDays;
  }

  /// Ordre du serveur conservé (plus récentes d'abord) ; un en-tête à chaque
  /// changement de jour, avec le nombre de chapitres de ce jour.
  static List<ReadingHistoryEntry> flatten(
    List<ReadingHistoryItemDto> items,
    DateTime now,
  ) {
    final counts = <DateTime, int>{};
    for (final i in items) {
      final day = dayOf(i.readAt);
      counts[day] = (counts[day] ?? 0) + 1;
    }
    final entries = <ReadingHistoryEntry>[];
    DateTime? current;
    for (final i in items) {
      final day = dayOf(i.readAt);
      if (day != current) {
        entries.add(
          ReadingHistoryDayHeader(
            day: day,
            daysAgo: daysBetween(day, now),
            count: counts[day]!,
          ),
        );
        current = day;
      }
      entries.add(ReadingHistoryItemEntry(i));
    }
    return entries;
  }
}
