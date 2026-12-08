import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';

/// Élément de la liste aplatie du calendrier : un jour ou une sortie.
sealed class ReleaseCalendarListEntry {
  const ReleaseCalendarListEntry();
}

class ReleaseCalendarDayHeader extends ReleaseCalendarListEntry {
  final DateTime day;

  /// 0 = aujourd'hui, 1 = demain ; négatif = date passée (cache ancien).
  final int daysAhead;

  const ReleaseCalendarDayHeader({required this.day, required this.daysAhead});
}

class ReleaseCalendarItem extends ReleaseCalendarListEntry {
  final ReleaseCalendarEntryDto entry;
  const ReleaseCalendarItem(this.entry);
}

/// Regroupement par date estimée. Pur, testé seul.
class ReleaseCalendarGrouping {
  const ReleaseCalendarGrouping._();

  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(
        to.year,
        to.month,
        to.day,
      ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Tri par date estimée puis confiance (élevée d'abord) puis titre ; un
  /// en-tête par jour. Un calendrier en cache peut contenir des jours déjà
  /// passés : ils restent, en tête, signalés par `daysAhead < 0`.
  static List<ReleaseCalendarListEntry> flatten(
    List<ReleaseCalendarEntryDto> entries,
    DateTime now,
  ) {
    final sorted =
        entries.where((e) => e.expectedOn != null).toList()..sort((a, b) {
          final byDay = a.expectedOn!.compareTo(b.expectedOn!);
          if (byDay != 0) return byDay;
          final byConfidence = a.confidence.index.compareTo(b.confidence.index);
          if (byConfidence != 0) return byConfidence;
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
    final out = <ReleaseCalendarListEntry>[];
    DateTime? current;
    for (final e in sorted) {
      final day = e.expectedOn!;
      if (day != current) {
        out.add(
          ReleaseCalendarDayHeader(day: day, daysAhead: daysBetween(now, day)),
        );
        current = day;
      }
      out.add(ReleaseCalendarItem(e));
    }
    return out;
  }
}
