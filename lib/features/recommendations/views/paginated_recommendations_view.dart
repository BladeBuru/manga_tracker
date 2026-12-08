import 'package:flutter/material.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/offline_cache_service.dart';
import 'package:mangatracker/core/theme/app_breakpoints.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/manga/dto/manga_quick_view.dto.dart';
import 'package:mangatracker/features/manga/services/recommendation.service.dart';
import 'package:mangatracker/features/manga/widgets/manga_card.dart';
import 'package:mangatracker/features/recommendations/recommendations_paging.dart';
import 'package:mangatracker/features/recommendations/widgets/dismiss_recommendation_tip.dart';
import 'package:mangatracker/features/recommendations/widgets/dismissible_recommendation_card.dart';
import 'package:mangatracker/features/recommendations/widgets/recommendations_segmented_toggle.dart';
import 'package:mangatracker/l10n/app_localizations.dart';
import 'package:mangatracker/core/components/app_back_button.dart';

/// Page paginée des recommandations personnalisées.
///
/// Appelle `GET /recommendations?limit&offset` au fil du scroll : dès que
/// l'utilisateur approche du bas (< 500 px), la page suivante est chargée.
/// Stop quand l'API renvoie une page incomplète (`length < pageSize`).
///
/// Distincte de [RecommendationsByGenreView] (carrousels segmentés) :
/// ici on présente un flux unique trié par score décroissant. Pour la
/// navigation par genre, action « Par genre » dans l'AppBar.
class PaginatedRecommendationsView extends StatefulWidget {
  const PaginatedRecommendationsView({super.key});

  @override
  State<PaginatedRecommendationsView> createState() =>
      _PaginatedRecommendationsViewState();
}

