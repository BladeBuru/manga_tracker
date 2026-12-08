part of 'release_calendar_bloc.dart';

abstract class ReleaseCalendarEvent extends Equatable {
  const ReleaseCalendarEvent();
  @override
  List<Object?> get props => [];
}

/// Ouverture : cache affiché aussitôt (s'il existe), puis réseau.
class LoadReleaseCalendar extends ReleaseCalendarEvent {
  const LoadReleaseCalendar();
}

/// Tirer pour rafraîchir ; [completer] se termine à la réponse (ou à l'échec).
class RefreshReleaseCalendar extends ReleaseCalendarEvent {
  final Completer<void>? completer;
  const RefreshReleaseCalendar({this.completer});
  @override
  List<Object?> get props => [completer];
}
