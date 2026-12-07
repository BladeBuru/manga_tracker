import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:mangatracker/core/network/api_exception.dart';
import 'package:mangatracker/features/release_calendar/bloc/release_calendar_bloc.dart';
import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';
import 'package:mangatracker/features/release_calendar/helpers/release_calendar_grouping.dart';
import 'package:mangatracker/features/release_calendar/services/release_calendar.service.dart';
import 'package:mangatracker/features/release_calendar/views/release_calendar_page.dart';
import 'package:mocktail/mocktail.dart';

import '../home/views/home_test_harness.dart';

class _Service extends Mock implements ReleaseCalendarService {}

String _day(DateTime d) => ReleaseCalendarDto.formatDay(d)!;

Map<String, dynamic> _entryJson({
  required int muId,
  required String title,
  required DateTime expectedOn,
  String confidence = 'high',
  int? weekday = 6,
  int intervalDays = 7,
  int missedSlots = 0,
}) => {
  'muId': muId,
  'title': title,
  'coverUrl': null,
  'readingStatus': 'reading',
  'userReadChapters': 10,
  'nextChapter': 12,
  'expectedOn': _day(expectedOn),
  'windowStart': _day(expectedOn),
  'windowEnd': _day(expectedOn),
  'confidence': confidence,
  'confidenceScore': 0.9,
  'rhythm': weekday != null ? 'weekly' : 'fixed_interval',
  'intervalDays': intervalDays,
  'weekday': weekday,
  'missedSlots': missedSlots,
  'lastReleaseOn': '2026-11-28',
  'lastChapter': 11,
};

ReleaseCalendarDto _calendar(
  List<Map<String, dynamic>> entries, {
  Map<String, dynamic>? summary,
}) => ReleaseCalendarDto.fromJson({
  'today': '2026-12-07',
  'horizonDays': 14,
  'entries': entries,
  'summary': summary ?? {'total': entries.length},
});

