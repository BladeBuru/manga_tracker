import 'dart:js_interop';

import 'package:mangatracker/features/auth/views/google_auth_origin.dart';

/// Interop `dart:js_interop` (remplace `dart:js` déprécié) avec les
/// fonctions définies dans `web/index.html`.
@JS('openGoogleOAuthPopup')
external JSAny? _openGoogleOAuthPopup(JSString url);

@JS('__googleAuthResult')
external JSAny? _googleAuthResult;

/// Ouvre la popup Google OAuth via window.open() sans "noopener"
/// afin que window.opener soit disponible dans la popup pour le postMessage.
///
/// Retourne `false` si le navigateur a bloqué la popup. À appeler dans la
/// section SYNCHRONE d'un handler de tap (user activation), sinon
/// Brave/Safari bloquent systématiquement.
bool openGoogleOAuthPopup(String url) {
  final result = _openGoogleOAuthPopup(url.toJS);
  return result.dartify() == true;
}

/// Lit le résultat Google OAuth stocké dans window.__googleAuthResult
/// (rempli par le postMessage reçu depuis la popup de callback).
///
/// Un message dont l'origine n'est pas [apiUri] est jeté : seule la page de
/// retour de l'API a le droit de fournir des jetons.
Map<String, String>? readGoogleAuthResult(Uri apiUri) {
  try {
    final raw = _googleAuthResult.dartify();
    if (raw is! Map) return null;
    if (!isTrustedGoogleAuthOrigin(raw['origin']?.toString(), apiUri)) {
      _googleAuthResult = null;
      return null;
    }
    final accessToken = raw['accessToken']?.toString();
    final refreshToken = raw['refreshToken']?.toString();
    if (accessToken == null || refreshToken == null) return null;
    _googleAuthResult = null;
    return {'accessToken': accessToken, 'refreshToken': refreshToken};
  } catch (_) {
    return null;
  }
}
