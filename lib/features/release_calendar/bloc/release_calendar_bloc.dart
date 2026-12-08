import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mangatracker/core/network/failure_classifier.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/connectivity_service.dart';
import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';
import 'package:mangatracker/features/release_calendar/services/release_calendar.service.dart';

part 'release_calendar_event.dart';
part 'release_calendar_state.dart';

/// BLoC de la page « Calendrier des sorties » — une instance par ouverture.
///
/// Offline-first : le dernier calendrier en cache s'affiche aussitôt, le
/// réseau le remplace ; sur échec (tous modes, `classifyFailure`), le cache
/// reste lisible.
class ReleaseCalendarBloc
    extends Bloc<ReleaseCalendarEvent, ReleaseCalendarState> {
  final ReleaseCalendarService _service;
  final bool Function() _isConnected;

  ReleaseCalendarBloc({
    ReleaseCalendarService? service,
    bool Function()? isConnected,
  }) : _service = service ?? getIt<ReleaseCalendarService>(),
       _isConnected = isConnected ?? _deviceIsConnected,
       super(const ReleaseCalendarState()) {
    on<LoadReleaseCalendar>(_onLoad);
    on<RefreshReleaseCalendar>(_onRefresh);
  }

  Future<void> _onLoad(
    LoadReleaseCalendar event,
    Emitter<ReleaseCalendarState> emit,
  ) async {
    final cached = await _service.readCache();
    if (cached != null) {
      emit(
        ReleaseCalendarState(
          status: ReleaseCalendarStatus.loaded,
          calendar: cached,
          isOffline: !_isConnected(),
        ),
      );
    } else {
      emit(const ReleaseCalendarState(status: ReleaseCalendarStatus.loading));
    }
    await _fetch(emit, fallback: cached);
  }

  Future<void> _onRefresh(
    RefreshReleaseCalendar event,
    Emitter<ReleaseCalendarState> emit,
  ) async {
    try {
      await _fetch(emit, fallback: state.calendar);
    } finally {
      final completer = event.completer;
      if (completer != null && !completer.isCompleted) completer.complete();
    }
  }

  Future<void> _fetch(
    Emitter<ReleaseCalendarState> emit, {
    ReleaseCalendarDto? fallback,
  }) async {
    try {
      final calendar = await _service.fetch();
      await _service.saveCache(calendar);
      emit(
        ReleaseCalendarState(
          status: ReleaseCalendarStatus.loaded,
          calendar: calendar,
        ),
      );
    } catch (e) {
      final mode = classifyFailure(e);
      final shown = fallback ?? await _service.readCache();
      emit(
        ReleaseCalendarState(
          status:
              shown != null
                  ? ReleaseCalendarStatus.loaded
                  : ReleaseCalendarStatus.failure,
          calendar: shown,
          isOffline: showsOfflineIndicator(mode),
          requiresReauth: requiresReauthPrompt(mode),
          error: shown == null ? e : null,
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
