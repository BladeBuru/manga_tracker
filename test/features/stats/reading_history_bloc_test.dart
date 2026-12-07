import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:mangatracker/core/network/api_exception.dart';
import 'package:mangatracker/features/auth/exceptions/invalid_credentials.exception.dart';
import 'package:mangatracker/features/stats/bloc/reading_history_bloc.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';
import 'package:mangatracker/features/stats/services/reading_history.service.dart';
import 'package:mocktail/mocktail.dart';

class _Service extends Mock implements ReadingHistoryService {}

ReadingHistoryItemDto _item(int id) => ReadingHistoryItemDto(
  id: id,
  muId: 100 + id,
  mangaTitle: 'Titre $id',
  coverUrl: null,
  chapterNumber: id,
  isBonus: false,
  readAt: DateTime(2026, 12, 7, 10),
);

ReadingHistoryPageDto _page(List<int> ids, {String? next}) =>
    ReadingHistoryPageDto(items: ids.map(_item).toList(), nextCursor: next);

void main() {
  late _Service service;
  var connected = true;

  setUpAll(() => registerFallbackValue(_page([])));

  setUp(() {
    service = _Service();
    connected = true;
    when(() => service.saveCache(any())).thenAnswer((_) async {});
    when(() => service.readCache()).thenAnswer((_) async => null);
  });

  ReadingHistoryBloc build() =>
      ReadingHistoryBloc(service: service, isConnected: () => connected);

  Future<ReadingHistoryState> settle(ReadingHistoryBloc bloc) async {
    for (int i = 0; i < 4; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return bloc.state;
  }

  test('chargement : première page affichée et mise en cache', () async {
    when(
      () => service.fetchPage(cursor: any(named: 'cursor')),
    ).thenAnswer((_) async => _page([3, 2], next: '2'));
    final bloc = build()..add(const LoadReadingHistory());
    final state = await settle(bloc);

    expect(state.status, ReadingHistoryStatus.loaded);
    expect(state.items.map((i) => i.id), [3, 2]);
    expect(state.nextCursor, '2');
    expect(state.isOffline, isFalse);
    verify(() => service.saveCache(any())).called(1);
    await bloc.close();
  });

  test('page suivante : ajoutée, doublons écartés, fin détectée', () async {
    when(
      () => service.fetchPage(cursor: null),
    ).thenAnswer((_) async => _page([5, 4], next: '4'));
    when(
      () => service.fetchPage(cursor: '4'),
    ).thenAnswer((_) async => _page([4, 3]));
    final bloc = build()..add(const LoadReadingHistory());
    await settle(bloc);
    bloc.add(const LoadMoreReadingHistory());
    final state = await settle(bloc);

    expect(state.items.map((i) => i.id), [5, 4, 3]);
    expect(state.hasMore, isFalse);
    // Seule la première page est mise en cache.
    verify(() => service.saveCache(any())).called(1);
    await bloc.close();
  });

  test('hors ligne : le cache reste lisible, la pagination s’arrête', () async {
    when(() => service.readCache()).thenAnswer((_) async => _page([9, 8]));
    when(
      () => service.fetchPage(cursor: any(named: 'cursor')),
    ).thenThrow(ClientException('réseau'));
    connected = false;
    final bloc = build()..add(const LoadReadingHistory());
    final state = await settle(bloc);

    expect(state.status, ReadingHistoryStatus.loaded);
    expect(state.items.map((i) => i.id), [9, 8]);
    expect(state.isOffline, isTrue);
    expect(state.hasMore, isFalse);
    await bloc.close();
  });

  test(
    'session refusée : cache affiché + invitation à se reconnecter',
    () async {
      when(() => service.readCache()).thenAnswer((_) async => _page([1]));
      when(
        () => service.fetchPage(cursor: any(named: 'cursor')),
      ).thenThrow(InvalidCredentialsException('Session refusée'));
      final bloc = build()..add(const LoadReadingHistory());
      final state = await settle(bloc);

      expect(state.items, hasLength(1));
      expect(state.requiresReauth, isTrue);
      await bloc.close();
    },
  );

  test('échec sans cache : état d’erreur', () async {
    when(
      () => service.fetchPage(cursor: any(named: 'cursor')),
    ).thenThrow(const ApiException(500));
    final bloc = build()..add(const LoadReadingHistory());
    final state = await settle(bloc);

    expect(state.status, ReadingHistoryStatus.failure);
    expect(state.error, isA<ApiException>());
    await bloc.close();
  });

  test('page suivante en échec : liste conservée, reprise possible', () async {
    when(
      () => service.fetchPage(cursor: null),
    ).thenAnswer((_) async => _page([2], next: '2'));
    when(
      () => service.fetchPage(cursor: '2'),
    ).thenThrow(const ApiException(503));
    final bloc = build()..add(const LoadReadingHistory());
    await settle(bloc);
    bloc.add(const LoadMoreReadingHistory());
    final state = await settle(bloc);

    expect(state.items, hasLength(1));
    expect(state.loadMoreFailed, isTrue);
    expect(state.isLoadingMore, isFalse);
    expect(state.hasMore, isTrue);
    await bloc.close();
  });

  test('rafraîchir termine le completer, même en échec', () async {
    when(
      () => service.fetchPage(cursor: any(named: 'cursor')),
    ).thenThrow(ClientException('réseau'));
    final bloc = build();
    final done = Completer<void>();
    bloc.add(RefreshReadingHistory(completer: done));
    await done.future.timeout(const Duration(seconds: 1));
    expect(done.isCompleted, isTrue);
    await bloc.close();
  });
}
