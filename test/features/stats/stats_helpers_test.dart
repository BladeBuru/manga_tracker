import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';
import 'package:mangatracker/features/stats/dto/user_stats.dto.dart';
import 'package:mangatracker/features/stats/helpers/reading_history_grouping.dart';
import 'package:mangatracker/features/stats/helpers/stats_chart_data.dart';

ReadingHistoryItemDto _at(int id, DateTime readAt) => ReadingHistoryItemDto(
  id: id,
  muId: 1,
  mangaTitle: 't',
  coverUrl: null,
  chapterNumber: id,
  isBonus: false,
  readAt: readAt,
);

void main() {
  group('ReadingHistoryGrouping', () {
    final now = DateTime(2026, 12, 7, 15);

    test('un en-tête par jour, avec le nombre de chapitres du jour', () {
      final entries = ReadingHistoryGrouping.flatten([
        _at(5, DateTime(2026, 12, 7, 12)),
        _at(4, DateTime(2026, 12, 7, 9)),
        _at(3, DateTime(2026, 12, 6, 22)),
        _at(2, DateTime(2026, 11, 30, 8)),
      ], now);

      final headers = entries.whereType<ReadingHistoryDayHeader>().toList();
      expect(headers.map((h) => h.daysAgo), [0, 1, 7]);
      expect(headers.map((h) => h.count), [2, 1, 1]);
      expect(entries, hasLength(7));
      expect(entries.first, isA<ReadingHistoryDayHeader>());
    });

    test('liste vide → aucune entrée', () {
      expect(ReadingHistoryGrouping.flatten([], now), isEmpty);
    });
  });

  group('ReadingHistoryPageDto', () {
    test('lit items + curseur, et survit à un JSON inattendu', () {
      final page = ReadingHistoryPageDto.fromJson({
        'items': [
          {
            'id': 12,
            'muId': 13933874837,
            'mangaTitle': 'One',
            'coverUrl': null,
            'chapterNumber': 247.5,
            'isBonus': true,
            'readAt': '2026-12-07T10:00:00.000Z',
          },
          'pas un objet',
        ],
        'nextCursor': '12',
      });
      expect(page.items, hasLength(1));
      expect(page.items.single.muId, 13933874837);
      expect(page.items.single.chapterLabel, '247.5');
      expect(page.nextCursor, '12');
      expect(ReadingHistoryPageDto.fromJson(null).items, isEmpty);
    });

    test('aller-retour cache (toJson → fromJson)', () {
      final page = ReadingHistoryPageDto(
        items: [_at(3, DateTime.utc(2026, 12, 1, 8))],
        nextCursor: '3',
      );
      final back = ReadingHistoryPageDto.fromJson(page.toJson());
      expect(back.items.single.id, 3);
      expect(back.items.single.chapterLabel, '3');
      expect(back.items.single.readAt, DateTime.utc(2026, 12, 1, 8));
    });
  });

  group('StatsChartData', () {
    test('12 derniers mois, trous à zéro, mois courant en dernier', () {
      final bars = StatsChartData.lastTwelveMonths({
        '2026-12': 4,
        '2026-01': 2,
        '2025-12': 99,
      }, DateTime(2026, 12, 7));
      expect(bars, hasLength(12));
      expect(bars.first.date, DateTime(2026, 1));
      expect(bars.first.value, 2);
      expect(bars.last.date, DateTime(2026, 12));
      expect(bars.last.value, 4);
      expect(bars.where((b) => b.value == 0), hasLength(10));
    });

    test('passage d’année : janvier → février de l’an passé', () {
      final bars = StatsChartData.lastTwelveMonths(
        const {},
        DateTime(2027, 1, 3),
      );
      expect(bars.first.date, DateTime(2026, 2));
      expect(bars.last.date, DateTime(2027, 1));
    });

    test('jours de la semaine : lundi en premier, liste complétée', () {
      final bars = StatsChartData.weekdays([1, 2, 3]);
      expect(bars, hasLength(7));
      expect(bars.first.date.weekday, DateTime.monday);
      expect(bars.last.date.weekday, DateTime.sunday);
      expect(bars.map((b) => b.value), [1, 2, 3, 0, 0, 0, 0]);
    });
  });

  group('UserStatsDto (rétrocompatibilité)', () {
    test('une ancienne réponse sans les champs 2026-12 reste lisible', () {
      final stats = UserStatsDto.fromJson({
        'mangasByStatus': {'reading': 2},
        'totalChaptersRead': 10,
        'estimatedReadingTimeMinutes': 30,
        'topGenres': ['Action'],
        'completionRate': 0,
        'accountCreatedAt': '2026-01-01T00:00:00.000Z',
        'totalMangas': 2,
      });
      expect(stats.activity.chaptersLast7Days, 0);
      expect(stats.chaptersPerMonth, isEmpty);
      expect(stats.chaptersByWeekday, isEmpty);
      expect(stats.topSeries, isEmpty);
    });

    test('les nouveaux champs sont lus', () {
      final stats = UserStatsDto.fromJson({
        'mangasByStatus': <String, dynamic>{},
        'totalChaptersRead': 0,
        'estimatedReadingTimeMinutes': 0,
        'topGenres': <String>[],
        'completionRate': 0,
        'accountCreatedAt': '2026-01-01T00:00:00.000Z',
        'totalMangas': 0,
        'activity': {
          'chaptersLast7Days': 5,
          'currentStreakDays': 3,
          'averagePerActiveDay': 2.5,
        },
        'chaptersPerMonth': {'2026-12': 5},
        'chaptersByWeekday': [1, 0, 0, 0, 0, 0, 4],
        'topSeries': [
          {'muId': 7, 'title': 'T', 'chaptersRead': 5},
        ],
      });
      expect(stats.activity.chaptersLast7Days, 5);
      expect(stats.activity.currentStreakDays, 3);
      expect(stats.activity.averagePerActiveDay, 2.5);
      expect(stats.chaptersPerMonth['2026-12'], 5);
      expect(stats.chaptersByWeekday.last, 4);
      expect(stats.topSeries.single.title, 'T');
    });
  });
}
