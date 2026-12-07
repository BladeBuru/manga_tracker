import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mangatracker/l10n/app_localizations.dart';
import 'package:mangatracker/core/router/app_router.dart';
import 'package:mangatracker/features/download/models/downloaded_chapter.model.dart';
import 'package:mangatracker/features/download/services/download_manager_service.dart';
import 'package:mangatracker/features/library/services/chapter_log.service.dart';
import 'package:mangatracker/features/library/services/library.service.dart';
import 'package:mangatracker/features/library/services/chapter_progress.service.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mangatracker/features/reader/utils/reading_progress_helper.dart';
import 'package:mangatracker/features/reader/utils/reading_constants.dart';
import 'package:mangatracker/features/reader/utils/offline_html_sanitizer.dart';
import 'package:mangatracker/features/reader/services/chapter_commit_policy.dart';
import 'package:mangatracker/features/reader/services/scroll_position_service.dart';
import 'package:mangatracker/features/reader/widgets/reader_bar_controller.dart';
import 'package:mangatracker/features/reader/widgets/reader_auto_hide_bar.dart';
import 'package:mangatracker/features/reader/widgets/reader_chapter_title.dart';
import 'package:mangatracker/features/reader/widgets/chapter_completion_dialog.dart';

/// Vue pour lire un chapitre téléchargé hors ligne
class OfflineReaderView extends StatefulWidget {
  final int muId;
  final int chapterNumber;
  final String mangaTitle;

  const OfflineReaderView({
    super.key,
    required this.muId,
    required this.chapterNumber,
    required this.mangaTitle,
  });

  @override
  State<OfflineReaderView> createState() => _OfflineReaderViewState();
}

