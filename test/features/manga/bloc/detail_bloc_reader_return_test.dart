import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/cache_helper_service.dart';
import 'package:mangatracker/core/services/connectivity_service.dart';
import 'package:mangatracker/core/services/offline_cache_service.dart';
import 'package:mangatracker/features/library/services/chapter_progress.service.dart';
import 'package:mangatracker/features/library/services/chapter_progress_result.dart';
import 'package:mangatracker/features/library/services/chapter_report.service.dart';
import 'package:mangatracker/features/library/services/library.service.dart';
import 'package:mangatracker/features/manga/bloc/detail_bloc.dart';
import 'package:mangatracker/features/manga/bloc/detail_event.dart';
import 'package:mangatracker/features/manga/bloc/detail_state.dart';
import 'package:mangatracker/features/manga/dto/manga_detail.dto.dart';
import 'package:mangatracker/features/manga/dto/manga_quick_view.dto.dart';
import 'package:mangatracker/features/manga/dto/reading_status.enum.dart';
import 'package:mangatracker/features/manga/services/manga.service.dart';
import 'package:mocktail/mocktail.dart';

class _MockMangaService extends Mock implements MangaService {}

class _MockLibraryService extends Mock implements LibraryService {}

class _MockCacheHelperService extends Mock implements CacheHelperService {}

class _MockConnectivityService extends Mock implements ConnectivityService {}

class _MockChapterProgressService extends Mock
    implements ChapterProgressService {}

const muId = 151;

MangaDetailDto _detail() => MangaDetailDto(
      muId: muId,
      title: 'Solo Leveling',
      year: '2018',
      rating: '9.1',
      totalChapters: 200,
    );

MangaQuickViewDto _entry(int read) => MangaQuickViewDto(
      muId: muId,
      title: 'Solo Leveling',
      year: '2018',
      rating: '9.1',
      readChapters: read,
      totalChapters: 200,
      readingStatus: ReadingStatus.reading,
    );

int? _readOf(DetailState state) =>
    (state as DetailLoaded).mangaDetail.readChaptersCount;

