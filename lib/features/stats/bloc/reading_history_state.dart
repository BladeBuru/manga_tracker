part of 'reading_history_bloc.dart';

enum ReadingHistoryStatus { initial, loading, loaded, failure }

/// État de la page historique : une seule classe pour garder la liste
/// affichée pendant la pagination et le repli sur le cache.
class ReadingHistoryState extends Equatable {
  final ReadingHistoryStatus status;
  final List<ReadingHistoryItemDto> items;

  /// Curseur de la page suivante ; `null` = fin (ou hors ligne).
  final String? nextCursor;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  /// « Ces données viennent du cache » — ré-évalué à chaque échec.
  final bool isOffline;

  /// Session refusée : invitation non bloquante, cache affiché dessous.
  final bool requiresReauth;

  /// Échec du premier chargement sans cache.
  final Object? error;

  const ReadingHistoryState({
    this.status = ReadingHistoryStatus.initial,
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.isOffline = false,
    this.requiresReauth = false,
    this.error,
  });

  bool get hasMore => nextCursor != null;

  ReadingHistoryState copyWith({
    ReadingHistoryStatus? status,
    List<ReadingHistoryItemDto>? items,
    String? Function()? nextCursor,
    bool? isLoadingMore,
    bool? loadMoreFailed,
    bool? isOffline,
  }) {
    return ReadingHistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      nextCursor: nextCursor != null ? nextCursor() : this.nextCursor,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      isOffline: isOffline ?? this.isOffline,
      requiresReauth: requiresReauth,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    nextCursor,
    isLoadingMore,
    loadMoreFailed,
    isOffline,
    requiresReauth,
    error,
  ];
}
