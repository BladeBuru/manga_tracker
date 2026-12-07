import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangatracker/core/notifier/notifier.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/app_update_service.dart';

/// `version.json` (vérif de version + « Quoi de neuf ? ») : plus jamais une
/// attente sans fin au démarrage (2026-12-07).
void main() {
  setUp(() => getIt.registerSingleton<Notifier>(Notifier()));
  tearDown(() => getIt.reset());

  test('serveur qui ne répond jamais → abandon au bout de 6 s', () {
    fakeAsync((clock) {
      var done = false;
      AppUpdateService(
        client: MockClient((_) => Completer<http.Response>().future),
      ).getAllChangelogs().then((r) {
        done = true;
        expect(r, isNull);
      });

      clock.elapse(const Duration(seconds: 5));
      expect(done, isFalse);
      clock.elapse(const Duration(seconds: 2));
      expect(done, isTrue);
    });
  });

  test('appels simultanés → une seule requête ; échec non mémorisé', () async {
    var calls = 0;
    var fail = true;
    final service = AppUpdateService(
      client: MockClient((_) async {
        calls++;
        if (fail) throw http.ClientException('hors ligne');
        return http.Response(
          jsonEncode({
            'latestVersion': '9.9.9',
            'changelog': [
              {'version': '9.9.9', 'notes': ['x']},
            ],
          }),
          200,
        );
      }),
    );

    final results = await Future.wait(
        [service.getAllChangelogs(), service.getAllChangelogs()]);
    expect(results, [isNull, isNull]);
    expect(calls, 1, reason: 'requête partagée');

    fail = false;
    final retry = await service.getAllChangelogs();
    expect(retry, isNotNull, reason: 'l\'échec précédent est retenté');
    expect(calls, 2);
  });
}