/// Bug « Lire en ligne rouvre l'ancien chapitre » (2026-12-07).
///
/// Fiche ouverte à 119 lus → « Lire en ligne » ouvre le 120 → lecture
/// jusqu'au 125 (le lecteur enregistre 120…124) → retour sur la fiche →
/// « Lire en ligne » rouvrait le **120**. Le lecteur enregistrait par
/// `LibraryService` sans prévenir la fiche ; seul le rechargement lancé au
/// retour pouvait la mettre à jour, et il relisait une valeur en retard
/// (écriture encore en vol, file hors ligne, cache). Il fallait tirer pour
/// rafraîchir.
void main() {
  late _MockMangaService mangaService;
  late _MockLibraryService libraryService;
  late _MockCacheHelperService cacheHelper;
  late _MockConnectivityService connectivity;
  late _MockChapterProgressService progress;
  late StreamController<bool> connectivityController;
  late StreamController<ChapterProgressChange> changes;

  /// Ce que renvoie la bibliothèque (serveur, ou cache hors ligne).
  var serverRead = 119;

  setUpAll(() {
    registerFallbackValue(ReadingStatus.reading);
  });

  setUp(() {
    mangaService = _MockMangaService();
    libraryService = _MockLibraryService();
    cacheHelper = _MockCacheHelperService();
    connectivity = _MockConnectivityService();
    progress = _MockChapterProgressService();
    connectivityController = StreamController<bool>.broadcast();
    changes = StreamController<ChapterProgressChange>.broadcast();
    serverRead = 119;

    when(() => connectivity.connectivityStream)
        .thenAnswer((_) => connectivityController.stream);
    when(() => connectivity.isConnected).thenReturn(true);
    when(() => progress.changes).thenAnswer((_) => changes.stream);
    when(() => cacheHelper.getOfflineQueue())
        .thenAnswer((_) async => <OfflineAction>[]);
    when(() => cacheHelper.getCachedMangaDetail(any()))
        .thenAnswer((_) async => _detail());
    when(() => cacheHelper.loadMangaDetail(
          muId: any(named: 'muId'),
          networkCall: any(named: 'networkCall'),
        )).thenAnswer((invocation) async {
      final call = invocation.namedArguments[#networkCall]
          as Future<MangaDetailDto> Function();
      return call();
    });
    when(() => mangaService.getMangaDetail(any()))
        .thenAnswer((_) async => _detail());
    when(() => libraryService.getLibraryEntry(any()))
        .thenAnswer((_) async => _entry(serverRead));
    when(() => libraryService.updateMangaStatus(any(), any()))
        .thenAnswer((_) async => true);

    getIt.registerSingleton<MangaService>(mangaService);
    getIt.registerSingleton<LibraryService>(libraryService);
    getIt.registerSingleton<ChapterReportService>(
        _MockChapterReportService());
    getIt.registerSingleton<CacheHelperService>(cacheHelper);
    getIt.registerSingleton<ConnectivityService>(connectivity);
  });

  tearDown(() async {
    await connectivityController.close();
    await changes.close();
    await getIt.reset();
  });

  Future<DetailBloc> loadedBloc() async {
    final bloc = DetailBloc(progressService: progress);
    addTearDown(bloc.close);
    bloc.add(const LoadMangaDetail(muId));
    await bloc.stream.firstWhere((s) => s is DetailLoaded && !s.isStale);
    expect(_readOf(bloc.state), 119);
    return bloc;
  }

  /// Rechargement du retour (ou tiré pour rafraîchir) mené à son terme.
  Future<void> refreshAndSettle(DetailBloc bloc) async {
    bloc.add(const RefreshMangaDetail());
    await bloc.stream.firstWhere((s) => s is DetailLoaded && !s.isStale);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  void readerCommits(int chapter) => changes.add(ChapterProgressChange(
        muId: muId,
        readChapters: chapter,
        fromReader: true,
      ));

  test(
      'retour du lecteur alors que le serveur répond encore 119 '
      '→ la fiche affiche 124, sans tirer pour rafraîchir', () async {
    final bloc = await loadedBloc();

    // Le lecteur termine 120…124 pendant que la fiche est dessous.
    for (var chapter = 120; chapter <= 124; chapter++) {
      readerCommits(chapter);
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(_readOf(bloc.state), 124,
        reason: 'la fiche doit refléter le lecteur dès son retour');

    // Rechargement du retour : l'écriture du 124 est encore en vol (ou en
    // file hors ligne) — la bibliothèque répond toujours 119.
    await refreshAndSettle(bloc);
    expect(_readOf(bloc.state), 124,
        reason: 'avant : le rechargement réaffichait 119 → « Lire en '
            'ligne » rouvrait le 120');
  });

  test('écriture du lecteur qui aboutit APRÈS le rechargement du retour',
      () async {
    final bloc = await loadedBloc();
    await refreshAndSettle(bloc); // retour : serveur encore à 119
    expect(_readOf(bloc.state), 119);

    serverRead = 124;
    readerCommits(124); // l'enregistrement en vol aboutit
    await bloc.stream.firstWhere((s) => s is DetailLoaded && _readOf(s) == 124);
  });

  test('le serveur plus avancé que le lecteur l\'emporte', () async {
    final bloc = await loadedBloc();
    readerCommits(124);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    serverRead = 130; // lu ailleurs entre-temps
    await refreshAndSettle(bloc);
    expect(_readOf(bloc.state), 130);
  });

  test('un chapitre annoncé en retard ne fait jamais reculer la fiche',
      () async {
    final bloc = await loadedBloc();
    readerCommits(124);
    readerCommits(122);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(_readOf(bloc.state), 124);
  });

  test('un tap explicite sur un chapitre plus bas reste la vérité', () async {
    when(() => progress.save(
          any(),
          any(),
          autoReportIfAboveTotal: any(named: 'autoReportIfAboveTotal'),
          addToLibraryIfMissing: any(named: 'addToLibraryIfMissing'),
          origin: any(named: 'origin'),
        )).thenAnswer((_) async => const ChapterProgressSaved());
    final bloc = await loadedBloc();
    readerCommits(124);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    bloc.add(const SaveChapterProgress(muId, 110));
    await bloc.stream.firstWhere((s) => s is DetailLoaded && _readOf(s) == 110);
    serverRead = 110;
    await refreshAndSettle(bloc);
    expect(_readOf(bloc.state), 110);
  });

  test('progression corrigée ailleurs (lecture partagée) → valeur serveur',
      () async {
    final bloc = await loadedBloc();
    readerCommits(124);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    serverRead = 100;
    changes.add(ChapterProgressChange(
        muId: muId, readChapters: 100, origin: Object()));
    await bloc.stream.firstWhere((s) => s is DetailLoaded && _readOf(s) == 100);
  });

  test('annonce du lecteur pour un autre titre ignorée', () async {
    final bloc = await loadedBloc();
    changes.add(const ChapterProgressChange(
        muId: 999, readChapters: 300, fromReader: true));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(_readOf(bloc.state), 119);
  });
}

class _MockChapterReportService extends Mock implements ChapterReportService {}