void main() {
  group('ReleaseCalendarDto', () {
    test('lit le contrat de l’API et refait l’aller-retour du cache', () {
      final dto = _calendar(
        [
          _entryJson(
            muId: 13933874837,
            title: 'A',
            expectedOn: DateTime(2026, 12, 12),
            missedSlots: 1,
          ),
          {'title': 'sans date'},
        ],
        summary: {
          'total': 5,
          'predicted': 1,
          'irregular': 2,
          'hiatus': 1,
          'completed': 1,
        },
      );
      expect(dto.today, DateTime(2026, 12, 7));
      expect(dto.entries, hasLength(1), reason: 'entrée sans date écartée');
      final e = dto.entries.single;
      expect(e.muId, 13933874837);
      expect(e.expectedOn, DateTime(2026, 12, 12));
      expect(e.confidence, ReleaseConfidence.high);
      expect(e.weekday, 6);
      expect(e.isLate, isTrue);
      expect(dto.summary.notPredicted, 4);

      final back = ReleaseCalendarDto.fromJson(dto.toJson());
      expect(back.entries.single.expectedOn, DateTime(2026, 12, 12));
      expect(back.summary.irregular, 2);
    });

    test('JSON inattendu → calendrier vide, pas d’exception', () {
      expect(ReleaseCalendarDto.fromJson('oups').entries, isEmpty);
      expect(ReleaseCalendarDto.parseDay('2026-12-7'), isNull);
    });
  });

  group('ReleaseCalendarGrouping', () {
    test('tri par date puis confiance, un en-tête par jour', () {
      final dto = _calendar([
        _entryJson(muId: 1, title: 'B', expectedOn: DateTime(2026, 12, 9)),
        _entryJson(
          muId: 2,
          title: 'A',
          expectedOn: DateTime(2026, 12, 8),
          confidence: 'low',
        ),
        _entryJson(muId: 3, title: 'C', expectedOn: DateTime(2026, 12, 8)),
      ]);
      final list = ReleaseCalendarGrouping.flatten(
        dto.entries,
        DateTime(2026, 12, 7, 23),
      );
      final headers = list.whereType<ReleaseCalendarDayHeader>().toList();
      expect(headers.map((h) => h.daysAhead), [1, 2]);
      final titles =
          list
              .whereType<ReleaseCalendarItem>()
              .map((i) => i.entry.title)
              .toList();
      expect(titles, ['C', 'A', 'B']);
    });
  });

  group('ReleaseCalendarBloc', () {
    late _Service service;

    setUpAll(() => registerFallbackValue(const ReleaseCalendarDto()));

    setUp(() {
      service = _Service();
      when(() => service.saveCache(any())).thenAnswer((_) async {});
      when(() => service.readCache()).thenAnswer((_) async => null);
    });

    Future<ReleaseCalendarState> settle(ReleaseCalendarBloc bloc) async {
      for (int i = 0; i < 4; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return bloc.state;
    }

    test('réseau : calendrier affiché et mis en cache', () async {
      when(() => service.fetch()).thenAnswer(
        (_) async => _calendar([
          _entryJson(muId: 1, title: 'A', expectedOn: DateTime(2026, 12, 9)),
        ]),
      );
      final bloc = ReleaseCalendarBloc(
        service: service,
        isConnected: () => true,
      )..add(const LoadReleaseCalendar());
      final state = await settle(bloc);
      expect(state.status, ReleaseCalendarStatus.loaded);
      expect(state.calendar!.entries, hasLength(1));
      verify(() => service.saveCache(any())).called(1);
      await bloc.close();
    });

    test(
      'hors ligne : dernier calendrier en cache, indicateur actif',
      () async {
        when(() => service.readCache()).thenAnswer((_) async => _calendar([]));
        when(() => service.fetch()).thenThrow(ClientException('réseau'));
        final bloc = ReleaseCalendarBloc(
          service: service,
          isConnected: () => false,
        )..add(const LoadReleaseCalendar());
        final state = await settle(bloc);
        expect(state.status, ReleaseCalendarStatus.loaded);
        expect(state.isOffline, isTrue);
        await bloc.close();
      },
    );

    test(
      'échec sans cache : erreur ; rafraîchir termine le completer',
      () async {
        when(() => service.fetch()).thenThrow(const ApiException(500));
        final bloc = ReleaseCalendarBloc(
          service: service,
          isConnected: () => true,
        )..add(const LoadReleaseCalendar());
        final state = await settle(bloc);
        expect(state.status, ReleaseCalendarStatus.failure);

        final done = Completer<void>();
        bloc.add(RefreshReleaseCalendar(completer: done));
        await done.future.timeout(const Duration(seconds: 1));
        await bloc.close();
      },
    );
  });

  group('ReleaseCalendarPage', () {
    late _Service service;

    setUpAll(() => registerFallbackValue(const ReleaseCalendarDto()));

    setUp(() {
      service = _Service();
      when(() => service.saveCache(any())).thenAnswer((_) async {});
      when(() => service.readCache()).thenAnswer((_) async => null);
    });

    Widget page() => ReleaseCalendarPage(
      createBloc:
          () => ReleaseCalendarBloc(service: service, isConnected: () => true),
    );

    testWidgets('sorties par jour, « Estimé », confiance, retard, résumé', (
      tester,
    ) async {
      useTallViewport(tester);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      when(() => service.fetch()).thenAnswer(
        (_) async => _calendar(
          [
            _entryJson(muId: 5, title: 'Hebdo', expectedOn: today),
            _entryJson(
              muId: 6,
              title: 'Tous les 4',
              expectedOn: today.add(const Duration(days: 1)),
              confidence: 'medium',
              weekday: null,
              intervalDays: 4,
              missedSlots: 1,
            ),
          ],
          summary: {
            'total': 4,
            'predicted': 2,
            'hiatus': 1,
            'insufficientData': 1,
          },
        ),
      );
      await tester.pumpWidget(
        frRouterHarness(
          home: page(),
          extraRoutes: {
            '/manga/:muId': (s) => Text('fiche ${s.pathParameters['muId']}'),
          },
        ),
      );
      await pumpFrames(tester);

      expect(find.text('Calendrier des sorties'), findsOneWidget);
      expect(find.text('AUJOURD\'HUI'), findsOneWidget);
      expect(find.text('DEMAIN'), findsOneWidget);
      expect(find.text('Estimé'), findsNWidgets(2));
      expect(find.text('Confiance élevée'), findsOneWidget);
      expect(find.text('Confiance moyenne'), findsOneWidget);
      expect(find.text('En retard sur son rythme'), findsOneWidget);
      expect(find.text('Rythme : le samedi'), findsOneWidget);
      expect(find.text('Tous les 4 jours'), findsOneWidget);
      expect(find.text('Chapitre 12 attendu'), findsNWidgets(2));
      expect(find.text('Sans estimation'), findsOneWidget);
      expect(find.text('En pause : 1'), findsOneWidget);
      expect(find.text('Pas assez de sorties connues : 1'), findsOneWidget);

      await tester.tap(find.text('Hebdo'));
      await pumpFrames(tester);
      expect(find.text('fiche 5'), findsOneWidget);
    });

    testWidgets('aucune sortie estimée : état vide + avertissement', (
      tester,
    ) async {
      when(() => service.fetch()).thenAnswer((_) async => _calendar([]));
      await tester.pumpWidget(frRouterHarness(home: page()));
      await pumpFrames(tester);

      expect(find.text('Aucune sortie estimée'), findsOneWidget);
      expect(find.textContaining('Dates estimées'), findsOneWidget);
    });
  });
}
