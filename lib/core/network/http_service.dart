import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:mangatracker/core/network/network_compat.dart';
import 'package:mangatracker/features/auth/exceptions/invalid_credentials.exception.dart';
import 'package:mangatracker/features/auth/exceptions/session_expired.exception.dart';
import 'package:mangatracker/features/auth/services/auth.service.dart';

import '../service_locator/service_locator.dart';
import '../storage/services/storage.service.dart';
import '../services/connectivity_service.dart';
import '../services/language_service.dart';

/// Client HTTP authentifié de l'API.
///
/// **Délai maximum sur chaque requête** (2026-12-07). Sans lui, une
/// connexion très lente, un wifi captif ou un réseau qui « existe » sans
/// internet laissaient une requête pendante sans fin : le BLoC restait sur
/// son état de chargement et ne se repliait jamais sur le cache. Un délai
/// dépassé lève `TimeoutException`, que `classifyFailure` classe en
/// `FailureMode.network` : cache servi + bandeau hors ligne, **jamais** un
/// refus de session (aucune déconnexion).
class HttpService {
  /// Délai par défaut d'une requête de l'API.
  static const Duration defaultTimeout = Duration(seconds: 10);

  /// Délai des appels non essentiels lancés au démarrage (consentement,
  /// version…) : ils ne doivent jamais occuper le réseau longtemps, ils
  /// seront retentés plus tard.
  static const Duration startupTimeout = Duration(seconds: 5);

  HttpService({
    http.Client? client,
    StorageService? storage,
    AuthService? auth,
    this.timeout = defaultTimeout,
  })  : _client = client,
        _storage = storage ?? getIt<StorageService>(),
        _auth = auth ?? getIt<AuthService>();

  /// `null` en production : fonctions de haut niveau de `package:http`.
  /// Injecté par les tests (client qui ne répond jamais, mode avion…).
  final http.Client? _client;
  final StorageService _storage;
  final AuthService _auth;

  /// Délai appliqué à chaque requête, sauf délai explicite à l'appel.
  final Duration timeout;

  Future<Response> _performRequest(
      String method,
      Uri url, {
        required Map<String, String> headers,
        Object? body,
        Duration? timeout,
      }) {
    return _send(method, url, headers: headers, body: body)
        .timeout(timeout ?? this.timeout);
  }

  Future<Response> _send(
      String method,
      Uri url, {
        required Map<String, String> headers,
        Object? body,
      }) {
    final client = _client;
    switch (method) {
      case 'GET':
        return client?.get(url, headers: headers) ??
            http.get(url, headers: headers);
      case 'POST':
        return client?.post(url, headers: headers, body: body) ??
            http.post(url, headers: headers, body: body);
      case 'PUT':
        return client?.put(url, headers: headers, body: body) ??
            http.put(url, headers: headers, body: body);
      case 'DELETE':
        return client?.delete(url, headers: headers, body: body) ??
            http.delete(url, headers: headers, body: body);
      case 'PATCH':
        return client?.patch(url, headers: headers, body: body) ??
            http.patch(url, headers: headers, body: body);
      default:
        throw UnsupportedError('Method $method is not supported');
    }
  }

  Future<Response> _requestWithAuthTokens(
      String method,
      Uri url, {
        Map<String, String>? headers,
        Object? body,
        Duration? timeout,
      }) async {
    // Conservés pour le retry post-refresh : reconstruire depuis null
    // perdrait les headers de l'appelant (ex. Content-Type: application/json).
    final originalHeaders = headers;
    headers = await _addAuthHeaders(headers);


    Response res = await _performRequest(
      method,
      url,
      headers: headers,
      body: body,
      timeout: timeout,
    );


    if (res.statusCode == HttpStatus.unauthorized) {
      debugPrint('⚠️ HttpService: Réponse 401, tentative de refresh...');

      final refreshToken = await _storage.readSecureData('refreshToken');
      if (refreshToken == null || _auth.isTokenExpired(refreshToken)) {
        debugPrint('❌ HttpService: Les deux tokens sont expirés');
        // Tokens seulement : le cache DOIT survivre a un 401, c'est
        // precisement le cas ou l'on veut continuer a servir ce que
        // l'utilisateur a deja consulte (cf. failure_classifier.dart).
        await _auth.clearSessionTokens();
        throw InvalidCredentialsException('Both tokens expired');
      }

      final result = await _auth.refreshAccessToken();
      switch (result) {
        case RefreshResult.success:
          debugPrint('🔄 HttpService: Réessai de la requête avec le nouveau token...');
          headers = await _addAuthHeaders(originalHeaders);
          res = await _performRequest(method, url,
              headers: headers, body: body, timeout: timeout);
          if (res.statusCode == HttpStatus.unauthorized) {
            // Jeton tout neuf refusé : anomalie serveur passagère plutôt que
            // session morte (l'échange vient de réussir). On invite à se
            // reconnecter SANS effacer la session : la prochaine requête
            // retentera, au lieu d'une déconnexion définitive.
            debugPrint('❌ HttpService: Toujours 401 après refresh');
            throw InvalidCredentialsException('Invalid credentials');
          }
          debugPrint('✅ HttpService: Requête réussie après refresh');
        case RefreshResult.networkError:
          // Pas une erreur d'auth — laisser le caller (BLoC) basculer en cache.
          debugPrint('⚠️ HttpService: Refresh impossible (réseau), propage SocketException');
          throw const SocketException('Refresh impossible (réseau)');
        case RefreshResult.rejected:
          // Le serveur a dit non : tokens morts, on purge et on force login.
          debugPrint('❌ HttpService: Refresh rejeté par le serveur, logout forcé');
          await _auth.clearSessionTokens();
          throw InvalidCredentialsException('Refresh rejected by server');
      }
    }

    return res;
  }

