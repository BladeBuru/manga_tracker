import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/core/theme/app_theme.dart';
import 'package:mangatracker/features/manga/widgets/detail_reading_progress.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// « Où j'en suis » en tête de la fiche : « Chap. 120 / 150 », barre,
/// « Prochain : 121 » ; total inconnu → « 120 chapitres lus » ; tout lu →
/// « À jour ».
Widget _app(
  Widget child, {
  Locale locale = const Locale('fr'),
  double textScale = 1,
}) =>
    MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

double? _barValue(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
    .value;

void main() {
  testWidgets('dernier lu / total + prochain chapitre + barre', (tester) async {
    await tester.pumpWidget(_app(
      const DetailReadingProgress(readChapters: 120, totalChapters: 150),
    ));

    expect(find.text('Chap. 120 / 150'), findsOneWidget);
    expect(find.text('Prochain : 121'), findsOneWidget);
    expect(_barValue(tester), closeTo(0.8, 0.001));
    expect(
      find.bySemanticsLabel(RegExp('120 sur 150 chapitres lus')),
      findsOneWidget,
    );
  });

  testWidgets('total inconnu → « 120 chapitres lus », sans barre',
      (tester) async {
    await tester.pumpWidget(_app(
      const DetailReadingProgress(readChapters: 120, totalChapters: 0),
    ));

    expect(find.text('120 chapitres lus'), findsOneWidget);
    expect(find.text('Prochain : 121'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('rien de lu → premier chapitre proposé', (tester) async {
    await tester.pumpWidget(_app(
      const DetailReadingProgress(readChapters: 0, totalChapters: 150),
    ));

    expect(find.text('Aucun chapitre lu'), findsOneWidget);
    expect(find.text('Prochain : 1'), findsOneWidget);
    expect(_barValue(tester), 0);
  });

  testWidgets('tout lu → « À jour » au lieu du prochain chapitre',
      (tester) async {
    await tester.pumpWidget(_app(
      const DetailReadingProgress(readChapters: 150, totalChapters: 150),
    ));

    expect(find.text('Chap. 150 / 150'), findsOneWidget);
    expect(find.text('À jour'), findsOneWidget);
    expect(find.textContaining('Prochain'), findsNothing);
    expect(_barValue(tester), 1);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('320 dp, texte ×1,3 : sans débordement (${locale.languageCode})',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(
        const DetailReadingProgress(readChapters: 1024, totalChapters: 1100),
        locale: locale,
        textScale: 1.3,
      ));

      expect(tester.takeException(), isNull);
      final l10n = lookupAppLocalizations(locale);
      expect(find.text(l10n.detailProgressCount(1024, 1100)), findsOneWidget);
      expect(find.text(l10n.detailProgressNext(1025)), findsOneWidget);
    });
  }
}
