import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Cache disque des couvertures de manga, dimensionné pour le hors ligne.
///
/// Cause corrigée (2026-12-07) : `cached_network_image` utilisait le cache
/// par défaut, plafonné à **200 fichiers** (30 jours). Une bibliothèque
/// fournie plus les carrousels de l'accueil dépassent vite ce plafond : les
/// couvertures les plus anciennes étaient évincées et apparaissaient en
/// squelette dès que le réseau manquait.
///
/// Mobile seulement : sur le web, `cached_network_image` s'appuie sur le
/// cache HTTP du navigateur ([forPlatform] renvoie `null`).
class CoverCacheManager {
  CoverCacheManager._();

  /// Nom du dossier / de la base de métadonnées du cache.
  static const String key = 'mangaCoverCache';

  /// Nombre maximal de couvertures conservées (≈ 30-80 Ko chacune).
  static const int maxObjects = 2000;

  /// Une couverture non affichée depuis cette durée est effacée.
  static const Duration stalePeriod = Duration(days: 60);

  static CacheManager? _instance;

  /// Instance partagée, ou `null` sur le web (cache du navigateur).
  static CacheManager? forPlatform() {
    if (kIsWeb) return null;
    return _instance ??= CacheManager(
      Config(key, stalePeriod: stalePeriod, maxNrOfCacheObjects: maxObjects),
    );
  }
}