  bool _isConnected() {
    try {
      return getIt<ConnectivityService>().isConnected;
    } catch (_) {
      return true;
    }
  }

  /// Ajoute la langue de l'app (header CORS-safelisted, pas de préflight web)
  /// pour que l'API renvoie `translated_description` dans la bonne langue.
  /// Défensif comme pour ConnectivityService : si le service n'est pas encore
  /// prêt, le header est simplement omis (l'API renverra l'original).
  void _addLanguageHeader(Map<String, String> headers) {
    try {
      final locale = getIt<LanguageService>().getCurrentLocale();
      headers[HttpHeaders.acceptLanguageHeader] = locale.languageCode;
    } catch (_) {}
  }

  Future<Map<String, String>> _addAuthHeaders(Map<String, String>? h) async {
    final headers = h == null ? <String, String>{} : Map.of(h);
    _addLanguageHeader(headers);

    String? accessToken = await _storage.readSecureData('accessToken');
    String? refreshToken = await _storage.readSecureData('refreshToken');

    // Cas 1 : l'access token est encore valide → on l'utilise directement
    if (accessToken != null && !_auth.isAccessTokenExpired(accessToken)) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
      return headers;
    }

    // Cas 2 : l'access token est expiré/absent → on tente un refresh
    debugPrint('🔄 HttpService: Access token expiré, tentative de refresh...');

    if (refreshToken == null || _auth.isTokenExpired(refreshToken)) {
      // Refresh token aussi expiré : vérifier si on est hors ligne avant de déconnecter
      try {
        final connectivityService = getIt<ConnectivityService>();
        if (!connectivityService.isConnected && accessToken != null) {
          // Hors ligne avec un ancien access token : on tente quand même (le serveur gérera le 401)
          debugPrint('📱 HttpService: Hors ligne, utilisation de l\'ancien accessToken');
          headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
          return headers;
        }
      } catch (_) {}
      // En ligne sans session utilisable (aucun jeton, ou refresh token
      // périmé) : c'est une invitation à se reconnecter, pas « hors ligne ».
      // Avant, ce cas affichait le bandeau hors ligne et mettait chaque
      // modification en file — pour toujours. Le cache reste lisible.
      if (_isConnected()) {
        debugPrint('❌ HttpService: Aucune session utilisable');
        throw InvalidCredentialsException('No usable session');
      }
      // Hors ligne : aucun verdict serveur possible → consultation du cache.
      debugPrint('❌ HttpService: Les deux tokens sont expirés localement');
      throw SessionExpiredException('Both tokens expired');
    }

    // Refresh token valide : vérifier la connectivité
    try {
      final connectivityService = getIt<ConnectivityService>();
      if (!connectivityService.isConnected) {
        if (accessToken != null) {
          debugPrint('📱 HttpService: Hors ligne, utilisation de l\'ancien accessToken');
          headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
          return headers;
        }
        // Hors ligne et aucun token à présenter : là encore, pas de verdict
        // serveur → le cache reste lisible.
        throw SessionExpiredException('No connection and no access token');
      }
    } catch (e) {
      if (e is SessionExpiredException) rethrow;
      // ConnectivityService non disponible → on continue
    }

    final result = await _auth.refreshAccessToken();
    switch (result) {
      case RefreshResult.success:
        break; // continue ci-dessous pour relire le nouveau token
      case RefreshResult.networkError:
        // Le caller (BLoC) traitera ça comme un fallback cache.
        debugPrint('⚠️ HttpService: Refresh impossible (réseau)');
        throw const SocketException('Refresh impossible (réseau)');
      case RefreshResult.rejected:
        // Tokens morts côté serveur → purge locale et force login.
        debugPrint('❌ HttpService: Refresh rejeté par le serveur, logout forcé');
        await _auth.clearSessionTokens();
        throw InvalidCredentialsException('Refresh rejected by server');
    }

    accessToken = await _storage.readSecureData('accessToken');
    if (accessToken == null) {
      throw InvalidCredentialsException('Access token not available after refresh');
    }
    debugPrint('✅ HttpService: Access token rafraîchi avec succès');

    headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    return headers;
  }

  // Méthodes publiques — [timeout] remplace le délai par défaut pour cet
  // appel (ex. [startupTimeout] pour un appel non essentiel au démarrage).
  Future<Response> getWithAuthTokens(Uri url,
      {Map<String, String>? headers, Duration? timeout}) =>
      _requestWithAuthTokens('GET', url, headers: headers, timeout: timeout);

  Future<Response> postWithAuthTokens(Uri url,
      {Map<String, String>? headers, Object? body, Duration? timeout}) =>
      _requestWithAuthTokens('POST', url,
          headers: headers, body: body, timeout: timeout);

  Future<Response> putWithAuthTokens(Uri url,
      {Map<String, String>? headers, Object? body, Duration? timeout}) =>
      _requestWithAuthTokens('PUT', url,
          headers: headers, body: body, timeout: timeout);

  Future<Response> deleteWithAuthTokens(Uri url,
      {Map<String, String>? headers, Object? body, Duration? timeout}) =>
      _requestWithAuthTokens('DELETE', url,
          headers: headers, body: body, timeout: timeout);

  Future<Response> patchWithAuthTokens(Uri url,
      {Map<String, String>? headers, Object? body, Duration? timeout}) =>
      _requestWithAuthTokens('PATCH', url,
          headers: headers, body: body, timeout: timeout);
}
