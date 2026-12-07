# Problèmes Connus — Manga Tracker Flutter

**Dernière mise à jour :** 2026-12-07

---

## ✅ Corrigé le 2026-12-07 — « Lire en ligne » rouvrait l'ancien chapitre (`fix/reprise-progression`)

| Symptôme | Cause racine | Correction |
|---|---|---|
| Fiche → « Lire en ligne » ouvre le 120, lecture jusqu'au 125, retour → « Lire en ligne » rouvre le **120** ; il fallait tirer pour rafraîchir (ou F5) | Les lecteurs enregistrent par `LibraryService.saveChapterProgress` (`web_view_io.dart` `_commitIfNeeded`, `offline_reader_view_io.dart` `_commitChapter`), qui ne prévient **personne**. La fiche (`lastReadChapters`, lu dans l'état du bloc) ne l'apprenait que par le `RefreshMangaDetail` lancé au retour (`detail_bloc_view.dart` `_handleReadOnline`), qui part sans attendre les écritures encore en vol (la file `ChapterDetectionQueue` n'est pas vidée à la sortie, et `_applyChapterChange` mesure la page par `evaluateJavascript` sans délai max avant d'enregistrer) ni la file hors ligne / le cache de bibliothèque : il relisait la valeur d'avant la lecture | Le lecteur **annonce** chaque chapitre terminé accepté (`ChapterProgressService.announceFromReader`, `fromReader: true`, aucune écriture). `DetailBloc` l'affiche aussitôt et le garde comme **plancher** des chargements suivants (`_readerFloor`, `_withReaderFloor`) ; une valeur chargée plus avancée l'emporte ; un tap, un retrait ou une correction ailleurs l'effacent. Fiche relue au retour au premier plan (onglet web compris). Tests : `detail_bloc_reader_return_test.dart`, `reader_progress_announce_test.dart` |

### Résiduels connus
- Hors ligne, une fiche **rouverte** après la lecture (nouveau `DetailBloc`)
  relit le cache de bibliothèque, que la file hors ligne ne met pas à jour :
  elle montre la valeur d'avant jusqu'au rejeu. Non traité ici.
- Web : pas de lecteur intégré (onglet externe), donc aucun suivi automatique ;
  seule la relecture au retour sur l'onglet rattrape une lecture faite sur un
  autre appareil.

## ✅ Corrigés le 2026-12-07 — navigation (`fix/navigation-retour`, non fusionnée)

| Symptôme | Cause racine | Correction |
|---|---|---|
| « Je ne peux plus revenir en arrière » après « Se reconnecter » (notifications, lecture partagée) | `push('/login')` : la connexion empilée a `PopScope(canPop: false)` | `goToLogin` / `goToLoginCallback` ; fil de détente |
| Pas de flèche retour sur `/notifications`, la page « adresse inconnue », les pages web de lecture | `AppBar` sans `leading` : rien en lien direct | `AppBackButton` (fallback logique) |
| Lien direct : une maison au lieu d'une flèche | `AppBackButton` montrait `home_outlined` | Toujours une flèche ; `go(fallback)` |
| Retour d'une fiche : la bibliothèque repart du haut | Bandeau inséré (action en cours, hors ligne) → `Expanded` décalé → liste recréée sans mémoire | `Expanded` à clé + `PageStorageKey` |
| Liste rechargée (état « chargement ») pendant la fiche → retour en haut | Aucune `PageStorageKey` | `PageStorageKey` sur les listes principales |

### Résiduels connus
- Accueil : après « Modifier le profil », `LoadUserInfo` émet
  `HomePageActionInProgress` (sans recommandations) : la rangée « Pour vous »
  disparaît un instant. Sa position revient (clé), la hauteur de page saute.
- Carrousel d'accueil sorti de l'écran : son bloc est recréé avec l'aperçu
  seul ; la position est rétablie dans la limite de cet aperçu.
- Lien direct sur une sous-page web (`/home/section/x` ouvert depuis
  Recherche puis F5) : le retour mène à l'onglet du chemin (Accueil), pas à
  l'onglet d'origine (inconnu après F5).

## ✅ Corrigés le 2026-12-07 — démarrage hors ligne / connexion lente (`fix/hors-ligne-demarrage`, non fusionnée)

Signalement : « hors connexion ou en très faible connexion, l'app ne veut même
pas s'ouvrir, elle ne charge pas les données en cache ».

| Symptôme | Cause racine | Correction |
|---|---|---|
| App bloquée sur « Chargement… » (connexion lente, wifi captif) | `StartupPage` attendait **en série** avant de naviguer : vérif de version `http.get(version.json)` **sans délai**, puis rafraîchissement de session (15 s), puis « Quoi de neuf ? » (même requête, **sans délai**, refaite après un échec) | `StartupSessionGate` (pur) : budget 1,5 s pour le refresh, puis accueil ; refus tardif → `clearSessionTokens()` (invitation, pas de redirection). Version + « Quoi de neuf ? » en arrière-plan, fenêtres sur le navigateur racine. `AppUpdateService` : délai 6 s, requête partagée, échec non mémorisé |
| Écrans en chargement sans fin, cache jamais servi | `HttpService` : **aucun** délai sur les requêtes → ni `TimeoutException`, ni repli cache | Délai par défaut 10 s (`HttpService.defaultTimeout`), 5 s pour les appels non essentiels du démarrage (`startupTimeout`, consentement RGPD). `TimeoutException` → `FailureMode.network` (déjà classé) |
| Fiche en cache invisible tant que le réseau ne répond pas | `DetailBloc` : l'affichage du cache attendait `_enrichWithLibraryInfo` → `GET /library/all` | Enrichissement **cache seul** pour l'affichage immédiat (`LibraryService.getCachedLibraryEntry`) |
| Stats : spinner puis « aucune statistique en cache » après tirer-pour-rafraîchir hors ligne | Pas de cache affiché d'abord ; `invalidateCache()` **effaçait** les données avant l'appel | Cache affiché d'abord ; l'invalidation n'efface que l'horodatage |
| Profil en chargement (cache > 7 j) ; infos utilisateur perdues hors ligne | Cache expiré → attente réseau ; `forceRefresh` effaçait le cache **avant** l'appel | Cache servi tout de suite + rafraîchi en arrière-plan ; `forceRefresh` n'efface plus rien avant succès |
| Recommandations de l'accueil en squelette | Utilisateur puis recos chargés **en série**, cache recos servi seulement s'il a < 2 h | Cache recos affiché d'abord, chargements en parallèle |
| Couvertures manquantes hors ligne | Cache image par défaut plafonné à **200 fichiers** | `CoverCacheManager` : 2000 fichiers, 60 jours (mobile) |
| Consentement RGPD jamais revérifié après un échec | Contrôle fait une fois, `null` silencieux | Délai 5 s, retenté au retour au premier plan |

### Résiduels connus, assumés
- **Refresh token expiré localement + hors ligne** : le garde du routeur
  (`AuthSession.restore` → `signedOut`) et `StartupPage` envoient toujours à
  `/login`, même avec un cache. Servir le cache ici demande un nouvel état de
  session (« jetons morts, cache présent ») : chantier à part.
- Couvertures déjà en cache dans l'ancien cache par défaut : non reprises par
  `CoverCacheManager` (re-téléchargées au premier affichage en ligne).
- Le refresh de session garde 15 s (rotation du refresh token : couper plus
  tôt une réponse que le serveur a déjà appliquée ferait perdre la session).
- Le démarrage attend encore, avant `runApp`, l'initialisation des
  notifications (dont la demande de permission Android 13+ au 1er lancement)
  et de la tâche de fond : local, pas réseau, non modifié.
- L'app s'ouvre sur l'accueil, pas sur la « dernière page » visitée.
- `google_fonts` télécharge la police au premier lancement : non bloquant
  (police de repli), non modifié.

## ✅ Corrigés le 2026-10-13 — lecteur (`feat/lecteur-detection-barre`, non fusionnée)

