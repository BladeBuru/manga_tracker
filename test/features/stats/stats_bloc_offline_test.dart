import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangatracker/core/network/http_service.dart';
import 'package:mangatracker/core/network/network_compat.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/connectivity_service.dart';
import 'package:mangatracker/core/storage/services/storage.service.dart';
import 'package:mangatracker/features/stats/bloc/stats_bloc.dart';
import 'package:mangatracker/features/stats/dto/user_stats.dto.dart';
import 'package:mangatracker/features/stats/services/stats.service.dart';
import 'package:mocktail/mocktail.dart';

class MockStorageService extends Mock implements StorageService {}

class MockHttpService extends Mock implements HttpService {}

class MockConnectivityService extends Mock implements ConnectivityService {}

/// Statistiques : cache affiché tout de suite, et jamais effacé par un
/// rafraîchissement hors ligne (2026-12-07).
void main() {
  late Map<String, String> store;
  late MockHttpService httpService;
  late MockConnectivityService connectivity;

  final stats = UserStatsDto(
    mangasByStatus: const {'reading': 3},
    totalChaptersRead: 120,
    estimatedReadingTimeMinutes: 600,
    topGenres: const ['Action'],
    lastReadAt: null,
    completionRate: 0.5,
    accountCreatedAt: DateTime.utc(2025, 1, 1),
    totalMangas: 3,
  );

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    store = {};
    final storage = MockStorageService();
    when(() => storage.readSecureData(any()))
        .thenAnswer((i) async => store[i.positionalArguments[0] as String]);
    when(() => storage.writeSecureData(any(), any())).thenAnswer((i) async {
      store[i.positionalArguments[0] as String] =
          i.positionalArguments[1] as String;
    });
    when(() => storage.deleteSecureData(any())).thenAnswer((i) async {
      store.remove(i.positionalArguments[0] as String);
    });
    httpService = MockHttpService();
    connectivity = MockConnectivityService();
    when(() => connectivity.isConnected).thenReturn(true);

    getIt.registerSingleton<StorageService>(storage);
    getIt.registerSingleton<HttpService>(httpService);
    getIt.registerSingleton<ConnectivityService>(connectivity);
    getIt.registerSingleton<StatsService>(StatsService());
  });

  tearDown(() => getIt.reset());

  /// Cache périmé (plus d'une heure) : la lecture repasse par le réseau.
  void seedStaleCache() {
    store['cached_user_stats'] = jsonEncode(stats.toJson());
    store['cached_user_stats_at'] = DateTime.now()
        .subtract(const Duration(hours: 3))
        .toIso8601String();
  }

  test('réseau qui ne répond pas → statistiques en cache affichées tout de '
      'suite', () async {
    seedStaleCache();
    when(() => httpService.getWithAuthTokens(any()))
        .thenAnswer((_) => Completer<http.Response>().future);

    final bloc = StatsBloc()..add(const LoadStats());
    addTearDown(bloc.close);

    final first = await bloc.stream.first;
    expect(first, isA<StatsLoaded>());
    expect((first as StatsLoaded).stats.totalChaptersRead, 120);
  });

  test('mode avion → cache servi avec le bandeau hors ligne', () async {
    seedStaleCache();
    when(() => connectivity.isConnected).thenReturn(false);
    when(() => httpService.getWithAuthTokens(any()))
        .thenThrow(const SocketException('avion'));

    final bloc = StatsBloc()..add(const LoadStats());
    addTearDown(bloc.close);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<StatsLoaded>());
    expect((bloc.state as StatsLoaded).isOffline, isTrue);
  });

  test('délai dépassé → cache servi, hors ligne, pas d\'invite de '
      'reconnexion', () async {
    seedStaleCache();
    when(() => httpService.getWithAuthTokens(any()))
        .thenThrow(TimeoutException('lent'));

    final bloc = StatsBloc()..add(const LoadStats());
    addTearDown(bloc.close);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final state = bloc.state as StatsLoaded;
    expect(state.isOffline, isTrue);
    expect(state.requiresReauth, isFalse);
  });

  test('tirer pour rafraîchir hors ligne → le cache survit', () async {
    seedStaleCache();
    when(() => httpService.getWithAuthTokens(any()))
        .thenThrow(const SocketException('avion'));

    final bloc = StatsBloc()..add(const RefreshStats());
    addTearDown(bloc.close);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, isA<StatsLoaded>(),
        reason: 'avant : cache effacé avant l\'appel → « aucune statistique »');
    expect(store.containsKey('cached_user_stats'), isTrue);
  });
}
