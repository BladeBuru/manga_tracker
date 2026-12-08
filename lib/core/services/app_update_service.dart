import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mangatracker/main.dart';
import 'package:dio/dio.dart';
import '../notifier/notifier.dart';
import '../service_locator/service_locator.dart';
import 'package:mangatracker/core/router/app_modals.dart';


class ChangelogInfo {
  final List<VersionChanges> newVersions;
  ChangelogInfo(this.newVersions);
  bool get isEmpty => newVersions.isEmpty;
}

class VersionChanges {
  final String version;
  final List<dynamic> notes;
  VersionChanges({required this.version, required this.notes});
}


// --- Le Service ---

class AppUpdateService {
  static const String _remoteUrl = 'https://bladeburu.github.io/manga_tracker/assets/version.json';
  static const String _latestReleaseUrl = 'https://api.github.com/repos/BladeBuru/manga_tracker/releases/latest';
  static const String _prefsKey = 'last_version_shown_changelog';

  final Notifier _notifier = getIt<Notifier>();
  final Dio _dio = Dio();
  Map<String, dynamic>? _cachedVersionData;

  /// Lecture de `version.json` en cours : la vérification de version et le
  /// « Quoi de neuf ? » du démarrage partagent la même requête.
  Future<Map<String, dynamic>?>? _inflight;

  /// Délai maximum de la lecture de `version.json`. Sans lui, une connexion
  /// très lente laissait la requête pendante sans fin — et le démarrage
  /// l'attendait (2026-12-07). Un échec n'est pas mémorisé : la lecture
  /// sera retentée au prochain appel.
  static const Duration fetchTimeout = Duration(seconds: 6);

  /// Client injectable (tests) ; `null` → `package:http`.
  final http.Client? _client;

  AppUpdateService({http.Client? client}) : _client = client;

  Future<Map<String, dynamic>?> _fetchAndCacheData() {
    final cached = _cachedVersionData;
    if (cached != null) return Future.value(cached);
    return _inflight ??= _fetchOnce().whenComplete(() => _inflight = null);
  }

  Future<Map<String, dynamic>?> _fetchOnce() async {
    try {
      final uri = Uri.parse(_remoteUrl);
      final response =
          await (_client?.get(uri) ?? http.get(uri)).timeout(fetchTimeout);
      if (response.statusCode == 200) {
        _cachedVersionData = jsonDecode(response.body);
        return _cachedVersionData;
      }
      return null;
    } catch (e) {
      return null;
    }
  }


  /// Vérifie si une mise à jour est disponible en ligne.
  Future<bool> isUpdateAvailable() async {
    // Vérifier si on est en mode dev - si oui, pas de mise à jour automatique
    final packageInfo = await PackageInfo.fromPlatform();
    final currentPackageName = packageInfo.packageName;
    if (currentPackageName.contains('.dev')) {
      return false; // Les versions dev ne peuvent pas être mises à jour depuis GitHub Releases
    }
    
    final data = await _fetchAndCacheData();
    if (data == null) return false;
    try {
      final localVersion = packageInfo.version;
      final remoteVersion = data['latestVersion'];
      if (remoteVersion == null || remoteVersion is! String) return false;
      return _isVersionHigher(remoteVersion, localVersion);
    } catch (e) {
      return false;
    }
  }

  /// Récupère tous les changelogs disponibles
  Future<ChangelogInfo?> getAllChangelogs() async {
    try {
      final data = await _fetchAndCacheData();
      final allChangelogs = data?['changelog'] as List<dynamic>?;
      if (data == null || allChangelogs == null) return null;

      final relevantNotes = allChangelogs
          .map((entry) => VersionChanges(
                version: (entry as Map)['version'] as String,
                notes: entry['notes'] as List<dynamic>,
              ))
          .toList();

      return ChangelogInfo(relevantNotes);
    } catch (e, st) {
      debugPrint('getAllChangelogs error: $e\n$st');
      return null;
    }
  }

  /// Récupère les notes de version qui n'ont pas encore été montrées à l'utilisateur.
  /// Retourne un objet ChangelogInfo s'il y a des nouveautés, sinon null.
  Future<ChangelogInfo?> getNewChangelog() async {
    try {
      final data = await _fetchAndCacheData();
      final allChangelogs = data?['changelog'] as List<dynamic>?;
      if (data == null || allChangelogs == null) return null;

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final prefs = await SharedPreferences.getInstance();
      final lastShownVersion = prefs.getString(_prefsKey) ?? '0.0.0';

      if (_isVersionHigher(currentVersion, lastShownVersion)) {
        final relevantNotes = allChangelogs
            .where((entry) {
          final v = (entry as Map)['version']?.toString() ?? '';
          return v.isNotEmpty && _isVersionHigher(v, lastShownVersion);
        })
            .map((entry) => VersionChanges(
          version: (entry as Map)['version'] as String,
          notes: entry['notes'] as List<dynamic>,
        ))
            .toList();

        return ChangelogInfo(relevantNotes);
      }
      return null;
    } catch (e, st) {
      debugPrint('getNewChangelog error: $e\n$st');
      return null;
    }
  }


