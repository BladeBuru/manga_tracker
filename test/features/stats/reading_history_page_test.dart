import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/features/stats/bloc/reading_history_bloc.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';
import 'package:mangatracker/features/stats/dto/stats_activity.dto.dart';
import 'package:mangatracker/features/stats/dto/user_stats.dto.dart';
import 'package:mangatracker/features/stats/services/reading_history.service.dart';
import 'package:mangatracker/features/stats/views/reading_history_page.dart';
import 'package:mangatracker/features/stats/widgets/stats_history_section.dart';
import 'package:mangatracker/features/stats/widgets/stats_key_figures_section.dart';
import 'package:mocktail/mocktail.dart';

import '../home/views/home_test_harness.dart';

class _Service extends Mock implements ReadingHistoryService {}

ReadingHistoryItemDto _item(int id, DateTime readAt, {bool bonus = false}) =>
    ReadingHistoryItemDto(
      id: id,
      muId: 40 + id,
      mangaTitle: 'Série $id',
      coverUrl: null,
      chapterNumber: id,
      isBonus: bonus,
      readAt: readAt,
    );

void main() {
  late _Service service;

  setUpAll(() => registerFallbackValue(const ReadingHistoryPageDto(items: [])));

  setUp(() {
    service = _Service();
    when(() => service.readCache()).thenAnswer((_) async => null);
    when(() => service.saveCache(any())).thenAnswer((_) async {});
  });

  Widget page() => ReadingHistoryPage(
    createBloc:
        () => ReadingHistoryBloc(service: service, isConnected: () => true),
  );

  testWidgets('lignes groupées par jour ; toucher ouvre la fiche', (
    tester,
  ) async {
    final now = DateTime.now();
    when(() => service.fetchPage(cursor: any(named: 'cursor'))).thenAnswer(
      (_) async => ReadingHistoryPageDto(
        items: [
          _item(2, now, bonus: true),
          _item(1, now.subtract(const Duration(days: 1))),
        ],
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

    expect(find.text('Historique de lecture'), findsOneWidget);
    expect(find.text('AUJOURD\'HUI'), findsOneWidget);
    expect(find.text('HIER'), findsOneWidget);
    expect(find.text('Série 2'), findsOneWidget);
    expect(find.text('Chapitre 2'), findsOneWidget);
    expect(find.text('Hors-série'), findsOneWidget);

    await tester.tap(find.text('Série 1'));
    await pumpFrames(tester);
    expect(find.text('fiche 41'), findsOneWidget);
  });

  testWidgets('historique vide : état vide explicite', (tester) async {
    when(
      () => service.fetchPage(cursor: any(named: 'cursor')),
    ).thenAnswer((_) async => const ReadingHistoryPageDto(items: []));
    await tester.pumpWidget(frRouterHarness(home: page()));
    await pumpFrames(tester);

    expect(find.text('Aucune lecture enregistrée'), findsOneWidget);
  });

  testWidgets('« Voir tout l’historique » ouvre /stats/history', (
    tester,
  ) async {
    await tester.pumpWidget(
      frRouterHarness(
        home: Scaffold(
          body: StatsHistorySection(
            history: [
              ReadingHistoryEntryDto(
                muId: 1,
                mangaTitle: 'Une',
                chapterNumber: 3,
                isBonus: false,
                readAt: DateTime(2026, 12, 1),
              ),
            ],
          ),
        ),
        extraRoutes: {'/stats/history': (_) => const Text('page historique')},
      ),
    );
    await pumpFrames(tester);

    await tester.tap(find.text('Voir tout l’historique'));
    await pumpFrames(tester);
    expect(find.text('page historique'), findsOneWidget);
  });

  testWidgets('chiffres clés : valeurs du journal et record', (tester) async {
    await tester.pumpWidget(
      frRouterHarness(
        home: const Scaffold(
          body: SingleChildScrollView(
            child: StatsKeyFiguresSection(
              activity: ReadingActivityDto(
                chaptersLast7Days: 12,
                chaptersThisMonth: 30,
                chaptersPreviousMonth: 25,
                currentStreakDays: 4,
                longestStreakDays: 9,
                activeDaysLast30: 1,
                averagePerActiveDay: 2.5,
              ),
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('12 chapitres'), findsOneWidget);
    expect(find.text('30 chapitres'), findsOneWidget);
    expect(find.text('25 le mois dernier'), findsOneWidget);
    expect(find.text('4 jours'), findsOneWidget);
    expect(find.text('Record : 9 j'), findsOneWidget);
    expect(find.text('1 jour'), findsOneWidget);
    expect(find.text('2,5 chap. par jour actif'), findsOneWidget);
  });
}
