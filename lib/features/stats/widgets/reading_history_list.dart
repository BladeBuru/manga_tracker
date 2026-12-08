import 'package:flutter/material.dart';
import 'package:mangatracker/core/components/app_empty_state.dart';
import 'package:mangatracker/core/components/offline_banner.dart';
import 'package:mangatracker/core/components/session_rejected_banner.dart';
import 'package:mangatracker/core/router/navigation_helpers.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';
import 'package:mangatracker/features/stats/helpers/reading_history_grouping.dart';
import 'package:mangatracker/features/stats/widgets/reading_history_footer.dart';
import 'package:mangatracker/features/stats/widgets/reading_history_tile.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Historique complet : bandeaux d'état, lignes groupées par jour,
/// défilement infini (la page suivante est demandée à l'approche de la fin).
class ReadingHistoryList extends StatefulWidget {
  final List<ReadingHistoryItemDto> items;
  final bool isOffline;
  final bool requiresReauth;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;
  final ValueChanged<ReadingHistoryItemDto> onOpen;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;

  const ReadingHistoryList({
    super.key,
    required this.items,
    required this.isOffline,
    required this.requiresReauth,
    required this.hasMore,
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.onOpen,
    required this.onLoadMore,
    required this.onRefresh,
  });

  @override
  State<ReadingHistoryList> createState() => _ReadingHistoryListState();
}

class _ReadingHistoryListState extends State<ReadingHistoryList> {
  static const double _prefetchExtent = 400;
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_maybeLoadMore);
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(covariant ReadingHistoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAfterLayout();
  }

  /// Une page courte ne défile pas : sans ce contrôle, la suite ne serait
  /// jamais demandée sur grand écran.
  void _checkAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeLoadMore();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_controller.hasClients) return;
    if (widget.hasMore &&
        !widget.isLoadingMore &&
        !widget.loadMoreFailed &&
        _controller.position.extentAfter < _prefetchExtent) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = ReadingHistoryGrouping.flatten(
      widget.items,
      DateTime.now(),
    );
    final banners = <Widget>[
      if (widget.requiresReauth)
        SessionRejectedBanner(onReconnect: () => goToLogin(context))
      else if (widget.isOffline)
        const OfflineBanner(),
    ];
    final showFooter = widget.hasMore || widget.loadMoreFailed;
    final count =
        banners.length +
        (entries.isEmpty ? 1 : entries.length) +
        (showFooter ? 1 : 0);
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.m,
          AppSpacing.l,
        ),
        itemCount: count,
        itemBuilder: (context, index) {
          if (index < banners.length) return banners[index];
          final i = index - banners.length;
          if (entries.isEmpty && i == 0) {
            return AppEmptyState(
              icon: Icons.history_outlined,
              title: l10n.readingHistoryEmptyTitle,
              subtitle: l10n.readingHistoryEmptySubtitle,
            );
          }
          if (i >= entries.length) {
            return ReadingHistoryFooter(
              failed: widget.loadMoreFailed,
              onRetry: widget.onLoadMore,
            );
          }
          return switch (entries[i]) {
            final ReadingHistoryDayHeader h => ReadingHistoryDayLabel(
              header: h,
            ),
            ReadingHistoryItemEntry(:final item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: ReadingHistoryTile(
                key: ValueKey(item.id),
                item: item,
                onTap: item.muId > 0 ? () => widget.onOpen(item) : null,
              ),
            ),
          };
        },
      ),
    );
  }
}