class _PaginatedRecommendationsViewState
    extends State<PaginatedRecommendationsView> {
  /// Taille de page **partagee avec l'accueil** : les deux ecrans doivent
  /// demander la meme page canonique, sinon le serveur renvoie deux
  /// classements differents (cf. `recommendations_paging.dart`).
  static const int _pageSize = kRecommendationsPageSize;
  static const double _loadThresholdPx = 500.0;

  final List<MangaQuickViewDto> _items = [];
  int _offset = 0;
  bool _loading = false;
  bool _hasMore = true;

  /// Cold start (hotfix-v0-10-1 US-5) : bibliothèque vide → les recos
  /// affichées sont le top communauté (backend) → bandeau d'accueil pour
  /// l'expliquer. Heuristique : cache local de la bibliothèque.
  bool _libraryEmpty = false;

  @override
  void initState() {
    super.initState();
    _detectColdStart();
    _loadMore();
  }

  Future<void> _detectColdStart() async {
    final library = await getIt<OfflineCacheService>().getCachedLibrary();
    if (!mounted) return;
    setState(() => _libraryEmpty = library == null || library.isEmpty);
  }

  Future<void> _loadMore({bool forceRefresh = false}) async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    final page = await getIt<RecommendationService>()
        .getPersonalizedRecommendations(
          limit: _pageSize,
          offset: _offset,
          forceRefresh: forceRefresh,
        );
    if (!mounted) return;
    setState(() {
      _items.addAll(page);
      _offset += page.length;
      _hasMore = page.length == _pageSize;
      _loading = false;
    });
  }

  /// « Tirer pour rafraichir » : contourne le cache local de la premiere
  /// page. Depuis que cette page partage la page canonique de l'accueil, le
  /// cache est presque toujours frais (TTL 2 h) — sans ce contournement le
  /// geste n'aurait plus aucun effet visible.
  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _offset = 0;
      _hasMore = true;
    });
    await _loadMore(forceRefresh: true);
  }

  bool _onScrollNotification(ScrollNotification n) {
    if (n.metrics.extentAfter < _loadThresholdPx && !_loading && _hasMore) {
      _loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          l10n?.recommendationsAllTitle ?? 'Toutes les recommandations',
        ),
        // **Fix 2026-05-19** : `IconButton(category_outlined)` retiré.
        // Le toggle "Tout / Par genre" est maintenant un segmented control
        // V1 sous l'AppBar (cf. `_buildBody`).
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // **Fix 2026-05-19** : 3 cols sur mobile (au lieu de 2) → cards
          // plus compactes, alignées sur la grille library V1 et le mockup
          // design source (3 cols repeat).
          // Responsive (audit 2026-06-12) : calcul local 1200/800/600 remplacé
          // par AppBreakpoints.gridColumns (même résultat, source unique).
          final cols = AppBreakpoints.of(constraints.maxWidth).gridColumns;
          return Column(
            children: [
              const RecommendationsSegmentedToggle(
                current: RecommendationsMode.all,
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScrollNotification,
                    child: _buildBody(cols, l10n),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(int cols, AppLocalizations? l10n) {
    if (_items.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          if (_libraryEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: _ColdStartBanner(l10n: l10n),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n?.recommendationsAllEmpty ??
                    'Pas encore de recommandations pour vous.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
        ],
      );
    }
    // Un seul chemin de rendu depuis l'ajout de l'astuce : deux en-tetes
    // optionnels (bandeau cold start, astuce d'usage) puis la grille.
    return CustomScrollView(
      key: const PageStorageKey<String>('recommendations-all'),
      slivers: [
        if (_libraryEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s + 4,
                AppSpacing.s + 4,
                AppSpacing.s + 4,
                0,
              ),
              child: _ColdStartBanner(l10n: l10n),
            ),
          ),
        const SliverToBoxAdapter(child: DismissRecommendationTip()),
        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: _buildGridSliver(cols),
        ),
      ],
    );
  }

  static const double _gridCrossSpacing = 10;

  /// Cellule calee sur la carte : cover 2:3 derivee de la largeur de
  /// colonne + bloc texte qui suit la taille de texte. L'ancien ratio fixe
  /// (0.62) donnait, sur un ecran de 320, une cellule plus courte que la
  /// cover de 160 : les titres debordaient sur la rangee suivante.
  Widget _buildGridSliver(int cols) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final coverHeight = MangaCard.coverHeightFor(
          MangaCard.gridCellWidth(
            constraints.crossAxisExtent,
            columns: cols,
            spacing: _gridCrossSpacing,
          ),
        );
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: _gridCrossSpacing,
            mainAxisSpacing: 14,
            mainAxisExtent:
                coverHeight +
                MangaCard.textBlockHeightFor(MediaQuery.textScalerOf(context)),
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildGridItem(context, index, coverHeight),
            childCount: _items.length + (_hasMore ? 1 : 0),
          ),
        );
      },
    );
  }

  Widget _buildGridItem(BuildContext context, int index, double coverHeight) {
    if (index >= _items.length) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final manga = _items[index];
    return DismissibleRecommendationCard(
      manga: manga,
      // Point d'entree explicite : seule cette page l'affiche (l'accueil et
      // la page par genre gardent leurs cartes nues).
      showDismissAction: true,
      coverHeight: coverHeight,
      onDismissed: _removeDismissed,
      // Annulation depuis le SnackBar : on recharge depuis le serveur plutot
      // que de reinserer a l'aveugle — le titre doit retrouver sa position
      // de score, pas atterrir en fin de liste.
      onRestored: (_) => _refresh(),
    );
  }

  /// Retire le titre ecarte de la liste deja chargee.
  ///
  /// `_offset` est decremente pour rester aligne sur ce que le serveur
  /// renverra : celui-ci exclut desormais ce titre, donc la fenetre de
  /// pagination glisse d'un cran. Sans ca, la page suivante sauterait un
  /// element.
  void _removeDismissed(num muId) {
    if (!mounted) return;
    setState(() {
      final removed = _items.length;
      _items.removeWhere((m) => m.muId == muId);
      if (_items.length < removed && _offset > 0) _offset -= 1;
    });
  }
}

/// Bandeau d'accueil cold start — bibliothèque vide, les recos affichées
/// sont le top communauté + pépites (hotfix-v0-10-1 US-5).
class _ColdStartBanner extends StatelessWidget {
  final AppLocalizations? l10n;

  const _ColdStartBanner({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.xxxl),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            size: 28,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.recommendationsColdStartTitle ??
                      'Découvre les mangas populaires',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n?.recommendationsColdStartSubtitle ??
                      'Ajoute tes premières lectures pour recevoir des '
                          'recommandations personnalisées',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
