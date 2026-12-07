import 'dart:async';

import 'package:mangatracker/features/auth/services/session_refresher.dart';

/// Où ouvrir l'application à la fin du démarrage.
enum StartupDestination {
  /// Session utilisable (ou plausible) : accueil, données en cache.
  home,

  /// Aucune session utilisable, ou refus **explicite** du serveur reçu
  /// pendant le budget de démarrage : biométrie, puis `/login`.
  signIn,
}

/// Décide de la page d'ouverture **sans jamais attendre le réseau plus que
/// [budget]**. Sans Flutter ni GetIt : testé seul
/// (`test/features/auth/startup_session_gate_test.dart`).
///
/// Cause corrigée (2026-12-07) : le démarrage attendait en série la
/// vérification de version (sans délai), le rafraîchissement de session
/// (15 s) puis le « Quoi de neuf ? » (sans délai). Sur une connexion très
/// lente ou un wifi captif, l'application restait sur l'écran de
/// chargement — elle « ne s'ouvrait pas » alors que tout était en cache.
///
/// Règles :
/// - access token valide → accueil, sans réseau ;
/// - refresh token valide, appareil hors ligne → accueil (cache) ;
/// - refresh token valide, en ligne → l'échange part, et on lui laisse
///   [budget]. Réponse dans le budget : succès ou panne → accueil, refus
///   explicite → connexion. Budget dépassé → accueil tout de suite ;
///   l'échange continue en arrière-plan et, s'il finit refusé,
///   [onLateRejection] est appelé (le caller efface les jetons : invitation
///   non bloquante à se reconnecter, **jamais** de redirection forcée) ;
/// - sinon → connexion.
class StartupSessionGate {
  StartupSessionGate({
    required this.read,
    required this.isExpired,
    required this.isConnected,
    required this.refresh,
    this.onLateRejection,
    this.budget = defaultBudget,
  });

  /// Temps laissé au rafraîchissement de session avant d'ouvrir quand même.
  static const Duration defaultBudget = Duration(milliseconds: 1500);

  final Future<String?> Function(String key) read;
  final bool Function(String? token) isExpired;
  final bool Function() isConnected;
  final Future<RefreshResult> Function() refresh;
  final FutureOr<void> Function()? onLateRejection;
  final Duration budget;

  Future<StartupDestination> resolve() async {
    final access = await read(SessionRefresher.accessTokenKey);
    if (access != null && !isExpired(access)) return StartupDestination.home;

    final refreshToken = await read(SessionRefresher.refreshTokenKey);
    final refreshUsable = refreshToken != null && !isExpired(refreshToken);
    if (!refreshUsable) return StartupDestination.signIn;

    // Hors ligne : aucun verdict serveur possible, le cache est servi. Le
    // rafraîchissement sera retenté par `HttpService` à la reconnexion.
    if (!isConnected()) return StartupDestination.home;

    final exchange = refresh();
    final early = await exchange
        .then<RefreshResult?>((r) => r)
        .timeout(budget, onTimeout: () => null);

    if (early == null) {
      // Budget dépassé : on ouvre. Un refus tardif n'est plus une
      // redirection, seulement une invitation à se reconnecter.
      unawaited(exchange.then((r) async {
        if (r == RefreshResult.rejected) await onLateRejection?.call();
      }).catchError((_) {}));
      return StartupDestination.home;
    }
    return early == RefreshResult.rejected
        ? StartupDestination.signIn
        : StartupDestination.home;
  }
}
