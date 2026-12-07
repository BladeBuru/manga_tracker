import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Fil de détente : chaque lecteur ANNONCE le chapitre terminé qu'il vient
/// d'enregistrer (`ChapterProgressService.announceFromReader`).
///
/// Sans cette annonce, la fiche ouverte sous le lecteur ne l'apprenait que
/// par le rechargement lancé au retour — qui n'attend pas un enregistrement
/// encore en vol ni la file hors ligne — et « Lire en ligne » rouvrait
/// l'ancien chapitre jusqu'à ce qu'on tire pour rafraîchir (bug du
/// 2026-12-07, cf. `detail_bloc_reader_return_test.dart`).
///
/// L'annonce suit l'enregistrement ACCEPTÉ, jamais avant : elle n'enregistre
/// rien et ne contourne pas `ChapterCommitPolicy`.
void main() {
  String source(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');

  String bodyOf(String src, String signature) {
    final start = src.indexOf(signature);
    expect(start, isNonNegative, reason: '$signature introuvable');
    final next = src.indexOf('\n  Future<', start + signature.length);
    return src.substring(start, next < 0 ? src.length : next);
  }

  test('lecteur en ligne : annonce après un enregistrement accepté', () {
    final body = bodyOf(
      source('lib/features/manga/views/web_view_io.dart'),
      'Future<void> _commitIfNeeded(',
    );
    final saved = body.indexOf('_lastCommitted = chapter;');
    final announced = body.indexOf(
        'ChapterProgressService.announceFromReader(widget.muId, chapter)');
    expect(saved, isNonNegative);
    expect(announced, greaterThan(saved),
        reason: 'annoncer seulement ce qui a été accepté');
    expect(body.indexOf('if (ok)'), lessThan(announced));
  });

  test('lecteur hors ligne : annonce après un enregistrement accepté', () {
    final body = bodyOf(
      source('lib/features/reader/views/offline_reader_view_io.dart'),
      'Future<void> _commitChapter(',
    );
    final saved = body.indexOf('_hasSavedProgress = true;');
    final announced = body.indexOf(
        'ChapterProgressService.announceFromReader(widget.muId, chapter)');
    expect(saved, isNonNegative);
    expect(announced, greaterThan(saved));
  });
}