  /// Sauvegarde la version actuelle comme étant la dernière version "vue".
  Future<void> markChangelogAsSeen() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, packageInfo.version);
  }

  /// Gère le téléchargement et l'installation de la mise à jour.
  Future<void> downloadAndInstallUpdate() async {
    try {
      // Vérifier le package name actuel pour détecter l'environnement
      final packageInfo = await PackageInfo.fromPlatform();
      final currentPackageName = packageInfo.packageName;
      
      // Si on est en mode dev, on ne peut pas installer la version prod depuis GitHub
      if (currentPackageName.contains('.dev')) {
        final context = navigatorKey.currentContext;
        if (context != null) {
          await showAppDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              scrollable: true,
              title: const Text("Mise à jour non disponible"),
              content: const Text(
                "Vous utilisez actuellement la version de développement. "
                "Les mises à jour automatiques ne sont disponibles que pour la version de production. "
                "Pour mettre à jour la version de développement, veuillez la reconstruire depuis le code source."
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text("Compris"),
                ),
              ],
            ),
          );
        }
        return;
      }

      _notifier.info('Recherche de la dernière version...');
      final resp = await http
          .get(Uri.parse(_latestReleaseUrl),
              headers: {'Accept': 'application/vnd.github+json'})
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) {
        _notifier.error('Impossible de récupérer les infos de release.');
        return;
      }
      final json = jsonDecode(resp.body);
      final assets = json['assets'] as List<dynamic>;
      
      // Chercher l'APK de production (pas de dev)
      final apkAsset = assets.firstWhere(
        (a) {
          final name = (a['name'] as String).toLowerCase();
          return name.endsWith('.apk') && !name.contains('dev');
        },
        orElse: () => null,
      );
      
      if (apkAsset == null) {
        _notifier.error('APK de production introuvable dans la dernière release.');
        return;
      }
      final apkUrl = apkAsset['browser_download_url'] as String;
      
      // Vérifier que la version est vraiment supérieure avant de télécharger
      final localVersion = packageInfo.version;
      final remoteVersion = json['tag_name'] as String?;
      
      // Extraire la version du tag (ex: "v0.3.0+11" -> "0.3.0+11")
      String? remoteVersionClean = remoteVersion?.replaceFirst(RegExp(r'^v'), '');
      
      if (remoteVersionClean != null) {
        // Vérifier que la version distante est vraiment supérieure
        if (!_isVersionHigher(remoteVersionClean, localVersion)) {
          _notifier.warning('La version disponible n\'est pas supérieure à la version actuelle.');
          return;
        }
      }
      
      _notifier.info('Téléchargement de la mise à jour...');
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/manga_tracker_update.apk';
      await _dio.download(apkUrl, path);

      // Note: Le package name devrait correspondre car on vérifie que c'est un APK prod
      // et que l'app installée est aussi en prod. Le conflit de signature peut quand même
      // survenir si les clés de signature diffèrent entre builds.
      
      var status = await Permission.requestInstallPackages.status;
      if (!status.isGranted) {
        final context = navigatorKey.currentContext;
        if (context != null) {
          await showAppDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              scrollable: true,
              title: const Text("Autorisation requise"),
              content: const Text("Pour installer la mise à jour, vous devez autoriser l'installation d'applications depuis cette source dans l'écran suivant."),
              actions: [ TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text("Compris")) ],
            ),
          );
        }
        status = await Permission.requestInstallPackages.request();
      }
      if (status.isGranted) {
        _notifier.info("Lancement de l'installation...");
        
        try {
          // Sur Android, utiliser OpenFile qui gère automatiquement les FileProviders
          // et les permissions nécessaires
          final result = await OpenFile.open(path);
          
          // Vérifier le résultat de l'ouverture
          if (result.type != ResultType.done) {
            // Si l'installation a échoué, vérifier si c'est un conflit de signature
            final errorMessage = result.message.toLowerCase();
            if (errorMessage.contains('conflit') || 
                errorMessage.contains('conflict') ||
                (errorMessage.contains('package') && errorMessage.contains('already'))) {
              // Afficher un message explicatif sur le conflit
              final context = navigatorKey.currentContext;
              if (context != null) {
                await showAppDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    scrollable: true,
                    title: const Text("Erreur d'installation"),
                    content: const Text(
                      "L'installation a échoué car l'application est déjà installée avec une signature différente. "
                      "Cela peut arriver si l'application a été installée depuis différentes sources ou avec des clés de signature différentes.\n\n"
                      "Pour résoudre ce problème :\n"
                      "1. Désinstallez l'application actuelle depuis les paramètres Android\n"
                      "2. Réessayez l'installation de la mise à jour\n\n"
                      "Note: Si vous utilisez la version de développement, vous ne pouvez pas installer la version de production."
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text("Compris"),
                      ),
                    ],
                  ),
                );
              }
            }
          }
        } catch (e) {
          _notifier.error('Erreur lors du lancement de l\'installation : ${e.toString()}');
        }
      } else {
        _notifier.warning("L'autorisation a été refusée.");
      }
    } catch (e) {
      _notifier.error('Erreur lors de la mise à jour : ${e.toString()}');
    }
  }

  bool _isVersionHigher(String remote, String local) {
    if (remote.contains('-dev')) return false;

    final rp = _parseSemver(remote);
    final lp = _parseSemver(local);
    for (int i = 0; i < 3; i++) {
      if (rp[i] > lp[i]) return true;
      if (rp[i] < lp[i]) return false;
    }
    return false;
  }
  List<int> _parseSemver(String v) {
    if (v.isEmpty) return [0, 0, 0];
    v = v.trim();
    if (v.startsWith('v') || v.startsWith('V')) {
      v = v.substring(1);
    }
    final plus = v.indexOf('+');
    if (plus != -1) v = v.substring(0, plus);

    final dash = v.indexOf('-');
    if (dash != -1) v = v.substring(0, dash);

    final parts = v.split('.');
    final major = _safeInt(parts.isNotEmpty ? parts[0] : '0');
    final minor = _safeInt(parts.length > 1 ? parts[1] : '0');
    final patch = _safeInt(parts.length > 2 ? parts[2] : '0');
    return [major, minor, patch];
  }

  int _safeInt(String s) {
    final m = RegExp(r'^\d+').firstMatch(s.trim());
    return m != null ? int.parse(m.group(0)!) : 0;
  }


}