import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangatracker/core/network/api_exception.dart';
import 'package:mangatracker/core/network/http_service.dart';
import 'package:mangatracker/core/network/uri_builder.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/storage/services/storage.service.dart';
import 'package:mangatracker/features/stats/dto/reading_history_page.dto.dart';

/// Client de l'historique complet de lecture (`GET /user/stats/history`).
///
/// Cache hors ligne : la PREMIÈRE page, sous `cached_reading_history`
/// (préfixe `cached_` → purgée à la déconnexion et au changement de compte,
/// cf. `offline_cache_purge.dart`). Les pages suivantes ne sont pas mises en
/// cache : hors ligne, l'historique est lisible jusqu'à la fin de la page 1.
///
/// Dépendances résolues **à l'appel** (lazy singleton sans `dependsOn`).
class ReadingHistoryService {
  static const String cacheKey = 'cached_reading_history';
  static const int pageSize = 30;

  final HttpService? _httpOverride;
  final StorageService? _storageOverride;

  ReadingHistoryService({HttpService? http, StorageService? storage})
    : _httpOverride = http,
      _storageOverride = storage;

  HttpService get _http => _httpOverride ?? getIt<HttpService>();
  StorageService get _storage => _storageOverride ?? getIt<StorageService>();

  /// Une page, plus récentes d'abord. [cursor] = `nextCursor` précédent.
  Future<ReadingHistoryPageDto> fetchPage({
    int limit = pageSize,
    String? cursor,
  }) async {
    final res = await _http.getWithAuthTokens(
      buildApiUri('/user/stats/history', {
        'limit': '$limit',
        if (cursor != null) 'cursor': cursor,
      }),
    );
    if (!isHttpSuccess(res.statusCode)) throw ApiException.fromResponse(res);
    return ReadingHistoryPageDto.fromJson(jsonDecode(res.body));
  }

  Future<void> saveCache(ReadingHistoryPageDto page) async {
    try {
      await _storage.writeSecureData(cacheKey, jsonEncode(page.toJson()));
    } catch (e) {
      debugPrint('ReadingHistoryService: écriture du cache impossible ($e)');
    }
  }

  Future<ReadingHistoryPageDto?> readCache() async {
    try {
      final raw = await _storage.readSecureData(cacheKey);
      if (raw == null) return null;
      return ReadingHistoryPageDto.fromJson(jsonDecode(raw));
    } catch (e) {
      debugPrint('ReadingHistoryService: lecture du cache impossible ($e)');
      return null;
    }
  }
}