class _OfflineReaderViewState extends State<OfflineReaderView>
    with WidgetsBindingObserver {
  /// Barre du haut : hauteur révélée, pilotée par le défilement (logique
  /// pure : `ReaderBarVisibility`). Seule la barre se reconstruit.
  final ReaderBarController _barVisibility = ReaderBarController();

  final DownloadManagerService _downloadManager = DownloadManagerService();
  final LibraryService _libraryService = getIt<LibraryService>();
  final ChapterLogService _chapterLogService = getIt<ChapterLogService>();
  final ScrollPositionService _scrollPosition = getIt<ScrollPositionService>();
  DownloadedChapter? _chapter;

  /// HTML du chapitre, lu et nettoyé UNE fois au chargement : il était relu
  /// et re-nettoyé à chaque reconstruction (la sauvegarde de position en
  /// provoque une toutes les 2 s).
  String? _html;

  /// Dossier du chapitre (base des images locales).
  String? _htmlDir;
  List<DownloadedChapter> _allChapters = [];
  bool _isLoading = true;
  int _currentImageIndex = 0;
  InAppWebViewController? _webViewController;
  Timer? _scrollSaveTimer;
  bool _hasSavedProgress = false;

  // Même politique que le lecteur en ligne : « chapitres lus » = dernier
  // chapitre TERMINÉ. Arriver sur un chapitre ne le marque jamais comme lu.
  static const _commitPolicy = ChapterCommitPolicy();

  // Garde de réentrance : un double appui sur « retour » ne doit pas empiler
  // deux modales de fin de chapitre.
  bool _exitFlowRunning = false;

  @override
  void initState() {
    super.initState();
    // Cycle de vie : sauvegarder la position quand l'app passe en
    // arrière-plan, sinon la lecture reprend au dernier tick du timer.
    WidgetsBinding.instance.addObserver(this);
    _loadChapter();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollSaveTimer?.cancel();
    _saveScrollPosition(immediate: true);
    _barVisibility.dispose();
    // NE PLUS enregistrer le chapitre ici : `dispose()` ne peut rien
    // demander à l'utilisateur, et un chapitre atteint à 85 % n'est pas un
    // chapitre fini. La question est posée par la modale de sortie
    // (`_handleExitRequest`), comme dans le lecteur en ligne.
    super.dispose();
  }

  /// Sauvegarde la position de lecture quand l'app passe en arrière-plan.
  /// Aucun chapitre n'est enregistré en silence : passer en arrière-plan ne
  /// prouve pas qu'un chapitre est terminé.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(_saveScrollPosition(immediate: true));
    }
  }




  /// Enregistre [chapter] comme TERMINÉ.
  ///
  /// N'est appelée que sur une affirmation explicite de l'utilisateur (modale
  /// de fin de chapitre) ou sur un passage au chapitre suivant : ce lecteur
  /// enregistrait auparavant en silence dès 85 % de défilement, sans rien
  /// demander — l'utilisateur se retrouvait avec des chapitres « lus » qu'il
  /// n'avait pas finis.
  ///
  /// Les deux appelants sont des gestes de l'utilisateur (réponse « oui » à
  /// la modale, appui sur le chapitre suivant téléchargé) — jamais une
  /// détection automatique : au-delà du total connu, on signale comme sur la
  /// fiche au lieu de perdre la progression. Un refus n'est plus compté
  /// comme enregistré, et il est annoncé.
  Future<void> _commitChapter(int chapter) async {
    if (_hasSavedProgress) return;
    final messenger = mounted ? ScaffoldMessenger.maybeOf(context) : null;
    final failureMessage =
        mounted ? AppLocalizations.of(context)?.errorUpdatingChapter : null;
    var saved = false;
    try {
      saved = await _libraryService.saveChapterProgress(
        widget.muId,
        chapter,
        autoReportIfAboveTotal: true,
      );
    } catch (e) {
      debugPrint('⚠️ Erreur lors de la sauvegarde de la progression: $e');
    }
    if (!saved) {
      if (failureMessage != null) {
        messenger?.showSnackBar(SnackBar(content: Text(failureMessage)));
      }
      return;
    }
    _hasSavedProgress = true;
    // Même règle que le lecteur en ligne : la fiche dessous l'apprend tout
    // de suite, sans dépendre du rechargement lancé au retour.
    ChapterProgressService.announceFromReader(widget.muId, chapter);
    // Journal additif (Stats v2) — fire-and-forget, cf. RETRO-015.
    unawaited(
      _chapterLogService
          .recordChapterLog(widget.muId, chapterNumber: chapter)
          .then((_) {}, onError: (Object e) {
        debugPrint('⚠️ chapterLog offline: $e');
      }),
    );
  }

  /// Mesure « suis-je proche de la fin ? » bornée dans le temps, pour qu'un
  /// retour ne paraisse jamais figé si la page ne répond pas.
  Future<bool> _isNearEndOfChapter() async {
    try {
      return await ReadingProgressHelper.isNearEndOfChapter(_webViewController)
          .timeout(kNearEndMeasureTimeout, onTimeout: () => false);
    } catch (e) {
      debugPrint('⚠️ Mesure de fin de chapitre impossible: $e');
      return false;
    }
  }

  /// Sortie du lecteur : même comportement que le lecteur en ligne — on
  /// sauvegarde la position, puis on demande « Avez-vous fini le chapitre
  /// N ? » si la lecture est proche de la fin. Protégée contre la réentrance.
  Future<void> _handleExitRequest() async {
    if (_exitFlowRunning) return;
    _exitFlowRunning = true;
    try {
      await _saveScrollPosition(immediate: true);

      final exit = _commitPolicy.onExit(
        currentChapter: widget.chapterNumber,
        // Ce lecteur ne connaît pas le pointeur serveur : `_hasSavedProgress`
        // suffit à ne pas reposer la question deux fois dans la même session.
        lastCommitted: _hasSavedProgress ? widget.chapterNumber : 0,
        isNearEnd: await _isNearEndOfChapter(),
      );

      final chapter = exit.askUserToCommitChapter;
      if (chapter != null && mounted) {
        final answer =
            await ChapterCompletionDialog.show(context, chapter: chapter);
        if (_commitPolicy.resolveAnswer(answer: answer, chapter: chapter) !=
            null) {
          await _commitChapter(chapter);
        }
      }
    } finally {
      _exitFlowRunning = false;
      if (mounted) Navigator.of(context).pop();
    }
  }

  /// Sauvegarde la position de scroll actuelle
  ///
  /// Les pixels restent dans le chapitre téléchargé (fidèles sur CET
  /// appareil) ; le pourcentage part au serveur, pour qu'un chapitre lu hors
  /// connexion se retrouve lui aussi sur une tablette. [immediate] force
  /// l'envoi sans attendre la fenêtre de throttle (sortie, arrière-plan).
  Future<void> _saveScrollPosition({bool immediate = false}) async {
    if (_webViewController == null || _chapter == null) return;
    
    try {
      final scrollPosition = await ReadingProgressHelper.getScrollPosition(_webViewController);
      
      if (scrollPosition != null && scrollPosition > 0) {
        // Mettre à jour le chapitre avec la nouvelle position de scroll
        final updatedChapter = _chapter!.copyWith(scrollPosition: scrollPosition);
        await _downloadManager.addDownloadedChapter(updatedChapter);
        setState(() {
          _chapter = updatedChapter;
        });
      }
      // Part aussi au serveur, en pourcentage : un chapitre lu hors connexion
      // doit se retrouver sur une tablette comme les autres. Jamais bloquant.
      unawaited(_scrollPosition.reportPositionOnly(
        _webViewController!,
        widget.muId,
        _chapter!.chapterNumber.round(),
        immediate: immediate,
      ));
    } catch (e) {
      debugPrint('⚠️ Erreur lors de la sauvegarde de la position de scroll: $e');
    }
  }


  /// Restaure la position de scroll sauvegardée
  Future<void> _restoreScrollPosition() async {
    if (_webViewController == null || _chapter == null || _chapter!.scrollPosition == null) return;
    
    final scrollPosition = _chapter!.scrollPosition!;
    if (scrollPosition > 0) {
      await ReadingProgressHelper.restoreScrollPosition(_webViewController, scrollPosition);
    }
  }

  Future<void> _loadChapter() async {
    try {
      final chapters = await _downloadManager.getDownloadedChapters(widget.muId);
      _allChapters = chapters;
      
      final chapter = chapters.firstWhere(
        (c) => c.chapterNumber == widget.chapterNumber,
        orElse: () => chapters.first,
      );

      String? html;
      String? htmlDir;
      final htmlPath = chapter.htmlPath;
      if (htmlPath != null) {
        final file = File(htmlPath);
        if (await file.exists()) {
          html = OfflineHtmlSanitizer.sanitize(await file.readAsString());
          htmlDir = file.parent.path;
        }
      }
      if (!mounted) return;
      setState(() {
        _chapter = chapter;
        _html = html;
        _htmlDir = htmlDir;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('⚠️ Erreur lors du chargement du chapitre: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  int? _getNextChapterNumber() {
    final currentIndex = _allChapters.indexWhere((c) => c.chapterNumber == widget.chapterNumber);
    if (currentIndex >= 0 && currentIndex < _allChapters.length - 1) {
      return _allChapters[currentIndex + 1].chapterNumber;
    }
    return null;
  }

  int? _getPreviousChapterNumber() {
    final currentIndex = _allChapters.indexWhere((c) => c.chapterNumber == widget.chapterNumber);
    if (currentIndex > 0) {
      return _allChapters[currentIndex - 1].chapterNumber;
    }
    return null;
  }

  /// Navigation entre chapitres téléchargés.
  ///
  /// `pushReplacement` contourne la modale de sortie : c'est voulu, la
  /// question serait redondante. La règle de progression est appliquée ici
  /// par la même politique — passer au chapitre SUIVANT enregistre le
  /// chapitre courant (on vient de le finir) ; revenir en arrière ou sauter
  /// n'enregistre rien.
  Future<void> _navigateToChapter(int chapterNumber) async {
    final decision = _commitPolicy.onTransition(
      transition: chapterNumber == widget.chapterNumber + 1
          ? ChapterTransition.nextChapter
          : ChapterTransition.jumpBackward,
      newChapter: chapterNumber,
      previousChapter: widget.chapterNumber,
    );
    await _saveScrollPosition(immediate: true);
    final commit = decision.commitChapter;
    if (commit != null) {
      await _commitChapter(commit);
    }
    if (!mounted) return;
    context.pushReplacement(
      '/manga/${widget.muId}/read-offline?chapter=$chapterNumber',
      extra: OfflineReaderExtras(mangaTitle: widget.mangaTitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
              '${AppLocalizations.of(context)?.chapter ?? 'Chapitre'} ${widget.chapterNumber}'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_chapter == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
              '${AppLocalizations.of(context)?.chapter ?? 'Chapitre'} ${widget.chapterNumber}'),
        ),
        body: Center(
          child: Text(AppLocalizations.of(context)?.chapterNotFound ??
              'Chapitre non trouvé'),
        ),
      );
    }

    // Si on a un fichier HTML (lu au chargement), l'afficher dans un WebView
    final html = _html;
    final htmlDir = _htmlDir;
    if (html != null && htmlDir != null) {
        final nextChapter = _getNextChapterNumber();
        final previousChapter = _getPreviousChapterNumber();
        
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            unawaited(_handleExitRequest());
          },
          child: Scaffold(
          // Plein écran : la barre suit le défilement, au prorata (même
          // comportement que le lecteur en ligne).
          body: ReaderAutoHideBar(
            controller: _barVisibility,
            appBar: AppBar(
              title: ReaderChapterTitle(
                mangaTitle: widget.mangaTitle,
                chapterNumber: widget.chapterNumber,
              ),
            actions: [
              if (previousChapter != null)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _navigateToChapter(previousChapter),
                  tooltip: AppLocalizations.of(context)?.previousChapterTooltip ??
                      'Chapitre précédent',
                ),
              if (nextChapter != null)
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => _navigateToChapter(nextChapter),
                  tooltip: AppLocalizations.of(context)?.nextChapterTooltip ??
                      'Chapitre suivant',
                ),
            ],
          ),
          page: InAppWebView(
                initialData: InAppWebViewInitialData(
                  data: html,
                  mimeType: 'text/html',
                  encoding: 'utf-8',
                  baseUrl: WebUri('file://$htmlDir/'),
                ),
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  domStorageEnabled: true,
                  useHybridComposition: true,
                  allowsInlineMediaPlayback: true,
                  mediaPlaybackRequiresUserGesture: false,
                  cacheEnabled: true,
                  clearCache: false,
                  // Utiliser les mêmes paramètres que le ReaderWebView en ligne
                  // Pas de paramètres de zoom spécifiques - laisser le WebView gérer naturellement
                ),
                onWebViewCreated: (controller) async {
                  _webViewController = controller;
                },
                onScrollChanged: (controller, x, y) {
                  _barVisibility.onScroll(y);
                },
                onLoadStop: (controller, url) async {
                  // Attendre que le DOM soit prêt
                  await Future.delayed(const Duration(milliseconds: 200));
                  
                  // Restaurer la position de scroll après le chargement
                  await _restoreScrollPosition();
              
              // Configurer la sauvegarde périodique de la position de scroll
              _scrollSaveTimer?.cancel();
              _scrollSaveTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
                _saveScrollPosition();
              });
              
              // Ajouter un listener JavaScript pour le scroll
              await controller.evaluateJavascript(source: """
                (function() {
                  let scrollTimeout;
                  window.addEventListener('scroll', function() {
                    clearTimeout(scrollTimeout);
                    scrollTimeout = setTimeout(function() {
                      // La sauvegarde sera faite par le timer Dart
                    }, 100);
                  }, { passive: true });
                })();
              """); 
                },
                // Bloquer toutes les requêtes réseau pour forcer le mode hors ligne
                shouldOverrideUrlLoading: (controller, navigationAction) async {
              // Autoriser uniquement les URLs file://
              final url = navigationAction.request.url?.toString() ?? '';
              if (url.startsWith('file://')) {
                return NavigationActionPolicy.ALLOW;
              }
              // Bloquer toutes les autres requêtes (http://, https://)
              return NavigationActionPolicy.CANCEL;
                },
                // Bloquer les requêtes de ressources (images, CSS, JS) depuis Internet (Android)
                androidShouldInterceptRequest: (controller, request) async {
              final url = request.url.toString();
              // Autoriser uniquement les fichiers locaux
              if (url.startsWith('file://')) {
                return null; // Laisser passer les fichiers locaux
              }
              // Bloquer TOUTES les requêtes réseau, même si elles sont dans le cache
              // Cela empêche les scripts de pub et autres ressources externes de se charger
              return WebResourceResponse(
                data: Uint8List(0),
                statusCode: 403,
                reasonPhrase: 'Blocked - Offline Mode',
                headers: {'Content-Type': 'text/plain'},
              );
                },
                // Note: shouldOverrideUrlLoading gère déjà les navigations principales pour iOS et Android
                // androidShouldInterceptRequest gère les ressources pour Android
                // Pour iOS, shouldOverrideUrlLoading devrait suffire, mais on peut aussi injecter du JavaScript
                // pour bloquer les requêtes réseau au niveau du DOM
              ),
          ),
          ),
        );
    }

    // Fallback: afficher les images si disponibles
    if (_chapter!.imagePaths.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: ReaderChapterTitle(
            mangaTitle: widget.mangaTitle,
            chapterNumber: widget.chapterNumber,
          ),
        ),
        body: PageView.builder(
          itemCount: _chapter!.imagePaths.length,
          controller: PageController(initialPage: _currentImageIndex),
          onPageChanged: (index) {
            setState(() {
              _currentImageIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final imagePath = _chapter!.imagePaths[index];
            return Center(
              child: Image.file(
                File(imagePath),
                fit: BoxFit.contain,
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${AppLocalizations.of(context)?.chapter ?? 'Chapitre'} '
            '${widget.chapterNumber}'),
      ),
      body: Center(
        child: Text(AppLocalizations.of(context)?.readerNoContentAvailable ??
            'Aucun contenu disponible'),
      ),
    );
  }
}
