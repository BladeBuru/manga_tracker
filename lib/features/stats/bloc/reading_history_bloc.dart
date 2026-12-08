import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mangatracker/core/network/failure_classifier.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/connectivity_service.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';
import 'package:mangatracker/features/stats/services/reading_history.service.dart';

part 'reading_history_event.dart';
part 'reading_history_state.dart';

/// BLoC de la page « Historique de lecture » — une instance par ouverture.
///
/// Offline-first, même schéma que le centre de notifications : la première
/// page en cache s'affiche aussitôt, le réseau la remplace ; sur échec, le
/// cache reste lisible (tous modes d'échec, `classifyFailure`) et la
/// pagination s'arrête là.
class ReadingHistoryBloc
    extends Bloc<ReadingHistoryEvent, ReadingHistoryState> {
  final ReadingHistoryService _service;
  final bool Function() _isConnected;

  ReadingHistoryBloc({
    ReadingHistoryService? service,
    bool Function()? isConnected,
  }) : _service = service ?? getIt<ReadingHistoryService>(),
       _isConnected = isConnected ?? _deviceIsConnected,
       super(const ReadingHistoryState()) {
    on<LoadReadingHistory>(_onLoad);
    on<RefreshReadingHistory>(_onRefresh);
    on<LoadMoreReadingHistory>(_onLoadMore);
  }

  Future<void> _onLoad(
    LoadReadingHistory event,
    Emitter<ReadingHistoryState> emit,
  ) async {
    final cached = await _service.readCache();
    if (cached != null) {
      emit(
        ReadingHistoryState(
          status: ReadingHistoryStatus.loaded,
          items: cached.items,
          isOffline: !_isConnected(),
        ),
      );
    } else {
      emit(state.copyWith(status: ReadingHistoryStatus.loading));
    }
    await _fetchFirstPage(emit, fallback: cached);
  }

  Future<void> _onRefresh(
    RefreshReadingHistory event,
    Emitter<ReadingHistoryState> emit,
  ) async {
    try {
      final shown =
          state.status == ReadingHistoryStatus.loaded
              ? ReadingHistoryPageDto(items: state.items)
              : null;
      await _fetchFirstPage(emit, fallback: shown);
    } finally {
      final completer = event.completer;
      if (completer != null && !completer.isCompleted) completer.complete();
    }
  }

  Future<void> _fetchFirstPage(
    Emitter<ReadingHistoryState> emit, {
    ReadingHistoryPageDto? fallback,
  }) async {
    try {
      final page = await _service.fetchPage();
      await _service.saveCache(page);
      emit(
        ReadingHistoryState(
          status: ReadingHistoryStatus.loaded,
          items: page.items,
          nextCursor: page.nextCursor,
        ),
      );
    } catch (e) {
      final mode = classifyFailure(e);
      final shown = fallback ?? await _service.readCache();
      emit(
        ReadingHistoryState(
          status:
              shown != null
                  ? ReadingHistoryStatus.loaded
                  : ReadingHistoryStatus.failure,
          items: shown?.items ?? const [],
          isOffline: showsOfflineIndicator(mode),
          requiresReauth: requiresReauthPrompt(mode),
          error: shown == null ? e : null,
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    LoadMoreReadingHistory event,
    Emitter<ReadingHistoryState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (cursor == null || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailed: false));
    try {
      final page = await _service.fetchPage(cursor: cursor);
      final known = state.items.map((i) => i.id).toSet();
      emit(
        state.copyWith(
          items: [
            ...state.items,
            ...page.items.where((i) => !known.contains(i.id)),
          ],
          nextCursor: () => page.nextCursor,
          isLoadingMore: false,
          isOffline: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          loadMoreFailed: true,
          isOffline: showsOfflineIndicator(classifyFailure(e)),
        ),
      );
    }
  }

  static bool _deviceIsConnected() {
    try {
      return getIt<ConnectivityService>().isConnected;
    } catch (_) {
      return true;
    }
  }
}
