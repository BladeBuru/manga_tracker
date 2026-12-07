import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:mangatracker/core/components/changelog_dialog.dart';
import 'package:mangatracker/core/router/app_router.dart' show rootNavigatorKey;
import 'package:mangatracker/core/router/auth_navigation.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/services/app_update_service.dart';
import 'package:mangatracker/core/services/connectivity_service.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/auth/services/auth.service.dart';
import 'package:mangatracker/features/auth/services/startup_session_gate.dart';
import 'package:mangatracker/l10n/app_localizations.dart';
import 'package:mangatracker/core/router/app_modals.dart';

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  // On utilise le bon nom de service pour plus de clarté
  final AuthService authService = getIt<AuthService>();
  final AppUpdateService appUpdateService = getIt<AppUpdateService>();
  ConnectivityService? _connectivityService;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAndAttemptLogin();
    });
  }

  Future<void> _initializeAndAttemptLogin() async {
    // Initialiser le service de connectivité si disponible
    try {
      _connectivityService = getIt<ConnectivityService>();
    } catch (e) {
      debugPrint('⚠️ StartupPage: ConnectivityService non disponible: $e');
    }

    // Vérification de version : TOUJOURS lancée (même si l'auth est cassée,
    // l'utilisateur doit pouvoir installer la version corrigée), mais plus
    // JAMAIS attendue avant d'ouvrir l'app. Avant (2026-12-07), elle était
    // attendue sans délai : sur une connexion très lente l'app restait sur
    // l'écran de chargement. La fenêtre s'ouvre par-dessus la page affichée
    // quand la réponse arrive.
    if (!kIsWeb) unawaited(_checkForUpdateInBackground());

    await _attemptAutoLogin();
  }

  /// Vérifie l'update GitHub Releases (délai borné dans `AppUpdateService`)
  /// et propose la maj si dispo, sur le navigateur racine : la page de
  /// démarrage a pu être remplacée entre-temps.
  Future<void> _checkForUpdateInBackground() async {
    try {
      final updateAvailable = await appUpdateService.isUpdateAvailable();
      if (!updateAvailable) return;
      final ctx = rootNavigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;
      await _showUpdateDialog(ctx);
    } catch (e) {
      // Hors ligne, GH Pages down… : on retentera au prochain démarrage.
      debugPrint('⚠️ StartupPage: vérif update échouée : $e');
    }
  }

  /// Décision confiée à [StartupSessionGate] : jamais plus de
  /// [StartupSessionGate.defaultBudget] d'attente réseau.
  Future<void> _attemptAutoLogin() async {
    final destination = await StartupSessionGate(
      read: authService.storageService.readSecureData,
      isExpired: authService.isTokenExpired,
      isConnected: () => _connectivityService?.isConnected ?? true,
      refresh: authService.refreshAccessToken,
      // Refus arrivé après l'ouverture : jetons effacés, cache conservé,
      // invitation non bloquante (`SessionRejectedBanner`), pas de
      // redirection forcée.
      onLateRejection: authService.clearSessionTokens,
    ).resolve();
    if (!mounted) return;

    switch (destination) {
      case StartupDestination.home:
        _onLoginSuccess();
      case StartupDestination.signIn:
        // Refus explicite dans le budget, ou aucune session utilisable.
        // `clearSessionTokens()` et NON `logout()` : le cache est conservé
        // (« si j'ai les données en cache, c'est que j'étais censé pouvoir
        // les voir »). Sans jeton, l'appel est sans effet.
        await authService.clearSessionTokens();
        if (!mounted) return;
        await _tryBiometricThenGoToLogin();
    }
  }

  /// Essaie la connexion biométrique, sinon redirige vers /login.
  /// Factorisation pour éviter de dupliquer le pattern dans 2 branches.
  Future<void> _tryBiometricThenGoToLogin() async {
    debugPrint('🔐 StartupPage: Tentative de connexion biométrique...');
    final biometricSuccess = await authService.tryBiometricLogin(context);
    if (!mounted) return;
    if (biometricSuccess) {
      debugPrint('✅ StartupPage: Connexion biométrique réussie');
      _onLoginSuccess();
      return;
    }
    debugPrint('⚠️ StartupPage: Aucune méthode d\'authentification → /login');
    _goToLogin();
  }

  /// Ouvre l'accueil TOUT DE SUITE ; le « Quoi de neuf ? » (qui lit
  /// `version.json` sur le réseau) s'affiche ensuite, par-dessus, quand il
  /// est disponible. Avant (2026-12-07), il était attendu avant la
  /// navigation, sans délai.
  Future<void> _onLoginSuccess() async {
    _navigateToHome();
    if (!kIsWeb) unawaited(_showChangelogInBackground());
  }

  Future<void> _showChangelogInBackground() async {
    final changelogInfo = await appUpdateService.getNewChangelog();
    if (changelogInfo == null || changelogInfo.isEmpty) return;
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    // Marquer comme vu via `onClose` ET en backup après le `await`.
    // - `onClose` couvre le clic sur « Super ! » (cas nominal).
    // - Le `await` garantit le marquage si le dialog est fermé via le
    //   bouton retour Android (où `onClose` n'est pas déclenché).
    // Sans ce double appel, le dialog se réaffichait à chaque boot.
    await ChangelogDialog.show(
      ctx,
      changelogInfo,
      barrierDismissible: false,
      onClose: () => appUpdateService.markChangelogAsSeen(),
    );
    await appUpdateService.markChangelogAsSeen();
  }

  // --- Fonctions dédiées à l'affichage (UI) ---

  /// Construit et affiche la boîte de dialogue de proposition de mise à jour.
  Future<void> _showUpdateDialog(BuildContext context) {
    return showAppDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Mise à jour disponible'),
        content: const Text(
          "Une nouvelle version de l'application est disponible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Plus tard'),
          ),
          TextButton(
            onPressed: () {
              appUpdateService.downloadAndInstallUpdate();
              Navigator.of(ctx).pop();
            },
            child: const Text('Mettre à jour'),
          ),
        ],
      ),
    );
  }

  // --- Fonctions de navigation ---
  // L'entrée `/` est REMPLACÉE : le bouton retour du navigateur ne ramène
  // jamais sur l'écran de démarrage (ni, après connexion, sur `/login`).
  void _navigateToHome() {
    if (mounted) AuthNavigation.finishStartup(context, '/home');
  }

  void _goToLogin() {
    if (mounted) AuthNavigation.finishStartup(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: brightness == Brightness.dark
          ? AppColors.dsBgDark
          : AppColors.dsBgLight,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dsBgInset(brightness),
                  border: Border.all(
                    color: AppColors.dsHairline(brightness),
                    width: 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/images/mask_logo.png',
                    semanticLabel: l10n?.appTitle ?? 'MangaTracker',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                l10n?.loadingApp ?? 'Chargement…',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.dsText2(brightness),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}