import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Fils de détente (lecture du source) : retour arrière et position
/// conservée au retour d'une fiche (2026-12).
///
/// Si l'un d'eux casse, c'est l'invariant qu'on casse, pas le test.

String _read(String path) => File(path).readAsStringSync();

Iterable<File> _dartFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'));

void main() {
  test('jamais de connexion EMPILÉE (piège : le retour y est bloqué)', () {
    final pattern = RegExp(r'''push(<[^>]*>)?\(\s*['"]/login''');
    final offenders = [
      for (final f in _dartFiles())
        for (final line in f.readAsLinesSync())
          if (!line.trimLeft().startsWith('//') && pattern.hasMatch(line))
            '${f.path}: ${line.trim()}',
    ];
    expect(offenders, isEmpty,
        reason: '`goToLogin(context)` / `goToLoginCallback(context)`');
  });

  test('les listes principales mémorisent leur position (PageStorageKey)',
      () {
    const files = {
      'lib/features/home/views/homepage_bloc_view.dart': 'home-feed',
      'lib/features/home/widgets/home_recommendations_section.dart':
          'home-recommendations',
      'lib/features/home/widgets/home_section_carousel.dart': 'home-carousel',
      'lib/features/home/views/home_section_page.dart': 'home-section-page',
      'lib/features/library/widgets/library_list_view.dart': 'library-list',
      'lib/features/library/widgets/library_grid_view.dart': 'library-grid',
      'lib/features/search/widgets/search_results_list.dart': 'search-results',
      'lib/features/recommendations/views/paginated_recommendations_view.dart':
          'recommendations-all',
      'lib/features/notifications/widgets/notifications_list.dart':
          'notifications',
      'lib/features/friends/views/friends_list_page.dart': 'friends-list',
      'lib/features/friends/views/friend_profile_view.dart': 'friend-profile',
      'lib/features/sharing/views/reading_groups_list_page.dart':
          'reading-groups',
      'lib/features/sharing/views/inbox_page.dart': 'inbox',
      'lib/features/stats/views/stats_view.dart': 'stats',
      'lib/features/authors/views/author_page.dart': 'author-page',
    };
    for (final entry in files.entries) {
      expect(
        _read(entry.key),
        contains("PageStorageKey<String>('${entry.value}"),
        reason: entry.key,
      );
    }
  });

  test('bibliothèque : la liste garde sa place quand un bandeau apparaît', () {
    final source = _read('lib/features/library/views/library_bloc_view.dart');
    expect(
      'Expanded(key: _listSlot'.allMatches(source).length,
      2,
      reason: 'états « chargé » et « action en cours »',
    );
  });
}
