import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/features/auth/services/session_refresher.dart';
import 'package:mangatracker/features/auth/services/startup_session_gate.dart';

/// Démarrage (2026-12-07) : l'app s'ouvre sur l'accueil (cache) sans
/// attendre le réseau plus que le budget, quel que soit le réseau.
void main() {
  const valid = 'valide';
  const expired = 'expire';

  StartupSessionGate gate({
    String? access,
    String? refresh,
    bool connected = true,
    required Future<RefreshResult> Function() exchange,
    FutureOr<void> Function()? onLateRejection,
  }) {
    final store = {'accessToken': access, 'refreshToken': refresh};
    return StartupSessionGate(
      read: (key) async => store[key],
      isExpired: (t) => t == null || t == expired,
      isConnected: () => connected,
      refresh: exchange,
      onLateRejection: onLateRejection,
    );
  }

  Future<RefreshResult> neverCalled() => fail('aucun réseau attendu');

  /// Résout la porte en temps simulé et renvoie (destination, temps écoulé).
  (StartupDestination?, Duration) resolveIn(
    FakeAsync clock,
    StartupSessionGate g, {
    Duration after = const Duration(seconds: 60),
  }) {
    StartupDestination? result;
    Duration? at;
    final start = clock.elapsed;
    g.resolve().then((d) {
      result = d;
      at = clock.elapsed - start;
    });
    clock.elapse(after);
    return (result, at ?? after);
  }

  test('access token valide → accueil sans réseau', () {
    fakeAsync((clock) {
      final (dest, t) = resolveIn(clock, gate(access: valid, exchange: neverCalled));
      expect(dest, StartupDestination.home);
      expect(t, Duration.zero);
    });
  });

  test('mode avion, refresh valide → accueil immédiat (cache)', () {
    fakeAsync((clock) {
      final (dest, t) = resolveIn(
        clock,
        gate(access: expired, refresh: valid, connected: false,
            exchange: neverCalled),
      );
      expect(dest, StartupDestination.home);
      expect(t, Duration.zero);
    });
  });

  test('réseau qui ne répond jamais → accueil au bout du budget (< 2 s)', () {
    fakeAsync((clock) {
      final (dest, t) = resolveIn(
        clock,
        gate(
          access: expired,
          refresh: valid,
          exchange: () => Completer<RefreshResult>().future,
        ),
      );
      expect(dest, StartupDestination.home);
      expect(t, StartupSessionGate.defaultBudget);
      expect(t < const Duration(seconds: 2), isTrue);
    });
  });

  test('refresh qui répond après 30 s : refus tardif → invitation, pas de '
      'redirection', () {
    fakeAsync((clock) {
      var lateRejections = 0;
      final (dest, t) = resolveIn(
        clock,
        gate(
          access: expired,
          refresh: valid,
          exchange: () => Future.delayed(
              const Duration(seconds: 30), () => RefreshResult.rejected),
          onLateRejection: () => lateRejections++,
        ),
        after: const Duration(seconds: 2),
      );
      expect(dest, StartupDestination.home);
      expect(t, StartupSessionGate.defaultBudget);
      expect(lateRejections, 0);

      clock.elapse(const Duration(seconds: 30));
      expect(lateRejections, 1,
          reason: 'jetons effacés en arrière-plan, cache conservé');
    });
  });

  test('refresh tardif réussi ou en panne → rien à faire', () {
    fakeAsync((clock) {
      var lateRejections = 0;
      for (final r in [RefreshResult.success, RefreshResult.networkError]) {
        resolveIn(
          clock,
          gate(
            access: expired,
            refresh: valid,
            exchange: () =>
                Future.delayed(const Duration(seconds: 30), () => r),
            onLateRejection: () => lateRejections++,
          ),
        );
      }
      expect(lateRejections, 0);
    });
  });

  test('refus explicite (401 JSON) dans le budget → connexion', () {
    fakeAsync((clock) {
      final (dest, _) = resolveIn(
        clock,
        gate(
          access: expired,
          refresh: valid,
          exchange: () async => RefreshResult.rejected,
        ),
      );
      expect(dest, StartupDestination.signIn);
    });
  });

  test('panne réseau rapide pendant le refresh → accueil (cache)', () {
    fakeAsync((clock) {
      final (dest, _) = resolveIn(
        clock,
        gate(
          access: expired,
          refresh: valid,
          exchange: () async => RefreshResult.networkError,
        ),
      );
      expect(dest, StartupDestination.home);
    });
  });

  test('aucun jeton utilisable → connexion, sans réseau', () {
    fakeAsync((clock) {
      final (dest, _) = resolveIn(
        clock,
        gate(access: expired, refresh: expired, exchange: neverCalled),
      );
      expect(dest, StartupDestination.signIn);
    });
  });
}