| Symptôme | Cause racine | Correction |
|---|---|---|
| Lien de lecture cassé / faux chapitre sur un site à URL sans numéro (`/read/<série>/<uuid>`) | Le motif `c(\d+)` (cherché dans toute l'URL, lookahead sans effet) trouvait un chapitre dans l'UUID (`…-c41b-…` → 41) ; `buildUrlForChapter` réécrivait ensuite ce morceau d'UUID et `_updateNextLinkFrom` l'enregistrait | `ChapterUrlHeuristics.maskOpaqueIds` (UUID, jetons hexadécimaux) avant les motifs ; `cN` jamais suivi d'une lettre ou d'un chiffre ; remplacement au même index |
| aniverse.fr : aucun suivi de chapitre | Le numéro n'est que dans la page (titre, JSON-LD) | `PageChapterParser` + `PageChapterProbe`, utilisés seulement si l'URL n'a pas de numéro |
| Barre du haut « tout ou rien » : un infime retour la montrait entière | Seuil de 24 px **physiques** (≈ 8,7 dp) et bascule binaire | Barre au prorata du défilement, en pixels logiques, recalage à la moitié |

### Résiduels connus, assumés
- Chapitres décimaux (271.5) lus dans la page : non suivis (l'app compte des
  entiers) ; 271 → 272 l'est.
- Site qui change le titre AVANT l'adresse (lecture en continu) : le lien de
  lecture peut viser le chapitre précédent (un chapitre déjà lu).
- Saut ou « Avez-vous fini ? » sur un chapitre lu dans la page : le lien de
  lecture n'est pas mis à jour (aucune adresse connue pour la suite).
- Bas de chapitre : au premier mouvement depuis « barre visible », la page
  reprend la hauteur de l'écran ; le navigateur peut reculer d'une hauteur de
  barre (à mesurer sur appareil).
## ✅ Corrigés le 2026-10-13 — lecture partagée (`fix/progression-lecture-partagee`)

| Symptôme | Cause racine | Correction |
|---|---|---|
| « Ma progression » refusée (105 → 124, téléphone et web) | La ligne ne faisait qu'ouvrir la fiche ; au retour, le groupe (et la carte de la fiche, chargée une fois) affichaient l'ancienne valeur. Sur la fiche, tout échec → `DetailError` (texte FR en dur) remplaçant la page, « Réessayer » rechargeait ; un chargement en vol réaffichait 105 après l'enregistrement | Fenêtre « Ma progression » + `ChapterProgressService` (issue typée), groupe relu, `DetailActionFailed` sans quitter la page, garde `_keepNewerProgress` |
| Retour à appuyer N fois | Fiche → `push` groupe, groupe → `push` fiche : 2 pages par aller-retour, chacune avec son poll de 30 s | `pushOrPop` + poll suspendu hors premier plan (`RouteVisibilityListener`) |
| Lien copié sur le chapitre 1 / presse-papiers muet | « Moi » introuvable (profil en cache vide) → repli silencieux sur 1 ; `Clipboard.setData` sans garde ; données jusqu'à 30 s | Action désactivée et expliquée, groupe relu, erreur + lien affiché |
| Progression hors ligne perdue | Rejeu : 406 abandonné en silence ; lecteur hors ligne : résultat ignoré | Rattrapage du 406 affirmé, refus annoncé, `_commitChapter` vérifie |
| Note qui « saute » | Rollback muet | Rollback + message |
| Ajout « déjà présent » en échec | 400/409 traités comme refus | Succès (en ligne et rejeu) |

Côté serveur (autre chantier) : 503/500 si le rafraîchissement MangaUpdates
de `checkManga` échoue, 429 d'un throttle global partagé derrière le proxy.
L'app affiche désormais la raison (code HTTP, limite) et propose de réessayer.

⚠️ Préexistant, non lié : `test/features/reader/reader_invariants_test.dart`
(« mode téléchargement… aucune détection ») échoue sur une copie Windows
(`core.autocrlf=true`) : le test cherche `'if (!_readOnlyMode &&
'` dans un
source en CRLF. Vert en CI (LF).

---
## ✅ Corrigés le 2026-10-13 — social et notifications (`feat/notifications-lecture-partagee`)

| Symptôme | Cause racine | Correction |
|---|---|---|
| Demande d'ami jamais notifiée | `FriendsBloc` recréé à chaque ouverture avec `_lastPendingCount = -1` : premier chargement toujours silencieux | Notifications locales déplacées dans `NotificationCountsService` + `NotificationAlerter` (première passe silencieuse par source, une seule fois) |
| Recommandation reçue : rien sur la fiche, pastille qui reste allumée | Partages jamais affichés sur la fiche ; `mark-seen` répond 201, le client exigeait 200 → échec silencieux | `ReceivedShareBanner` ; tout 2xx accepté (`isHttpSuccess`) |
| « Recommander une œuvre » pris pour un envoi à un ami | Vote communautaire et envoi à un ami appelés pareil | « Suggérer un titre similaire » vs « Recommander à un ami » (7 langues) |
| Recherche d'amis : « Aucun utilisateur trouvé » sur une erreur, résultats périmés, envoi au premier appui | Erreur stockée jamais affichée ; recherches concurrentes ; aucun garde | Erreur affichée, numéro de génération, confirmation, relation par résultat |
| Ami fantôme dans « Lire à deux » → 403 brut | Cache amis 24 h ; `e.toString()` affiché | Cache 5 min + relecture forcée ; `userFacingErrorMessage` |
| « Supprimer » sur le commentaire d'un autre → 403 ; « Signaler » toujours en échec | Menu sans contrôle d'auteur ; `report` répond 201 | Menu selon l'auteur ; 2xx accepté |
| Profil vide pendant 7 jours après un 429 | `/user/information` lu et mis en cache quel que soit le code | Lecture et cache sur 200 uniquement |

### ⚠️ Restes connus (non traités ici)

- Libellés des **canaux** Android de notifications en français en dur
  (`NotificationChannel`) : affichés dans les réglages système.
- Contenu `'[supprimé]'` en dur après suppression d'un commentaire
  (`CommentsBloc._onDelete`, préexistant).
- Toucher une notification **système** n'efface pas la ligne du centre
  (sauf demandes d'ami / recommandations, marquées lues par le serveur).
- Une hausse ET une baisse du nombre de non lues entre deux interrogations
  (une lue ailleurs, une nouvelle) peuvent masquer l'annonce de la nouvelle :
  le centre la montre quand même.
- `ReadingGroupsBloc` affiche encore `e.toString()` dans ses états d'erreur.
- `test/features/reader/reader_invariants_test.dart` échoue sur un checkout
  Windows en CRLF (le test cherche `\n`) — préexistant, sans lien.
## ✅ Corrigés le 2026-10-13 — navigation web (`fix/navigation-web`)

| Symptôme | Cause racine | Correction |
|---|---|---|
| F5 → accueil ; aucune page n'a d'URL | Pas de `usePathUrlStrategy` (URL `/#/…`) ; `optionURLReflectsImperativeAPIs` à `false` : ~50 `context.push` ne touchaient jamais l'URL, figée sur `/#/home` ; onglets sans URL (`PageView` interne) | URL réelles, pages empilées avec URL, `StatefulShellRoute` (une URL par onglet) |
| Retour du navigateur → page de connexion | Aucune transition d'auth ne remplaçait l'historique (`[/, /login, /home]`) ; aucun garde | `AuthNavigation` (Router.neglect), garde `resolveAuthRedirect` |
| « Le bouton retour est bizarre » | go_router signale chaque retour in-app comme une NOUVELLE entrée (même URL partout avant) : l'écran quitté restait « en avant », le retour navigateur le rouvrait | `HistoryAwareRouteInformationProvider` : vrai `history.go(-n)` |
| `await context.push(...)` jamais terminé après un retour navigateur | go_router recrée la pile restaurée avec des `Completer` neufs (flutter/flutter#128122) | `reconcileImperativeCompleters` |
| Extras perdus au retour navigateur (titre, couverture) ; `/profile/edit` en F5 → « Données utilisateur manquantes » | Pas d'`extraCodec` ; pages dépendantes de l'extra | `RouteExtrasCodec` ; `ProfileEditLoader`, nom d'ami retrouvé |
| Pop dans le vide (écran blanc) sur une page ouverte par lien direct | `context.pop()` / `Navigator.pop` nus | `popOrGo`, `AppBackButton` |
| Redirection forcée vers la connexion depuis la bibliothèque | `message.contains('InvalidCredentials')` (interdit, minifié en release web) | Bandeau typé (`requiresReauth` / `AuthSession`) |
| Curseur jamais « main », carrousels inutilisables à la souris, onglets changés par le pavé tactile | `GestureDetector` nus ; souris absente de `dragDevices` ; `PageView` des onglets sensible au pavé | `HoverFeedback`, `ClickableCursor`, `AppScrollBehavior`, flèches, `MainTabsPager` |
| Ancienne version de l'app (mois) jusqu'à l'effacement des données du site | Service worker « hors ligne d'abord » de `flutter build web` + nginx 30 j `immutable` sur des fichiers sans hash | Build sans service worker, interrupteur d'arrêt, nettoyage `index.html`, nginx revalidé, bandeau « Recharger » |

Constats laissés ouverts :
- **En-têtes de sécurité nginx inopérants** : `add_header` dans un `location`
  annule ceux du `server` ; en prod, aucune CSP n'est envoyée (nosniff /
  X-Frame-Options viennent de l'amont). La CSP écrite bloquerait CanvasKit et
  Google Fonts (`connect-src`) : à élargir avant de l'activer.
- **`reader_invariants_test` « mode téléchargement »** échoue sur une copie
  Windows (`core.autocrlf=true`) : le test cherche `'if (!_readOnlyMode &&\n'`
  dans un source en CRLF. Préexistant, sans lien avec la navigation.
- Après un F5, l'historique antérieur n'est pas connu de l'app : un retour
  in-app y ajoute une entrée (jamais de faux retour).

## ✅ Corrigé le 2026-10-06 (après v0.18.0) — lecteur pas vraiment plein écran

| Symptôme | Cause racine | Correction |
|---|---|---|
| Barre du haut cachée : « 2 cm de blanc » en haut ; bande ajoutée en bas | Protection des pages à boutons appliquée au lecteur : `SafeArea` autour de la page + `SystemBarsInset` global | `SystemBarsInset` coupé sur les routes de lecture ; mode immersif quand la barre est cachée |

## ✅ Corrigés le 2026-10-06 — retours utilisateurs d'octobre

| Symptôme | Cause racine | Correction |
|---|---|---|
| Déconnexions en lisant sur téléphone + tablette | Verrou de refresh posé après une lecture asynchrone → deux échanges du même jeton ; l'API supprimait l'ancienne session → 401 au second → jetons effacés. Aussi : tout `catch` imprévu (coupure au réveil `ClientException`) = « rejet » ; gardes API en 403 sans refresh | `SessionRefresher` (vrai échange unique, refus = 401/403 JSON seulement) ; API : rotation tolérante (rejeu 2 min, verrou de ligne), gardes 401, tolérance d'horloge 30 s |
| « Mode hors ligne » en ligne + « 112 Closure: (int) => String… » | Traduction à paramètre non appelée ; libellé écrasé (badge non flexible) ; file rejouée seulement sur transition réseau, sans fusion ni abandon ; écritures en file = échec → ré-essais → doublons | Bandeaux refaits ; `OfflineQueuePolicy` + `SyncService` (rejeux multiples) + `OfflineReplayService` ; en ligne sans session → invitation à se reconnecter |
| Fenêtres empilées au double appui | Aucun garde | `app_modals.dart` + fil de détente |
| Boutons cachés sous la barre à boutons | Android 15 bord à bord (targetSdk 35) | `SystemBarsInset` |
| Pastille de notification absente / ne mène nulle part | Badge créé sans `setState` ; total sans détail | `NotificationCountsCubit`, pastilles par ligne, défilement vers la section |
| « Si vous avez aimé » vide hors titres célèbres | Liste limitée aux `manual` (2,6 % des titres) | Suggestions `category` MU incluses (`muSuggested`) |
| Bloc « rouge avec texte noir » | `ColorScheme.light/dark` sans conteneurs → `primaryContainer` = rouge plein | Conteneurs M3 calculés depuis la couleur de marque |
| Huawei : déverrouillage impossible | `biometricOnly: true` (visage Huawei non exposé à Android) | Secours code / schéma de l'appareil |

## ✅ Corrigés le 2026-09-30 — retours utilisateurs (`claude/brave-pasteur-gszxre`)

| Symptôme | Cause racine | Correction |
|---|---|---|
| Bibliothèque qui « clignote » (1re ouverture, frappe, appui dans la recherche, geste retour maintenu) | `FutureBuilder(future: _filterMangas(...))` créé **dans `build`** : chaque reconstruction repassait en attente → indicateur à la place de la liste → lignes et images recréées ; + un `FutureBuilder` par ligne (lecture des préférences) ; + `LayoutBuilder` reconstruit à chaque image du clavier ; + chargements concurrents entrelacés | Filtrage synchrone mémorisé, compteur par chargement, clés `muId`, génération de chargement. Fil de détente `library_rendering_invariants_test.dart` : **aucun `FutureBuilder` dans le rendu de la bibliothèque** |
| « Le changement du nom d'utilisateur n'est jamais appliqué » | Le `displayName` était enregistré, mais l'en-tête du profil et la salutation affichaient `username` (immuable). Aussi : avatar data URL renvoyé à chaque sauvegarde → 413 (> 100 ko) | Nom à afficher affiché partout ; avatar renvoyé seulement s'il change ; API : corps JSON 300 ko |
| Historique : « My » puis « My Hero » | `_runSearch` (déclenché par la temporisation de frappe) écrivait dans l'historique | Historique alimenté par les seules recherches validées |
| Genres populaires → titres contenant le mot | La pastille tapait le genre dans la barre (recherche par titre) | Page du genre (`/home/section/genre:<G>`) |

## 🐛 Ouvert — lien Discord expiré (hors code)

Retour utilisateur : « le groupe Discord est expiré ou supprimé, aucun moyen
d'envoyer des retours depuis l'appli ». Le lien d'invitation relève de la
gestion du serveur Discord (nouvelle invitation permanente à créer) — non
traité dans le code. L'invitation est écrite en dur à **deux** endroits :
`lib/features/profile/views/profile.dart` (`_onOpenDiscord`) et
`lib/features/manga/views/web_view_io.dart` (aide du lecteur) — les deux à
remplacer par la nouvelle invitation. Piste : un formulaire de retour intégré (`POST
/feedback`) ne dépendrait plus d'un lien externe.

## ⚠️ À valider en production — fiches auteur MangaUpdates

`GET /authors/:authorId` lit `/v1/authors/{id}` et `/v1/authors/{id}/series`.
L'hôte `api.mangaupdates.com` était **injoignable depuis l'environnement de
développement** (politique réseau) : le format a été codé d'après la
documentation publique, avec un lecteur défensif (`mu-author.mapper.ts`, API).
Si la liste des œuvres revient vide pour un auteur connu, vérifier la forme
réelle de la réponse `series`.

---

## ✅ Corrigé le 2026-09-09 — classement des recommandations déterministe

**Découvert le 2026-09-09** (`feat/reco-order-dismiss`), **corrigé à la source**
côté API (`fix/reco-order-stable`, PR #86).

Symptôme d'origine : les recommandations de l'accueil n'étaient pas dans le même
ordre une fois la liste dépliée. Ce n'était pas le cache client. `limit` et
`offset` faisaient partie de la clé de cache serveur : deux tailles de page =
deux calculs complets et indépendants, et le calcul n'était pas reproductible.

Mesuré sur la base de production : **21 à 51 positions sur 202-232** ne se
distinguaient que par un score strictement égal — 10 à 22 % du classement final
laissé à l'ordre de lecture de Postgres.

**Ce qui a été corrigé côté serveur** — les quatre points de la liste
« correction à faire » qui figurait ici, plus le défaut latent :

| Correction | État |
|---|---|
| `limit` / `offset` hors de la clé de cache (`flat:<genre>`) | ✅ |
| Liste canonique cachée, `slice` appliqué **après** le cache (hit comme miss) | ✅ |
| Vivier cold start indépendant de `limit` / `offset` | ✅ |
| Départages secondaires par `mu_id` sur tous les tris précédant une troncature, `ORDER BY` totaux | ✅ (9 emplacements, dont 4 non repérés ici) |
| Plancher sur `limit` (`limit=-1` donnait `slice(0, -1)`) | ✅ |

**Vérifié** : sources ramenées à `452ea39`, 6 des 12 cas de stabilité échouent ;
642 tests verts sur la branche. Script de contrôle sur la base de production en
lecture seule : `npm run verify:reco-order -- --user=<id>` (dépôt API).

### Résiduels connus, assumés

- **`RecoCacheService` est en mémoire et mono-instance.** Une seconde instance
  d'API rendrait deux ordres différents. À traiter le jour où l'API est
  répliquée.
- **Seuil discret `CATALOG_MIN_POOL` (150).** Un vivier qui passe de 149 à 151
  bascule toute la composition. Figé pendant la durée du cache, donc invisible
  entre deux écrans ; peut changer d'une fenêtre de cache à l'autre.
- **`interleaveByTypeMix` normalise ses parts sur tout le vivier.** Déterministe
  à vivier fixé — laissé tel quel volontairement : y toucher changerait le
  classement, ce qui n'était pas l'objet du correctif.
- Aux **frontières de cache** (expiration du TTL, mutation de bibliothèque), une
  colonne `type` nouvellement remplie par l'hydratation nocturne peut reclasser.
  C'est une amélioration de donnée, pas une instabilité.

**L'atténuation côté application est conservée** : les deux écrans partagent une
seule page canonique (`lib/features/recommendations/recommendations_paging.dart`).
Elle n'est plus le seul rempart, mais elle garde son intérêt propre — ouvrir
« Tout voir » ne coûte plus aucune requête.

---

## ✅ Corrigés le 2026-09-06 — position de lecture (`feat/reading-position-client`)

Diagnostic complet conservé ici : ces quatre défauts se combinaient pour
ramener l'utilisateur au mauvais endroit, et trois d'entre eux étaient
**silencieux** (aucune erreur, aucun log anormal).

### 1. La position ≥ 85 % n'était jamais sauvegardée

`scroll_position_service.dart` faisait `return` **sans écrire** dès que la
position dépassait `kReadingEndThresholdPercent`, au motif que « la popup prend
le relais ». Le raisonnement d'origine ne tient plus depuis que « Non » est une
réponse possible et respectée (PR #63) : on lisait jusqu'à 95 %, on répondait
« Non » à la question de fin de chapitre — ou on sortait sans modale — et la
réouverture repartait bien plus haut, sur une position périmée.

**Correction** : la position est écrite **quelle que soit la profondeur**. La
garantie « on ne rouvre pas un chapitre terminé en son milieu » repose désormais
sur la **suppression** de la position à la validation du chapitre
(`deleteScrollPosition` + `ReadingPositionService.forget`), doublée d'un verrou
pur (`ReadingResumePolicy` refuse tout chapitre `<= dernier lu`).

### 2. Les garde-fous de restauration étaient inertes sur Android

Les trois gardes de `restoreScrollPosition` parsaient le retour de
`evaluateJavascript` en supposant une **chaîne JSON**
(`split('"scrollY":')`, `contains('"scrollY":')`) alors que le plugin Android
rend déjà une **`Map`**. La condition était donc toujours fausse, la garde
« ne pas restaurer si l'utilisateur a déjà défilé » ne s'exécutait **jamais**,
et la page sautait sous les doigts de l'utilisateur pendant le chargement.
`reading_progress_helper.dart` traitait pourtant les deux formes depuis
toujours — le bug venait de la divergence entre deux copies.

**Correction** : `WebViewResultParser` (accepte `Map` **et** `String`), utilisé
par `ReaderViewportProbe`, seul point de contact JavaScript du lecteur.
Verrouillé par `webview_result_parser_test.dart` et le fil de détente.

### 3. Course entre restauration et timer de sauvegarde

Le tick périodique (5 s) mesurait la page encore en haut pendant la
restauration et écrasait la position qu'on était en train de restaurer, sans
qu'aucune nouvelle tentative ne soit faite.

**Correction** : les écritures sont suspendues pendant une restauration
(`_restoreInProgress`), et la restauration **vérifie puis retente** jusqu'à
3 passes — les images d'un scan continuent de charger après `onLoadStop`, le
document s'allonge et le premier `scrollTo` atterrit trop haut.

### 4. Positions locales ni scopées ni purgées

`scroll_position_<muId>_<chapitre>` vivait dans `SharedPreferences`, hors du
trousseau sécurisé, sans aucun lien avec le compte connecté. Sur un appareil
partagé, l'utilisateur suivant rouvrait un manga au milieu d'un chapitre jamais
ouvert — et, avec la synchronisation serveur, son premier enregistrement aurait
renvoyé la position de quelqu'un d'autre.

**Correction** : `purgeUserScopedCache()` balaie aussi `scroll_position_*` et
`reading_position_*` dans `SharedPreferences`, aux **mêmes deux déclencheurs**
que le reste du cache (déconnexion explicite, changement de compte) — jamais
l'invalidation automatique de session. `AuthService._purgeCache()` vide en plus
l'état en mémoire de `ReadingPositionService`.

---

## ⚠️ Dette connue, non traitée ici

- `lib/features/reader/views/offline_reader_view_io.dart` : **464 lignes**
  (limite 400). Déjà à 449 sur la branche parente ; +15 lignes pour la remontée
  de position hors ligne. Découpage à prévoir dans une session dédiée.
- `lib/features/manga/views/web_view_io.dart` : **1 374 lignes**. Aucune
  logique métier n'y a été ajoutée (tout est passé par des services et des
  classes pures), mais le fichier reste très au-dessus de la limite.

---

## 🐛 Problèmes Actifs

### Google Sign-In : OAuth client **Android** absent de la console GCP
- **Module** : auth (Google Sign-In mobile)
- **Sévérité** : 🔴 Critique (la connexion Google ne fonctionne pas du tout)
- **Découvert le** : 2026-07-03
- **Statut** : Actif — **action manuelle console Google Cloud requise**

**Description** : le flux natif Credential Manager (`google_sign_in` v7) exige un
OAuth client de type **Android** (package + SHA-1 de signature) dans le projet
GCP `43781664315`, en plus du client Web utilisé comme `serverClientId`. Aucun
client Android n'est déclaré → le sélecteur de compte s'affiche (UI système)
puis Google refuse d'émettre l'idToken après le choix du compte.

**Diagnostic 2026-07-03 (vérifié)** : le client Web `43781664315-4qruuj…` existe
toujours ; le `GOOGLE_CLIENT_ID` de prod (lu dans la redirection `GET
/auth/google`) est identique au `serverClientId` hardcodé → pas de mismatch
d'audience. Par élimination : client Android manquant/mauvais SHA-1.

**Solution (console GCP → APIs & Services → Credentials → Create OAuth client ID)** :
1. Type **Android** — package `com.example.manga_tracker`, SHA-1
   `F8:A8:85:63:C1:62:9C:12:06:65:29:14:59:DE:1F:2A:9A:5F:52:4B`
   (cert du keystore `upload` — celui de l'APK GitHub Releases, vérifié sur v0.11.0).
2. (Dev) Type **Android** — package `com.example.manga_tracker.dev` + SHA-1 du
   keystore debug (`keytool -list -v -keystore ~/.android/debug.keystore -alias
   androiddebugkey -storepass android`).
3. Ne PAS toucher au client Web (il sert d'audience à l'API et au flux web).
4. À la migration Play Store : ajouter le SHA-1 de re-signature Play App Signing.

Le code affiche désormais un message dédié (`googleLoginConfigError`) et logge
le code d'erreur (`adb logcat | grep GoogleSignInException`) pour confirmer.

---

### `key.properties` versionné dans git
- **Module** : android signing
- **Sévérité** : 🔴 Critique
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : `android/key.properties` est versionné. Ce fichier contient le mot de passe du keystore Android.

**Impact** : Si le keystore (`upload-keystore.jks`) est aussi versionné ou exposé, signature de l'app compromise. Risque réel pour la release Play Store.

**Solution** :
1. `git rm --cached android/key.properties android/app/upload-keystore.jks` (si présents)
2. Ajouter au `.gitignore` :
   ```
   android/key.properties
   android/app/*.jks
   android/app/*.keystore
   ```
3. Stocker le keystore hors repo (1Password, GitHub Secrets en base64)
4. **Rotation du mot de passe keystore** si exposé publiquement

---

### `workmanager` Android-only sans abstraction
- **Module** : `lib/features/manga/services/chapter_check_background_service.dart`
- **Sévérité** : 🟠 Haute (bloque iOS/Web)
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : Le service de vérification périodique des nouveaux chapitres utilise `workmanager` directement, sans abstraction.

**Impact** : Aucune périodicité possible sur iOS et Web. Les notifications de nouveaux chapitres ne fonctionneront que sur Android.

**Solution** : Créer une interface `BackgroundTaskService` dans `core/services/` avec implémentations Android (workmanager), iOS (BGTaskScheduler), Web (service worker ou polling). Voir `.claude/docs/cross-platform.md`.

---

### `AndroidFlutterLocalNotificationsPlugin` explicite
- **Module** : `lib/features/manga/services/notification_service.dart` (lignes 41-44)
- **Sévérité** : 🟠 Haute (bloque iOS)
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : `notification_service.dart` instancie explicitement `AndroidFlutterLocalNotificationsPlugin`. Pas de fallback Darwin pour iOS.

**Impact** : Notifications locales non fonctionnelles sur iOS.

**Solution** : Ajouter `DarwinInitializationSettings` dans la conf, instancier la plugin via `flutter_local_notifications` standard (multi-plateforme), encapsuler derrière une interface `NotificationService`.

---

### `dart:io` direct dans `lib/`
- **Module** : multiple (audit `grep -rn "import 'dart:io'" lib/`)
- **Sévérité** : 🟠 Haute (bloque Web)
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : Plusieurs fichiers importent `dart:io` directement (notamment dans `features/download/`). `dart:io` n'existe pas sur le Web.

**Impact** : `flutter build web` échouera dès qu'on touchera ces fichiers.

**Solution** : Remplacer `File` / `Directory` par `path_provider` quand possible. Pour les téléchargements, abstraire derrière un service plateforme.

---

### iOS et Web scaffoldés mais pas wirés
- **Module** : `ios/`, `web/`
- **Sévérité** : 🟡 Moyenne
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : Les dossiers `ios/` et `web/` existent (scaffolding Flutter par défaut) mais aucun travail spécifique n'a été fait : pas de signing iOS, pas de PWA manifest pour Web, pas de tests sur ces plateformes.

**Impact** : Les builds iOS/Web ne sont pas prêts pour distribution.

**Solution** : Suivre les skills `/ios-readiness` et `/web-readiness` quand le moment viendra de wirer ces plateformes.

---

### Pas de `Platform` guards
- **Module** : transverse
- **Sévérité** : 🟡 Moyenne
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : Aucune utilisation de `Platform.isAndroid` / `Platform.isIOS` / `kIsWeb` dans le code. Tout est implicitement Android.

**Impact** : Code écrit avec l'hypothèse Android implicite — risque de crash sur iOS/Web pour toute fonctionnalité native.

**Solution** : Lors de chaque ajout d'API native, encapsuler dans un service abstrait + impl plateforme. Voir `.claude/skills/cross-platform-audit/SKILL.md`.

---

### Pas de `AppSpacing` token
- **Module** : `core/theme/`
- **Sévérité** : 🟢 Basse
- **Découvert le** : 2026-05
- **Statut** : Actif

**Description** : Les paddings sont hardcodés (`EdgeInsets.all(16)`, etc.) au lieu d'utiliser un token.

**Impact** : Inconsistance dans les espacements, difficile à modifier globalement.

**Solution** : Créer `lib/core/theme/app_spacing.dart` avec `xs/s/m/l/xl/jumbo`. Migration progressive des paddings existants.

---

### Les `ContentBlocker` du lecteur n'ont jamais été actifs
- **Module** : `features/manga/views/web_view_io.dart` + `ad_blocker_service.dart`
- **Sévérité** : 🟡 Moyenne
- **Découvert le** : 2026-08-31 (en diagnostiquant la boucle Cloudflare)
- **Statut** : Actif — **non corrigé volontairement**

**Description** : `_cachedBlockers` est peuplé par un `await` lancé depuis
`initState`, mais `build()` s'exécute avant que ce `Future` n'aboutisse. La
WebView est donc créée avec `contentBlockers: []`. Or `initialSettings` n'est
lu **qu'une seule fois, à la création** : le widget `InAppWebView` n'a aucun
`didUpdateWidget`, et `PlatformViewLink` ne rappelle `onCreatePlatformView`
que si le `viewType` change (ce qui n'arrive jamais). Le `setState()` de
`_loadBlockers()` / `_reloadBlockers()` ne pousse donc rien vers le natif.

**Conséquence** : la couche `ContentBlocker` (règle `BLOCK` sur les domaines
de pub **et** règle `CSS_DISPLAY_NONE`) est inerte depuis toujours. Le seul
blocage réellement effectif est le script JavaScript injecté.

**Pourquoi non corrigé ici** : l'activer via `controller.setSettings(...)`
rendrait soudainement actives des règles CSS très agressives
(`div[id*='ad-']`, `div[class*='ad-']`, `iframe[style*='z-index']`…) qui n'ont
jamais tourné en production. Risque de régression sur les sites qui
fonctionnent aujourd'hui — hors périmètre du correctif Cloudflare, à traiter
comme un chantier à part avec sa propre campagne de test.

**Solution** : ⚠️ **PAS via `controller.setSettings(...)`** — c'est
précisément l'appel qui a désactivé la protection anti-redirection en
v0.13.0 (il remplace l'objet de réglages entier, cf. décision du 2026-09-05
dans `decisions.md`). La seule voie sûre : charger les blockers **avant** de
construire la WebView (`FutureBuilder` sur `_getBlockers()` puis
`initialSettings`), après avoir revu et resserré la liste de sélecteurs CSS.

---

### `androidShouldInterceptRequest` ne se déclenche jamais
- **Module** : `features/manga/views/web_view_io.dart`, `features/reader/views/offline_reader_view_io.dart`
- **Sévérité** : 🟡 Moyenne
- **Découvert le** : 2026-08-31
- **Statut** : Actif — **non corrigé volontairement**

**Description** : le callback est branché sous son **nom déprécié**. Or côté
natif, `InAppWebViewClient.shouldInterceptRequest` est conditionné à
`customSettings.useShouldInterceptRequest` (défaut `false`), et l'inférence
automatique de ce réglage côté Dart ne teste que le nom moderne
(`params.shouldInterceptRequest`), jamais `androidShouldInterceptRequest`.
Le réglage n'étant pas posé explicitement, l'événement natif n'est jamais émis.

**Conséquence** : le blocage réseau supplémentaire côté Android est mort, et
la garde « ne pas bloquer les domaines de captcha » qu'il contient ne s'exécute
pas non plus (elle n'était donc ni utile ni nuisible).

**Pourquoi non corrigé ici** : l'activer mettrait en service un chemin de
blocage jamais exercé en production. Même raisonnement que ci-dessus.

**Solution** : renommer le callback en `shouldInterceptRequest` (l'inférence
posera alors le réglage), ou poser `useShouldInterceptRequest: true`
explicitement — puis retester le blocage de pub sur les sites de référence.

---

## ✅ Problèmes Résolus

### Téléchargement : chapitres vides, série interrompue, lien de lecture réécrit
- **Feature** : download / reader
- **Résolu le** : 2026-09-27 (branche `fix/reader-downloads`)
- **Symptômes** : « le téléchargement se lance avant même que la page ait
  chargé » (chapitre enregistré vide) ; « quand on télécharge plusieurs, ça
  ne télécharge pas les suivants ».
- **Causes** : déclenchement 2 s après `onLoadStop` sur simple présence de
  `cf_clearance` (déjà là pendant « Un instant… ») ; `src` (image
  d'attente) lu avant `data-src`, lui-même supprimé du DOM avant capture ;
  images demandées sans Referer/cookies (403 ignorés) ; chapitre sans image
  enregistré « terminé » ; double `pop` (dans `_downloadCurrentPage` ET
  dans l'appelant) qui fermait la fenêtre de téléchargement multiple ;
  attente de 5 min quand le lecteur se fermait sans rappel. Aggravant : le
  lecteur ouvert en mode téléchargement (`initialLastRead` factice)
  réécrivait le lien de lecture et lançait la sauvegarde de position.
- **Correctif** : voir le commit `fix(téléchargement)` —
  `DownloadReadinessPolicy`, `ChapterImageSource`, `OfflineHtmlResult`,
  `DownloadBatch`, `_finishAutoDownload` (une seule fermeture), mode
  téléchargement en lecture seule.
- **Verrouillé par** : tests `test/features/download/*` et groupe
  « mode téléchargement » de `reader_invariants_test.dart`.

### Lecteur : pubs en surimpression jamais retirées (pop-up « VPN activé recommandé »)
- **Feature** : reader (bloqueur de publicités)
- **Plateforme** : Android (code mobile-only)
- **Résolu le** : 2026-09-27 (branche `fix/reader-ad-overlays`)
- **Symptôme** : « certaines pubs qui apparaissent en plan par-dessus ne sont
  pas enlevées », bloqueur pourtant actif.
- **Cause racine (mesurée par DevTools sur manga-scantrad.io)** : la pop-up
  est un `<iframe>` SANS `src` (contenu écrit par script), enfant direct
  de `<html>` — hors `<body>` —, `position: fixed`, `z-index:
  2147483647`, 100 % de l'écran, sans id ni classe. Le script du bloqueur
  l'examinait bien, mais aucune règle ne pouvait le reconnaître (sélecteurs
  sur `src`/`data-*`, heuristique sur id/classe/dimensions 300×250) ; les
  seules règles sur `position: fixed`/`z-index` vivaient dans les
  `ContentBlocker`, jamais actifs. Aggravant : l'observateur ne surveillait
  que `<body>`.
- **Correctif** : passe « surimpressions » géométrique dans le script
  (`isAdOverlay`, seuils dans `AdOverlayRules`) : élément fixé à l'écran,
  au-dessus de tout (iframe ≥ 1000 et ≥ 30 % de l'écran, sans adresse ou
  d'un autre site ; autre élément ≥ 100000 et ≥ 50 %, sans image de
  chapitre), jamais un élément de défi ; défilement débloqué après retrait ;
  observateur sur `<html>` entier, mutations regroupées par image.
- **Validé** : page de test dans un navigateur (pop-up réinsérée retirée en
  1 ms, 9 fois sur 9 ; menu mobile, colorbox, lecteur plein écran du site,
  iframe du site et images conservés ; rien touché pendant un défi) puis sur
  appareil.
- **Limites connues (non traitées)** : petites notifications « push » fixées
  dans un coin (couvrent peu l'écran) ; calques à z-index modeste ;
  `ContentBlocker` et `androidShouldInterceptRequest` toujours inertes
  (voir Problèmes actifs) — un script publicitaire déjà chargé n'est pas
  arrêté, seul son affichage est retiré.
- **Verrouillé par** : `test/features/reader/ad_overlay_script_test.dart`.

### Lecteur : la vérification Cloudflare boucle — laissez-passer délivré puis refusé (v0.14.0 → v0.16.0)
- **Feature** : reader
- **Plateforme** : Android (code mobile-only)
- **Découvert le** : 2026-08-31 · **Résolu le** : 2026-09-27 (branche `fix/reader-cloudflare-handoff`)
- **Symptôme** : « on accepte, ça tourne dans le vide, ça supprime la
  sélection et on boucle sur l'écran de Cloudflare ». La même page passe dans
  Chrome sur le même téléphone.
- **Cause racine (mesurée sur Pixel 9 Pro XL, manga-scantrad.io, build
  `MT_READER_DIAG` + DevTools)** : Cloudflare **valide** le défi dans le
  lecteur et pose un `cf_clearance` neuf (cookie *Partitioned*), la WebView
  le **renvoie**, et le serveur répond quand même `403 cf-mitigated:
  challenge` 60 ms plus tard. Le script du défi a classé l'environnement du
  lecteur comme robot : scripts et pont JavaScript injectés par
  flutter_inappwebview (Android 1.1.3) dans **toutes** les frames
  (`window.flutter_inappwebview`, `window.print` remplacée — plus native),
  plus ce que le lecteur injecte. Preuve : la même page dans une WebView
  **brute** (webview_flutter, même moteur, mêmes cookies, même réseau) passe
  du premier coup, et son `cf_clearance` est ensuite **accepté** par le
  lecteur normal.
- **Hypothèses écartées par essais A/B sur appareil** : garde
  anti-redirection (coupée : boucle), en-tête `X-Requested-With` (Chrome +
  cet en-tête passe), UA normalisé de v0.13.0 (boucle), bloqueur de pub
  (coupé : boucle), IP/réseau (Chrome passe), vieux cookie (renouvelé à
  chaque tour).
- **Découvertes annexes** :
  - `requestedWithHeaderOriginAllowList: {}` est **sans effet** sur
    WebView 153 (fonctionnalité non supportée) : `X-Requested-With:
    <paquet>` est toujours envoyé.
  - `CaptchaDetectionService` ne reconnaît pas la page de défi actuelle
    (`captcha.check type=none` à chaque tour) : compteur de boucle et
    dialogue de sortie n'étaient jamais déclenchés.
  - Le téléchargement automatique partait sur la page « Un instant… »
    (déclenché par la seule présence de `cf_clearance`, déjà là pendant le
    défi) et le timer de position tournait sur cette page.
- **Correctif** :
  - `CloudflareChallenge` (pur, testé) : défi repéré à la **réponse** du
    document principal (`cf-mitigated: challenge` dans
    `onReceivedHttpError`), avant que le moindre script du défi ne tourne.
  - Le lecteur arrête aussitôt sa page (`about:blank`) et confie le défi à
    `ChallengeHandoffView` : WebView webview_flutter **sans aucun ajout**,
    posée par-dessus le lecteur (qui reste monté). Réussite lue dans le
    magasin de cookies (nouveau `cf_clearance`), puis rechargement de la
    page dans le lecteur : protection, bloqueur et suivi des chapitres
    intacts.
  - Pendant la délégation : `onLoadStop` ne fait rien (plus de
    téléchargement ni de position écrasée), et la sortie ne sauvegarde pas de
    position ni ne pose la question de fin de chapitre.
  - Boucle malgré tout (3 présentations en 90 s) : dialogue « Vérification
    bloquée » existant (navigateur externe).
- **Verrouillé par** : `test/features/reader/cloudflare_challenge_test.dart`,
  `challenge_handoff_banner_test.dart`, groupe « vérification Cloudflare »
  de `reader_invariants_test.dart` (la WebView de vérification n'injecte
  rien).
- **Leçon** : trois correctifs successifs (UA, en-têtes, cookies) reposaient
  sur des théories non mesurées ; seul le diagnostic sur appareil (journal
  `MT_READER_DIAG` + DevTools via `adb forward`) a tranché.

### Lecteur : la progression est décalée d'un chapitre dans le futur (v0.8.0 → v0.14.0)
- **Feature** : reader (en ligne **et** hors ligne)
- **Plateforme** : Android (code mobile-only)
- **Résolu le** : 2026-09-06 · **Branche** : `fix/reader-progress-semantics`
- **Symptôme** (mots de l'utilisateur) : « Quand on va à la fin d'un chapitre
  lu, qui est censé suivre automatiquement le chapitre, si on est au chapitre
  133 et qu'on va au chapitre 134, ça nous met "progression du chapitre 134".
  Ça nous décale d'un chapitre dans le futur. »
- **Commit fautif** : `cc586a0` (v0.8.0), amplifié par `59ab81e` (v0.12.1)
  qui a fait marcher la détection d'URL sur davantage de sites — le bug
  existait depuis un an mais ne se déclenchait que sur les sites où la
  détection fonctionnait.
- **Cause racine** : dans `_handleDetected` (`web_view_io.dart`), branche
  `ChapterChangeType.nextChapter`, le code faisait `await
  _commitIfNeeded(prev)` (correct : le chapitre quitté est terminé) **puis**
  `await _commitIfNeeded(newCh)` avec le commentaire « Sauvegarder aussi le
  nouveau chapitre comme lu (car on est dessus) ». **Arriver sur un chapitre
  n'est pas l'avoir lu.**
- **Effet en cascade — la modale de fin était structurellement morte** :
  après ce commit, `_lastCommitted == _currentChapter`, donc la garde
  `if (c != null && _lastCommitted < c)` de `_onWillPop` était **toujours
  fausse**. « Avez-vous fini le chapitre N ? » ne pouvait plus jamais
  s'afficher après un passage au suivant. Un bug de progression avait donc
  désactivé, en silence, une fonctionnalité entière — sans qu'aucun test ne
  le voie.
- **Trois défauts adjacents corrigés dans la foulée** :
  1. La modale était de toute façon **injoignable au geste retour** :
     `AndroidManifest.xml` porte `android:enableOnBackInvokedCallback="true"`,
     donc sur Android 13+ le retour prédictif **ignore** `WillPopScope`.
  2. Le dialogue de saut était **incohérent avec son propre texte** :
     `chapterSkipMessage` dit « Marquer {prev} comme lu ? » mais le code
     enregistrait `newCh - 1` — passer de 134 à 140 et répondre « oui »
     enregistrait **139** chapitres lus.
  3. `_handleDetected` était appelé **jusqu'à 3 fois par navigation**
     (`shouldOverrideUrlLoading`, `onLoadStart`, `onUpdateVisitedHistory`),
     n'était pas `await`é, et mettait `_currentChapter` à jour seulement
     après plusieurs `await` → enregistrements, notifications et entrées de
     journal en double, et transitions reclassées à tort.
  4. Le lecteur **hors ligne** enregistrait le chapitre **en silence** dès
     85 % de défilement, y compris depuis `dispose()` — là où aucune question
     ne peut être posée.
- **Solution** :
  - `ChapterCommitPolicy` (`features/reader/services/`, **pure** : ni
    Flutter, ni GetIt, ni réseau) porte toute la sémantique. Les deux
    lecteurs l'appellent et exécutent sa décision.
    « Chapitres lus » = **dernier chapitre TERMINÉ** : `nextChapter` → N
    seul ; `jumpForward` → N sur « oui » (le chapitre QUITTÉ) ;
    `jumpBackward` / `firstDetected` / `noChange` → rien ; sortie près de la
    fin de C avec C non enregistré → question, « oui » → C
    (`confirmedByUser: true`).
  - `WillPopScope` → `PopScope(canPop: false, onPopInvokedWithResult:)` sur
    les deux lecteurs, + garde de réentrance `_exitFlowRunning` + borne de
    temps `kNearEndMeasureTimeout` (3 s) sur la mesure « proche de la fin ».
  - Détections d'URL sérialisées et idempotentes (garde `_processingDetection`
    + `_lastHandledUrl` + file d'attente de profondeur 1).
  - `WidgetsBindingObserver` sur les deux lecteurs : position sauvegardée sur
    `paused` / `inactive`, **aucun** enregistrement silencieux.
  - Modales extraites (`ChapterCompletionDialog`, `ChapterSkipDialog`),
    tokens de thème, plus aucune couleur en dur dans le lecteur.
- **Garde-fous ajoutés** :
  - `chapter_commit_policy_test.dart` — 17 tests purs, dont le test de
    non-régression nommé d'après le bug : « arriver sur un chapitre ne le
    marque JAMAIS comme lu » (balaie les 5 transitions).
  - `chapter_completion_dialog_test.dart` — 6 widget tests sur les deux
    modales.
  - `reader_invariants_test.dart` — 10 fils de détente supplémentaires sur le
    source : réapparition de `_commitIfNeeded(newCh)`, retour de
    `WillPopScope`, disparition de la garde `chapter > lastCommitted`, de la
    garde de réentrance, de la borne de temps, de l'observateur de cycle de
    vie, de la sérialisation, ou réenregistrement depuis `dispose()`.
  - Sémantique inscrite dans la section « Lecteur en ligne — invariants » de
    `CLAUDE.md`.
- **Leçon** : *un commentaire qui justifie une écriture (« car on est
  dessus ») est le bon endroit où chercher un bug de sémantique.* Le code
  faisait exactement ce que son commentaire disait ; c'est la règle métier
  qui était fausse. Corollaire déjà connu et confirmé une deuxième fois : un
  défaut peut **désactiver une autre fonctionnalité en cascade** sans que
  personne ne s'en aperçoive — la modale de fin était morte depuis un an. Une
  règle métier tient dans une classe pure et testable, pas dans un `switch`
  au milieu d'une vue de 1277 lignes.
- **Reste à valider sur appareil** : voir `progress.md`.

### Lecteur : protection anti-redirection désactivée par le correctif Cloudflare (v0.13.0)
- **Feature** : reader
- **Plateforme** : Android (code mobile-only)
- **Résolu le** : 2026-09-05
- **Symptôme** : « Lorsque l'on lit un manga, j'avais fait exprès de couper
  toute possibilité d'être redirigé sur un lien qui n'est pas le lien qu'on a
  mis. Pour corriger le Cloudflare, tu m'as supprimé cette fonctionnalité :
  toutes les pubs, impossible de revenir en arrière. »
- **Cause racine** : le code du garde (`shouldOverrideUrlLoading`, qui annule
  toute navigation de la frame principale hors du domaine du lien) était
  **toujours présent**, mais n'était plus jamais appelé. Le correctif
  Cloudflare chargeait l'URL initiale après un
  `controller.setSettings(ReaderWebViewSettings.build(userAgent: …))`. Côté
  Android (`InAppWebView.java`), `setSettings` termine par
  `customSettings = newCustomSettings` : l'objet de réglages est **remplacé
  entier** par un objet neuf où `useShouldOverrideUrlLoading` vaut `false`
  (le plugin ne l'infère de la présence du callback que pour
  `initialSettings`). `InAppWebViewClient.shouldOverrideUrlLoading` teste ce
  drapeau et ne remonte plus rien à Dart → toutes les redirections passaient.
  Aucun test ne couvrait ce branchement, et **aucun test Flutter ne tournait
  en CI**.
- **Solution** :
  - Retour à `initialUrlRequest` + `initialSettings` posés une seule fois ;
    `useShouldOverrideUrlLoading: true` **explicite** ; `supportMultipleWindows`
    et `javaScriptCanOpenWindowsAutomatically` à `false` ; suppression du
    `setSettings` et du module `WebViewUserAgent`.
  - Décision extraite dans `ReaderNavigationPolicy` (pure) : même site →
    autorisé ; URL publicitaire → annulée ; frame principale vers un autre
    domaine → **annulée** ; vérification anti-robot → toujours autorisée.
  - Interrupteur (`Switch`) du bloqueur rétabli dans la barre d'actions
    (l'`IconButton` de v0.13.0 ne laissait pas lire l'état).
- **Garde-fous ajoutés** :
  - `reader_navigation_policy_test.dart` (règles, avec `AdBlockerService`
    réel) ; `reader_web_view_settings_test.dart` (chaque réglage invariant) ;
    `reader_invariants_test.dart` (fil de détente qui lit le source : callback
    branché, `useShouldOverrideUrlLoading: true`, **aucun `setSettings(`**,
    `initialUrlRequest`, bloqueur actif par défaut).
  - `.github/workflows/flutter-ci.yml` : `flutter analyze` + `flutter test`
    sur chaque PR (à déclarer check obligatoire sur master).
  - Section « Lecteur en ligne — invariants » dans `CLAUDE.md`.

### Mode hors ligne : cache jamais servi quand le token est expiré
- **Feature** : manga (détail) / library / home / search / stats
- **Résolu le** : 2026-08-31
- **Sévérité** : 🔴 Critique (le mode hors ligne était inutilisable)

**Symptôme utilisateur** : « Si le token n'est pas valide, ça ne l'affiche pas. »
Le détail d'un manga déjà consulté restait inaccessible hors ligne, et le
bandeau hors ligne apparaissait de façon erratique.

**Causes racines (deux, distinctes)** :

1. **Chemin d'erreur d'authentification jamais relié au cache.**
   `HttpService._addAuthHeaders` (`http_service.dart:135`) levait
   `InvalidCredentialsException` dès que les deux tokens étaient expirés
   *d'après l'horloge locale*, sans avoir contacté le serveur. Les BLoCs
   interceptaient cette exception **avant** le repli sur le cache, par
   comparaison de chaîne, puis `return` sec :
   `detail_bloc.dart:126-135`, `library_bloc.dart:97-103`,
   `homepage_bloc.dart:139-142`. Le détail déjà rendu depuis le cache était
   donc remplacé par un écran d'erreur, avec `isOffline: false` — d'où
   l'absence simultanée de contenu **et** de bandeau.

2. **Progression de lecture non mise en cache.**
   `LibraryService.getLibraryEntry` appelait `getUserSavedMangas()`, qui part
   au réseau sans aucun repli. C'est cette entrée qui porte « où j'en suis »
   (chapitres lus, statut). Hors ligne, l'exception était avalée par
   `DetailBloc._enrichWithLibraryInfo`, qui renvoyait le détail **non
   enrichi** : la fiche s'affichait comme si le manga n'était pas dans la
   bibliothèque. Même une fois la cause n°1 corrigée, le cas d'usage
   « je regarde où j'en suis dans le train » restait cassé.

**Causes secondaires du bandeau erratique** :
- `on SocketException` est du **code mort sur le web** : `package:http` y lève
  `ClientException`. Toute panne réseau web tombait dans le `catch` générique
  → `isOffline: false` (`search_bloc.dart`).
- La détection par chaîne `e.toString().contains('InvalidCredentialsException')`
  reposait sur `Object.toString()` — que dart2js minifie en release web — car
  la classe n'avait **pas** de `toString()`.
- Les 6 handlers de mutation de `LibraryBloc` et `_section()` de `HomePageBloc`
  **héritaient** `isOffline` de l'état précédent au lieu de le ré-évaluer.
- `DetailActionInProgress` / `HomePageActionInProgress` n'étaient pas consultés
  par les vues → le bandeau disparaissait pendant chaque mutation.
- `StatsLoaded.isOffline` n'était jamais renseigné → `StatsOfflineBanner`
  inatteignable.
- Les 4 handlers de mutation de `DetailBloc` n'émettaient **rien** hors ligne →
  bloc bloqué sur `DetailActionInProgress`, spinner plein écran sans issue.

**Solution** : taxonomie d'échec centralisée dans
`lib/core/network/failure_classifier.dart` (`network`, `sessionExpired`,
`sessionRejected`, `other`) + nouvelle `SessionExpiredException` pour le cas
« plus de credentials utilisables, **aucun verdict serveur** ». Le cache est
servi en lecture pour `network` et `sessionExpired` ; seul un rejet explicite
du serveur (401/403) renvoie au login sans servir le cache. Voir
`.claude/docs/offline-architecture.md` pour la frontière de sécurité complète.

**Tests** : 26 tests (classifier, DetailBloc, LibraryBloc, LibraryService,
SearchBloc web). Un test rouge a d'abord reproduit le bug.
### Lecteur : la vérification anti-robot Cloudflare bouclait indéfiniment
- **Feature** : reader
- **Plateforme** : Android (code mobile-only)
- **Résolu le** : 2026-08-31
- **Symptôme** : « tous les sites avec Cloudflare fonctionnent moins bien.
  Parfois il n'arrive même pas à résoudre la vérification de robot. Il boucle,
  il échoue, il boucle, il échoue. » La page « Un instant… » se rechargeait
  sans fin sans jamais aboutir.
- **Cause racine** : le **nettoyage du DOM** du bloqueur de publicités
  (`ad_blocker_service.dart`, script injecté par `buildAdBlockScript`)
  supprimait — `el.remove()`, toutes les 2 s — les éléments de la vérification
  elle-même. Trois règles en cause :
  1. `iframe[sandbox]` : le widget **Turnstile de Cloudflare est un iframe
     sandboxé**. La case à cocher était retirée du DOM avant que l'utilisateur
     puisse la cliquer → défi jamais complété → rechargement → boucle.
  2. `[data-cfasync]` : c'est l'attribut **de Cloudflare** (opt-out Rocket
     Loader), porté par les scripts du défi, traité comme marqueur publicitaire.
  3. `el.className.includes('ad')` / `el.id.includes('ad')` : correspondance par
     **sous-chaîne**, donc « lo**ad**ing », « he**ad**er », « sh**ad**ow »,
     « downlo**ad** », « bre**ad**crumb » correspondaient tous — or la page de
     vérification est précisément un écran de chargement.
  Aggravant : le script tournait sur un `setInterval` de 2 s **impossible à
  arrêter**, et un nouvel observateur + intervalle étaient empilés à chaque
  `onLoadStop`. Désactiver le bloqueur côté Flutter ne l'arrêtait donc pas
  dans la page.
- **Hypothèses explicitement écartées** (vérifiées, non retenues) :
  - *Filtrage réseau par motif d'URL* : aucune URL Cloudflare ne correspond ni
    à `denyHosts` (`shouldBlockRequest`) ni à la regex `ContentBlocker`
    (vérifié par confrontation des motifs aux URL réelles `/cdn-cgi/…` et
    `challenges.cloudflare.com`). Ce n'était **pas** la cause.
  - *Cookies / stockage* : `domStorageEnabled`, `databaseEnabled`,
    `thirdPartyCookiesEnabled` et `cacheEnabled` valent **déjà `true` par
    défaut** dans flutter_inappwebview 6.x. `cf_clearance` persistait donc.
    Réglages rendus explicites malgré tout, et `sharedCookiesEnabled` activé
    pour iOS (défaut `false`).
  - *JavaScript / moteur* : `javaScriptEnabled: true` était déjà posé ;
    `mediaPlaybackRequiresUserGesture` et le mixed content ne concernent pas
    un défi servi en HTTPS.
- **Solution** :
  - `ChallengeAllowlist` — liste blanche stricte (domaines Cloudflare /
    hCaptcha / reCAPTCHA + endpoints `/cdn-cgi/`), correspondance par
    **suffixe** de domaine et non par `contains`, branchée sur
    `shouldBlockRequest` et `isAllowedDomain`.
  - Nettoyage DOM suspendu tant qu'un défi est affiché, éléments de défi et
    leurs ancêtres toujours épargnés, « ad » reconnu comme **mot entier**.
  - Script rendu **arrêtable** (`window.__mtAdBlock.stop()`) et idempotent ;
    arrêt explicite dès détection d'un défi.
  - ~~`WebViewUserAgent` — retrait des jetons `; wv`, `Version/4.0`~~ —
    **retiré le 2026-09-05** : sans effet constaté, et l'application du UA
    passait par un `setSettings` qui a désactivé la protection
    anti-redirection (voir l'entrée « protection anti-redirection
    désactivée » ci-dessus et `decisions.md`).
  - `ChallengeLoopDetector` + `ChallengeEscapeDialog` — au bout de 3
    présentations du même défi en < 90 s, l'application cesse de boucler et
    propose l'ouverture dans le navigateur système (i18n 7 langues).
- **Refusé volontairement** : aucune résolution automatisée de CAPTCHA, aucune
  falsification de jeton, aucun service tiers de contournement. L'objectif est
  de laisser une vérification légitime s'afficher et aboutir entre les mains
  de l'utilisateur.
- **Non prouvable en test unitaire** : le comportement réel face à un vrai
  défi Cloudflare dépend de l'infrastructure distante. Les tests couvrent la
  liste blanche, la détection de boucle, la construction du user-agent et
  l'absence des sélecteurs fautifs — **pas** le succès effectif d'un défi.
- Tests : `test/features/reader/challenge_allowlist_test.dart`,
  `challenge_loop_detector_test.dart`, `ad_blocker_challenge_test.dart`.

### Progression perdue en silence quand le chapitre lu dépasse le total connu
- **Feature** : reader / library
- **Résolu le** : 2026-08-28
- **Symptôme** : « MangaUpdates dit 79 chapitres, j'en ai lu 90 ». À la fermeture
  du lecteur, l'utilisateur confirme « Vous avez bien lu jusqu'au 90 ? » → Oui,
  et **rien n'est enregistré, sans aucun message**. Au retour sur la fiche, le
  compteur est resté à l'ancienne valeur.
- **Cause** : l'API cape `readChapters` au total effectif du manga et répond
  **406** au-delà (`library.service.ts`, `updateChapter`). Côté app,
  `LibraryService.saveChapterProgress` ne testait que `statusCode == 200` :
  le 406 tombait dans le `return false` générique, `_lastCommitted` n'était
  pas mis à jour et aucun retour n'était affiché (le `Notifier` n'est appelé
  que sur succès).
- **Solution** : paramètre **opt-in** `autoReportIfAboveTotal` sur
  `saveChapterProgress`. Sur 406, il déclenche
  `ChapterReportService.reportMoreChapters` (le signalement communautaire
  existant) puis **un seul** rejeu du PUT — la progression aboutit et le total
  du manga est corrigé pour tout le monde. Si le signalement est refusé
  (400 bornes / 404 / 429 throttle / réseau), échec silencieux comme avant,
  sans boucle ni blocage du flux de lecture.
- **Pourquoi opt-in** : `web_view_io.dart` commite aussi sur simple navigation
  vers le chapitre suivant (`_handleDetected`, `ChapterChangeType.nextChapter`),
  sans confirmation. Un numéro mal détecté dans l'URL ne doit jamais alimenter
  la base communautaire. Le flag n'est armé que sur les chemins d'assertion
  explicite : dialogue « Valider la lecture » (`_onWillPop`), dialogue de saut
  de chapitres (`_promptJumpConfirm`), et tap sur un chapitre depuis la fiche
  détail (`DetailBloc._onSaveChapterProgress` + fallback `late_detail.view`).
  Le reader offline n'a aucun dialogue de confirmation (garde near-end seule)
  → volontairement laissé sans rattrapage.
- **Effet de bord corrigé** : `HttpStatus.notAcceptable` (406) manquait dans les
  deux shims `network_compat_io.dart` / `network_compat_web.dart`.
- Tests : `test/features/library/services/library_service_chapter_progress_test.dart`.

### Reader : chapitre non détecté quand le numéro est un segment d'URL isolé
- **Feature** : reader
- **Résolu le** : 2026-08-25
- **Symptôme** : sur `https://raijin-scans.fr/manga/the-great-mage-returns-after-4000-years/190/`,
  aucun suivi de chapitre (le 190 n'était pas détecté) et bouton « chapitre
  suivant » mort. Piège associé : le `4000` du slug ne devait jamais être pris
  pour un chapitre.
- **Cause** : `ChapterLinkResolver` ne connaissait que les query params et les
  patterns de chemin préfixés (`chapitre-N`, `cN`, `/manga/N`…) ; une URL dont
  le chapitre est un segment numérique nu (`/manga/<slug>/190/`) ne matchait
  rien → `extractChapter` retournait null.
- **Solution** : étape 3 de fallback « segment numérique isolé »
  (`lib/features/reader/utils/chapter_url_heuristics.dart`) appliquée APRÈS
  les sélecteurs custom (étape 0) et les patterns connus (étapes 1-2) :
  seuls les segments de chemin entièrement numériques sont candidats, le
  dernier gagne (gère `/190/chapter/xxx`), garde-fous anti-faux-positifs
  (paires date `/2024/05/`, segments > 6 chiffres). Symétrie assurée dans
  `buildUrlForChapter(Sync)` pour la navigation chapitre suivant (`/190/` →
  `/191/`). Duplication async/sync factorisée (listes de patterns partagées).
  Tests : `test/features/reader/chapter_link_resolver_test.dart` (20 cas).

### Recherche : résultats non pertinents, plafonnés à 20, sans pagination
- **Feature** : search
- **Résolu le** : 2026-07-03
- **Symptôme** : « Shadow System » introuvable (1er résultat sur mangaupdates.com),
  « Naruto » mal classé, liste limitée à ~20 résultats sans scroll infini.
- **Cause** : côté API, `orderby: 'rating'` écrasait le tri par pertinence de
  MangaUpdates (les titres de niche sortaient du top-60 téléchargé, le re-tri
  local ne pouvait pas les repêcher) ; côté Flutter, aucun paramètre de
  pagination envoyé et un `FutureBuilder` sans `ScrollController`.
- **Solution** : API alignée sur le classement MangaUpdates (pas d'`orderby`,
  `perpage = limit`, enveloppe paginée `{results, totalHits, page, perPage,
  hasMore}` rétrocompatible) ; côté app, `SearchBloc` (accumulation des pages,
  dédoublonnage par `muId`, fallback cache offline) + `SearchResultsList`
  (scroll infini, seuil 400 px). Tests : `test/features/search/search_bloc_test.dart`.

### Google Sign-In : annulation affichée comme un échec
- **Feature** : auth
- **Résolu le** : 2026-07-03
- **Symptôme** : fermer le sélecteur de compte Google affichait « Échec de la
  connexion avec Google » ; toutes les erreurs (annulation, config, réseau,
  backend) produisaient le même message, rendant le diagnostic impossible.
- **Solution** : `loginWithGoogle` retourne `GoogleLoginResult`
  (success/cancelled/configError/failed) ; l'annulation est silencieuse, les
  erreurs de configuration OAuth ont un message dédié (`googleLoginConfigError`,
  7 langues) et le code `GoogleSignInException` est loggé.

### Race conditions sur DetailBloc
- **Feature** : manga/detail
- **Résolu le** : 2025-11
- **Symptôme** : En naviguant rapidement entre plusieurs pages de détails, les états se mélangeaient.
- **Solution** : `DetailBloc` enregistré en **factory** dans GetIt (une nouvelle instance par page).

### Détection offline incorrecte (faux positifs)
- **Feature** : mode offline / tous les BLoCs
- **Résolu le** : 2025-11
- **Symptôme** : L'app passait en mode offline alors que la connexion était présente.
- **Solution** : Détection basée sur `SocketException` plutôt que `ConnectivityService`.

### Perte silencieuse des actions offline
- **Feature** : library / offline queue
- **Résolu le** : 2025-11
- **Symptôme** : Actions effectuées offline disparaissaient sans être synchronisées.
- **Solution** : Gestion explicite des échecs dans `SyncService` — conservation dans la queue pour retry.

### `readChaptersCount` incorrect après suppression
- **Feature** : manga/detail, library
- **Résolu le** : 2025-11
- **Symptôme** : Compteur de chapitres lus incorrect après suppression d'un manga.
- **Solution** : Reset explicite de `readChaptersCount` lors de la suppression.

---

## ⚠️ Workarounds Temporaires

_(À compléter)_

---

## 💡 Améliorations Identifiées

- Tests : étendre la couverture (actuellement 6 fichiers de test)
- Promouvoir `OfflineBanner`, `MangaCard`, `MangaRow`, `LoadingSkeleton` vers `core/components/`
- CI : ajouter `flutter analyze` + `flutter test` avant build
- Web : configurer Firebase Hosting (ou autre) avant le premier déploiement web

---

## 📋 Format d'un problème

```
### [Titre court]

- **Feature/Module** : [auth | home | library | manga | profile | search | reader | infra]
- **Sévérité** : [Critique | Haute | Moyenne | Basse]
- **Découvert le** : AAAA-MM-JJ
- **Statut** : [Actif | En cours | Résolu]

**Description** : Explication.

**Reproduction** :
1. Étape 1
2. Étape 2

**Cause** : Explication technique.

**Solution / Workaround** : Ce qui est fait ou prévu.
```
