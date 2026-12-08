part of 'release_calendar_bloc.dart';

enum ReleaseCalendarStatus { initial, loading, loaded, failure }

class ReleaseCalendarState extends Equatable {
  final ReleaseCalendarStatus status;

  /// Présent dès qu'un calendrier (réseau ou cache) est affichable.
  final ReleaseCalendarDto? calendar;

  /// « Ces données viennent du cache » — ré-évalué à chaque échec.
  final bool isOffline;

  /// Session refusée : invitation non bloquante, cache affiché dessous.
  final bool requiresReauth;

  /// Échec du premier chargement sans cache.
  final Object? error;

  const ReleaseCalendarState({
    this.status = ReleaseCalendarStatus.initial,
    this.calendar,
    this.isOffline = false,
    this.requiresReauth = false,
    this.error,
  });

  @override
  List<Object?> get props => [
    status,
    calendar,
    isOffline,
    requiresReauth,
    error,
  ];
}
