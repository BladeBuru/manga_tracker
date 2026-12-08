part of 'reading_history_bloc.dart';

abstract class ReadingHistoryEvent extends Equatable {
  const ReadingHistoryEvent();
  @override
  List<Object?> get props => [];
}

/// Ouverture : cache affiché aussitôt (s'il existe), puis réseau.
class LoadReadingHistory extends ReadingHistoryEvent {
  const LoadReadingHistory();
}

/// Tirer pour rafraîchir ; [completer] se termine à la réponse (ou à l'échec).
class RefreshReadingHistory extends ReadingHistoryEvent {
  final Completer<void>? completer;
  const RefreshReadingHistory({this.completer});
  @override
  List<Object?> get props => [completer];
}

/// Défilement infini / « Charger plus » : page suivante.
class LoadMoreReadingHistory extends ReadingHistoryEvent {
  const LoadMoreReadingHistory();
}
