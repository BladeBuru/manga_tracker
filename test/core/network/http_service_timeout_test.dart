import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangatracker/core/network/failure_classifier.dart';
import 'package:mangatracker/core/network/http_service.dart';
import 'package:mangatracker/core/network/network_compat.dart';
import 'package:mangatracker/core/storage/services/storage.service.dart';
import 'package:mangatracker/features/auth/exceptions/invalid_credentials.exception.dart';
import 'package:mangatracker/features/auth/services/auth.service.dart';
import 'package:mocktail/mocktail.dart';

class MockStorageService extends Mock implements StorageService {}

class MockAuthService extends Mock implements AuthService {}

/// Délais réseau de démarrage (2026-12-07) : une requête qui ne répond
/// jamais doit échouer en [HttpService.defaultTimeout], classée PANNE RÉSEAU
/// (cache + bandeau hors ligne), jamais refus de session.
void main() {
  late MockStorageService storage;
  late MockAuthService auth;
  final url = Uri.parse('https://api.test/library/all');

  setUp(() {
    storage = MockStorageService();
    auth = MockAuthService();
    when(() => storage.readSecureData(any()))
        .thenAnswer((_) async => 'jeton');
    when(() => auth.isAccessTokenExpired(any())).thenReturn(false);
    when(() => auth.isTokenExpired(any())).thenReturn(false);
    when(() => auth.clearSessionTokens()).thenAnswer((_) async {});
  });

  HttpService serviceWith(http.Client client) =>
      HttpService(client: client, storage: storage, auth: auth);

  /// Client d'une connexion très lente : la réponse arrive après [delay]
  /// (temps simulé), ou jamais si [delay] est nul.
  MockClient slowClient({Duration? delay}) => MockClient((_) {
        if (delay == null) return Completer<http.Response>().future;
        return Future.delayed(delay, () => http.Response('[]', 200));
      });

  group('HttpService — délai maximum', () {
    test('réseau qui ne répond jamais → TimeoutException au bout de 10 s, '
        'classée réseau', () {
      fakeAsync((clock) {
        Object? error;
        serviceWith(slowClient())
            .getWithAuthTokens(url)
            .then<void>((_) {}, onError: (Object e) => error = e);

        clock.elapse(const Duration(seconds: 9));
        expect(error, isNull, reason: 'pas avant le délai');
        clock.elapse(const Duration(seconds: 2));

        expect(error, isA<TimeoutException>());
        expect(classifyFailure(error!), FailureMode.network);
        expect(showsOfflineIndicator(classifyFailure(error!)), isTrue);
        expect(requiresReauthPrompt(classifyFailure(error!)), isFalse);
      });
      verifyNever(() => auth.clearSessionTokens());
    });

    test('réponse après 30 s → abandonnée à 10 s (pas d\'attente de 30 s)',
        () {
      fakeAsync((clock) {
        Object? error;
        http.Response? response;
        serviceWith(slowClient(delay: const Duration(seconds: 30)))
            .getWithAuthTokens(url)
            .then<void>((r) => response = r,
                onError: (Object e) => error = e);

        clock.elapse(HttpService.defaultTimeout + const Duration(seconds: 1));
        expect(response, isNull);
        expect(error, isA<TimeoutException>());
        clock.elapse(const Duration(seconds: 30));
      });
    });

    test('délai explicite à l\'appel (démarrage) → plus court', () {
      fakeAsync((clock) {
        Object? error;
        serviceWith(slowClient())
            .getWithAuthTokens(url, timeout: HttpService.startupTimeout)
            .then<void>((_) {}, onError: (Object e) => error = e);

        clock.elapse(HttpService.startupTimeout + const Duration(seconds: 1));
        expect(error, isA<TimeoutException>());
      });
    });

    test('réponse rapide → servie normalement', () async {
      final res = await serviceWith(
        MockClient((_) async => http.Response('[]', 200)),
      ).getWithAuthTokens(url);
      expect(res.statusCode, 200);
    });

    test('mode avion → échec immédiat classé réseau', () async {
      final service = serviceWith(
        MockClient((_) async => throw const SocketException('avion')),
      );
      await expectLater(
        service.getWithAuthTokens(url),
        throwsA(isA<SocketException>()),
      );
      expect(classifyFailure(const SocketException('avion')),
          FailureMode.network);
      verifyNever(() => auth.clearSessionTokens());
    });

    test('wifi captif (ClientException) → classé réseau', () async {
      final service = serviceWith(
        MockClient((_) async => throw http.ClientException('captif')),
      );
      Object? error;
      try {
        await service.getWithAuthTokens(url);
      } catch (e) {
        error = e;
      }
      expect(classifyFailure(error!), FailureMode.network);
    });
  });

  group('HttpService — 401 JSON ≠ délai dépassé', () {
    test('401 JSON puis refresh refusé → refus de session (seul cas qui '
        'efface les jetons)', () async {
      when(() => auth.refreshAccessToken())
          .thenAnswer((_) async => RefreshResult.rejected);
      final service = serviceWith(MockClient((_) async => http.Response(
            jsonEncode({'statusCode': 401, 'message': 'Unauthorized'}),
            401,
          )));

      Object? error;
      try {
        await service.getWithAuthTokens(url);
      } catch (e) {
        error = e;
      }
      expect(error, isA<InvalidCredentialsException>());
      expect(classifyFailure(error!), FailureMode.sessionRejected);
      verify(() => auth.clearSessionTokens()).called(1);
    });

    test('refresh qui n\'aboutit pas (réseau) après un 401 → panne réseau, '
        'jetons conservés', () async {
      when(() => auth.refreshAccessToken())
          .thenAnswer((_) async => RefreshResult.networkError);
      final service = serviceWith(MockClient((_) async => http.Response(
            jsonEncode({'statusCode': 401}),
            401,
          )));

      Object? error;
      try {
        await service.getWithAuthTokens(url);
      } catch (e) {
        error = e;
      }
      expect(classifyFailure(error!), FailureMode.network);
      verifyNever(() => auth.clearSessionTokens());
    });
  });
}
