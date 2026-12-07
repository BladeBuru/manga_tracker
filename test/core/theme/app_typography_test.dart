import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/core/theme/app_breakpoints.dart';
import 'package:mangatracker/core/theme/app_theme.dart';

/// Typographie du thème (refonte « aniverse », 2026-12).
///
/// Régression d'origine : `manropeTextTheme().copyWith(titleSmall:
/// TextStyle(...))` remplaçait le style entier ; `ThemeData` complétait
/// avec Roboto / la police système. Les titres des cartes manga
/// (`titleSmall`) et leur ligne d'infos (`bodySmall`, 10 px) n'étaient pas
/// dans la police du reste de l'écran.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, TextStyle?> stylesOf(TextTheme t) => {
    'displayLarge': t.displayLarge,
    'displayMedium': t.displayMedium,
    'displaySmall': t.displaySmall,
    'headlineLarge': t.headlineLarge,
    'headlineMedium': t.headlineMedium,
    'headlineSmall': t.headlineSmall,
    'titleLarge': t.titleLarge,
    'titleMedium': t.titleMedium,
    'titleSmall': t.titleSmall,
    'bodyLarge': t.bodyLarge,
    'bodyMedium': t.bodyMedium,
    'bodySmall': t.bodySmall,
    'labelLarge': t.labelLarge,
    'labelMedium': t.labelMedium,
    'labelSmall': t.labelSmall,
  };

  const display = {
    'displayLarge',
    'displayMedium',
    'displaySmall',
    'headlineLarge',
    'headlineMedium',
    'headlineSmall',
    'titleLarge',
  };

  // Le thème se construit DANS des testWidgets : google_fonts lance le
  // chargement à la construction ; l'échec réseau n'est toléré que là.
  ThemeData themeOf(String name) =>
      name == 'clair' ? AppTheme.light : AppTheme.dark;

  for (final name in ['clair', 'sombre']) {
    group('thème $name', () {
      testWidgets('chaque style garde sa famille (aucun repli plateforme)', (
        tester,
      ) async {
        stylesOf(themeOf(name).textTheme).forEach((name, style) {
          final expected = display.contains(name) ? 'Freeman' : 'Manrope';
          expect(
            style?.fontFamily,
            startsWith(expected),
            reason: '$name devrait être en $expected',
          );
        });
      });

      testWidgets('titre de carte et ligne d\'infos lisibles', (tester) async {
        final t = themeOf(name).textTheme;
        expect(t.titleSmall!.fontSize, greaterThanOrEqualTo(14));
        expect(t.bodySmall!.fontSize, greaterThanOrEqualTo(12));
        expect(t.labelSmall!.fontSize, greaterThanOrEqualTo(11));
      });

      testWidgets('couleur d\'accentuation inchangée', (tester) async {
        expect(themeOf(name).colorScheme.primary, const Color(0xFFD32F2F));
      });

      testWidgets('surfaces empilées distinctes (les cartes se détachent)', (
        tester,
      ) async {
        final s = themeOf(name).colorScheme;
        expect(s.surfaceContainerLow, isNot(s.surfaceContainerHigh));
        expect(s.surfaceContainerHigh, isNot(s.surfaceContainerHighest));
      });
    });
  }

  group('AppBreakpoints — colonnes de covers', () {
    int cols(double w) => AppBreakpoints.of(w).gridColumns;

    test('petit téléphone 320 dp : 2 colonnes', () => expect(cols(320), 2));
    test('téléphone 360-412 dp : 3 colonnes', () {
      expect(cols(360), 3);
      expect(cols(412), 3);
    });
    test('tablette portrait : 4 à 5 colonnes', () {
      expect(cols(600), 4);
      expect(cols(768), 5);
    });
    test('tablette paysage / web : 5 à 7, jamais décroissant', () {
      expect(cols(1280), 7);
      expect(cols(800), 5);
      expect(cols(1024), 6);
      var previous = 0;
      for (var w = 300.0; w <= 2400; w += 20) {
        final c = cols(w);
        expect(c, inInclusiveRange(2, 8));
        expect(c, greaterThanOrEqualTo(previous), reason: 'à $w dp');
        previous = c;
      }
    });
    test('largeur des cartes de carrousel croissante', () {
      expect(AppBreakpoints.of(320).carouselCardWidth, 112);
      expect(
        AppBreakpoints.of(412).carouselCardWidth,
        greaterThan(AppBreakpoints.of(320).carouselCardWidth),
      );
      expect(AppBreakpoints.of(1024).carouselCardWidth, 152);
    });
  });
}
