import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangatracker/core/components/app_back_button.dart';
import 'package:mangatracker/features/home/views/main_tabs_pager.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Reproduction de la structure du routeur de l'app (onglets
/// `StatefulShellRoute` dans `MainTabsPager`, pages plein écran au-dessus)
/// pour verrouiller le retour arrière et la conservation de l'état.

final _rootKey = GlobalKey<NavigatorState>();

/// Simule un bloc singleton qui recharge (état « chargement » puis
/// « chargé ») pendant que la fiche est ouverte : la liste est détruite
/// puis recréée.
final _reloading = ValueNotifier<bool>(false);

class _Tab extends StatelessWidget {
  final String name;
  const _Tab(this.name);

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ValueListenableBuilder<bool>(
          valueListenable: _reloading,
          builder: (context, reloading, _) =>
              reloading ? const Text('loading') : _list(),
        ),
      );

  Widget _list() => ListView.builder(
          key: PageStorageKey<String>('tab-$name'),
          itemCount: 60,
          itemBuilder: (context, i) => SizedBox(
            height: 80,
            child: TextButton(
              onPressed: () => context.push('/manga/$i'),
              child: Text('$name item $i'),
            ),
          ),
        );
}

class _Detail extends StatelessWidget {
  final int id;
  const _Detail(this.id);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: ListView(
          children: [
            Text('detail $id'),
            TextButton(
              onPressed: () => context.push('/manga/${id + 100}'),
              child: Text('reco of $id'),
            ),
          ],
        ),
      );
}

GoRouter _router({String initialLocation = '/home'}) => GoRouter(
      navigatorKey: _rootKey,
      initialLocation: initialLocation,
      routes: [
        StatefulShellRoute(
          builder: (context, state, shell) => MainTabsBackScope(
            currentIndex: shell.currentIndex,
            onBackToHome: () => shell.goBranch(0),
            child: Scaffold(
              body: shell,
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: shell.currentIndex,
                onTap: shell.goBranch,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home), label: 'h'),
                  BottomNavigationBarItem(icon: Icon(Icons.book), label: 'l'),
                ],
              ),
            ),
          ),
          navigatorContainerBuilder: (context, shell, children) =>
              MainTabsPager(shell: shell, children: children),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/home', builder: (_, __) => const _Tab('home')),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/library',
                builder: (_, __) => const _Tab('library'),
              ),
            ]),
          ],
        ),
        GoRoute(
          path: '/manga/:id',
          builder: (_, state) =>
              _Detail(int.parse(state.pathParameters['id']!)),
        ),
      ],
    );

Future<GoRouter> _pump(WidgetTester tester, {String initial = '/home'}) async {
  final router = _router(initialLocation: initial);
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  ));
  await tester.pumpAndSettle();
  return router;
}

double _offsetOf(WidgetTester tester, String key) => tester
    .state<ScrollableState>(find.descendant(
      of: find.byKey(PageStorageKey<String>(key)),
      matching: find.byType(Scrollable),
    ))
    .position
    .pixels;

void main() {
  testWidgets('accueil défilé → fiche → retour : même position', (
    tester,
  ) async {
    await _pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    final before = _offsetOf(tester, 'tab-home');
    expect(before, greaterThan(1000));

    await tester.tap(find.text('home item 16'));
    await tester.pumpAndSettle();
    expect(find.text('detail 16'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('home item 16'), findsOneWidget);
    expect(_offsetOf(tester, 'tab-home'), before);
  });

  testWidgets('liste rechargée pendant la fiche : même position au retour', (
    tester,
  ) async {
    await _pump(tester);
    addTearDown(() => _reloading.value = false);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    final before = _offsetOf(tester, 'tab-home');

    await tester.tap(find.text('home item 16'));
    await tester.pumpAndSettle();
    // Rechargement du bloc pendant la fiche : liste détruite puis recréée.
    _reloading.value = true;
    await tester.pump();
    _reloading.value = false;
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(_offsetOf(tester, 'tab-home'), before);
  });

  testWidgets('fiche → reco → reco : chaque retour revient d\'un cran', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('home item 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('reco of 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('reco of 101'));
    await tester.pumpAndSettle();
    expect(find.text('detail 201'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('detail 101'), findsOneWidget);
    // Retour Android (bouton / geste).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('detail 1'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('home item 1'), findsOneWidget);
  });

  testWidgets('retour Android sur un onglet : accueil, pas de sortie', (
    tester,
  ) async {
    final router = await _pump(tester, initial: '/library');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/home');
  });

  testWidgets('fiche ouverte par lien direct : flèche retour → accueil', (
    tester,
  ) async {
    final router = await _pump(tester, initial: '/manga/7');
    expect(find.text('detail 7'), findsOneWidget);
    // Une flèche, pas une maison : l'utilisateur doit reconnaître « retour ».
    expect(find.byType(BackButtonIcon), findsOneWidget);
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/home');
    expect(find.text('home item 0'), findsOneWidget);
  });
}
