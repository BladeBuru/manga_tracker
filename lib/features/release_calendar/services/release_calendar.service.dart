import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangatracker/core/network/api_exception.dart';
import 'package:mangatracker/core/network/http_service.dart';
import 'package:mangatracker/core/network/uri_builder.dart';
import 'package:mangatracker/core/service_locator/service_locator.dart';
import 'package:mangatracker/core/storage/services/storage.service.dart';
import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';

/// Client du calendrier des sorties estimées
/// (`GET /library/release-calendar`).
///
/// Cache hors ligne sous `cached_release_calendar` (préfixe `cached_` →
/// purgé à la déconnexion et au changement de compte). Hors ligne, le
/// dernier calendrier reste lisible ; ses dates restent des estimations.
///
/// Dépendances résolues **à l'appel** (lazy singleton sans `dependsOn`).
class ReleaseCalendarService {
  static const String cacheKey = 'cached_release_calendar';
  static const int defaultDays = 14;

  final HttpService? _httpOverride;
  final StorageService? _storageOverride;

  ReleaseCalendarService({HttpService? http, StorageService? storage})
    : _httpOverride = http,
      _storageOverride = storage;

  HttpService get _http => _httpOverride ?? getIt<HttpService>();
  StorageService get _storage => _storageOverride ?? getIt<StorageService>();

  Future<ReleaseCalendarDto> fetch({int days = defaultDays}) async {
    final res = await _http.getWithAuthTokens(
      buildApiUri('/library/release-calendar', {'days': '$days'}),
    );
    if (!isHttpSuccess(res.statusCode)) throw ApiException.fromResponse(res);
    return ReleaseCalendarDto.fromJson(jsonDecode(res.body));
  }

  Future<void> saveCache(ReleaseCalendarDto calendar) async {
    try {
      await _storage.writeSecureData(cacheKey, jsonEncode(calendar.toJson()));
    } catch (e) {
      debugPrint('ReleaseCalendarService: écriture du cache impossible ($e)');
    }
  }

  Future<ReleaseCalendarDto?> readCache() async {
    try {
      final raw = await _storage.readSecureData(cacheKey);
      if (raw == null) return null;
      return ReleaseCalendarDto.fromJson(jsonDecode(raw));
    } catch (e) {
      debugPrint('ReleaseCalendarService: lecture du cache impossible ($e)');
      return null;
    }
  }
}
