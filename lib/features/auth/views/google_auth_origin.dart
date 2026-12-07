/// Vérifie que des jetons reçus par `postMessage` viennent bien de l'API.
///
/// La page de retour Google (servie par l'API) envoie les jetons à la fenêtre
/// de l'application. Sans cette vérification, n'importe quelle page ouverte
/// dans le navigateur pouvait envoyer un message `GOOGLE_AUTH_SUCCESS` et
/// faire entrer l'utilisateur dans un compte choisi par l'attaquant.
///
/// Fonction pure : testée sans navigateur.
bool isTrustedGoogleAuthOrigin(String? origin, Uri apiUri) {
  if (origin == null || origin.isEmpty || origin == 'null') return false;
  final Uri parsed;
  try {
    parsed = Uri.parse(origin);
  } on FormatException {
    return false;
  }
  if (!parsed.hasScheme || parsed.host.isEmpty) return false;
  return parsed.scheme == apiUri.scheme &&
      parsed.host == apiUri.host &&
      parsed.port == apiUri.port;
}
