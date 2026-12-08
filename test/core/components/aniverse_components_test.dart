import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/core/components/app_card.dart';
import 'package:mangatracker/core/components/app_chip.dart';
import 'package:mangatracker/core/components/cover_badge.dart';
import 'package:mangatracker/core/components/hover_feedback.dart';
import 'package:mangatracker/core/theme/app_breakpoints.dart';
import 'package:mangatracker/core/theme/app_theme.dart';
import 'package:mangatracker/features/home/widgets/home_section_header.dart';
import 'package:mangatracker/features/home/widgets/main_navigation.dart';
import 'package:mangatracker/features/manga/widgets/manga_card.dart';
import 'package:mangatracker/features/manga/widgets/manga_card_meta.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Composants restylés « aniverse » (2026-12) : rendu sans débordement sur
/// un petit téléphone (320 dp, texte ×1,3) et sur une tablette paysage
/// (1024 dp), en clair et en sombre.
const _longTitle =
    'Le titre extrêmement long d’une œuvre qui ne tient jamais sur une ligne';

Widget _app({
  required ThemeData theme,
  required double textScale,
  required Widget home,
}) => MaterialApp(
  locale: const Locale('de'),
  theme: theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder:
      (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
  home: home,
);

/// Grille de cartes calée comme les vraies grilles : colonnes
/// [AppBreakpoints.gridColumns], cellule = jaquette + bloc texte agrandi.
class _CardGrid extends StatelessWidget {
  final bool compact;

  const _CardGrid({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppBreakpoints.of(constraints.maxWidth).gridColumns;
        const gap = AppBreakpoints.gridGap;
        final cell = MangaCard.gridCellWidth(
          constraints.maxWidth,
          columns: columns,
          spacing: gap,
        );
        return GridView.builder(
          itemCount: columns * 2,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            mainAxisExtent:
                MangaCard.coverHeightFor(cell) +
                MangaCard.textBlockHeightFor(
                  MediaQuery.textScalerOf(context),
                  compactLibrary: compact,
                ),
          ),
          itemBuilder:
              (context, i) => MangaCard(
                muId: '$i',
                mangaTitle: '$_longTitle $i',
                mangaAuthor: '2014',
                rating: '8.4',
                lastChapter: 1100,
                readChapter: 1024,
                compactLibrary: compact,
                badgeLabel: 'Manhwa',
                inLibrary: true,
                coverHeight: MangaCard.coverHeightFor(cell),
              ),
        );
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // La jaquette passe par le proxy d'images (MT_API_URL via dotenv).
    dotenv.testLoad(fileInput: 'MT_API_URL=https://api.test');
  });

  void useSize(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  const sizes = {
    'petit téléphone 320 dp, texte ×1,3': (320.0, 700.0, 1.3),
    'tablette paysage 1024 dp': (1024.0, 768.0, 1.0),
  };

  for (final size in sizes.entries) {
    final (width, height, scale) = size.value;
    for (final themeName in ['clair', 'sombre']) {
      // Construit dans les tests : google_fonts charge à la construction.
      ThemeData theme() =>
          themeName == 'clair' ? AppTheme.light : AppTheme.dark;
      group('${size.key} — thème $themeName', () {
        for (final compact in [false, true]) {
          testWidgets(
            'grille de MangaCard ${compact ? 'bibliothèque' : 'catalogue'}',
            (tester) async {
              useSize(tester, width, height);
              await tester.pumpWidget(
                _app(
                  theme: theme(),
                  textScale: scale,
                  home: Scaffold(
                    body: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _CardGrid(compact: compact),
                    ),
                  ),
                ),
              );
              await settle(tester);
              expect(tester.takeException(), isNull);
              expect(find.byType(MangaCard), findsWidgets);
              expect(find.byType(CoverBadge), findsWidgets);
              expect(find.byType(PressScale), findsWidgets);
              if (!compact) expect(find.byType(MangaCardMeta), findsWidgets);
            },
          );
        }

        testWidgets('en-tête de section, pastilles, carte', (tester) async {
          useSize(tester, width, height);
          await tester.pumpWidget(
            _app(
              theme: theme(),
              textScale: scale,
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    HomeSectionHeader(
                      icon: Icons.trending_up,
                      title: _longTitle,
                      onSeeAll: () {},
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppChip(
                          label: _longTitle,
                          icon: Icons.bookmark_outline,
                        ),
                        AppChip.primary(label: 'Action'),
                        AppChip.outlined(label: 'Drama'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const AppCard(child: Text(_longTitle)),
                  ],
                ),
              ),
            ),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
        });
      });
    }
  }

  group('navigation principale adaptative', () {
    final destinations = [
      for (final label in ['Startseite', 'Bibliothek', 'Suche', 'Mein Konto'])
        MainDestination(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: label,
        ),
    ];

    test('rail à partir de la tablette paysage', () {
      expect(MainNavigation.useRail(360), isFalse);
      expect(MainNavigation.useRail(768), isFalse);
      expect(MainNavigation.useRail(1024), isTrue);
    });

    testWidgets('barre du bas à 320 dp, texte ×1,3', (tester) async {
      useSize(tester, 320, 640);
      await tester.pumpWidget(
        _app(
          theme: AppTheme.light,
          textScale: 1.3,
          home: Scaffold(
            bottomNavigationBar: MainNavigationBar(
              destinations: destinations,
              selectedIndex: 1,
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('rail à 1024 dp', (tester) async {
      useSize(tester, 1024, 768);
      await tester.pumpWidget(
        _app(
          theme: AppTheme.dark,
          textScale: 1.0,
          home: Scaffold(
            body: Row(
              children: [
                MainNavigationRail(
                  destinations: destinations,
                  selectedIndex: 0,
                  onSelected: (_) {},
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationRail), findsOneWidget);
    });
  });
}
