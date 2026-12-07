# Progrès — Manga Tracker Flutter

**Version actuelle** : `0.19.0+35` — **Dernière mise à jour** : 2026-12-07

---

## 🔵 À planifier — Upgrade Flutter en session dédiée

**État actuel** : Flutter 3.32.0 (mai 2025) + Dart 3.8.0 + flutter_bloc 8.1.3. Environ 12 mois de retard sur la stable (Flutter ~3.40+).

**Pourquoi upgrade plus tard** : Material 3 "Expressive" (printemps 2026) apporte des nouvelles animations + tokens + composants (`CarouselView` natif, `DropdownMenu` amélioré). Pas critique pour l'UX actuelle mais nice-to-have pour viser un look 2026/2027.

**À faire dans la session dédiée** :
- `flutter upgrade` (channel stable)
- Bump `flutter_bloc 8 → 9` (breaking : signatures `on<Event>` peuvent changer un peu)
- Audit deprecated APIs (`withOpacity` → `withValues`, `MaterialStatePropertyAll` → `WidgetStatePropertyAll`, `WillPopScope` → `PopScope`, etc. — déjà signalés par flutter analyze)
- Test sur tel + Chrome avant de merger
- Bumper `pubspec.yaml > version:` et déclencher une release

**Cible session** : 1-2h focus, hors de l'autonomie générale bug-fix.

---

## ✅ Complété

### 📖 Reprise au bon chapitre + progression visible sur la fiche (2026-12-07)

Branche `fix/reprise-progression` (base `d0d37e1`, v0.19.0). **Non poussée,
non fusionnée.**

- **Reprise** : « Lire en ligne » ne rouvre plus l'ancien chapitre au retour
  du lecteur (cause et correction : `known-issues.md`, 2026-12-07). Annonce
  du lecteur → plancher dans `DetailBloc`, relecture au retour au premier plan.
- **Progression visible** : `DetailReadingProgress` en tête de la fiche d'un
  titre en bibliothèque — « Chap. 120 / 150 », barre, « Prochain : 121 » ;
  total inconnu → « 120 chapitres lus » ; tout lu → « À jour ». Clés
  `detailProgressCount`, `detailProgressReadCount`, `detailProgressNext`
  (7 langues).
- **À valider sur appareil** : lire 120 → 125 sur Android, revenir, vérifier
  que la fiche affiche « Chap. 124 / … · Prochain : 125 » avant tout
  rafraîchissement et que « Lire en ligne » ouvre le 125 (126 si « Oui » à
  la question de fin de chapitre) ; web : progression avancée sur le
  téléphone, revenir sur l'onglet de la fiche → valeur à jour sans F5.


### 🧭 Retour arrière fiable + position conservée au retour (2026-12-07)

Branche `fix/navigation-retour` (depuis `origin/master`, v0.19.0). **Non
poussée, non fusionnée.**

- **Flèche retour sur toutes les pages hors onglets** : `AppBackButton`
  montre toujours une flèche ; ouverte par lien direct (rien à dépiler), elle
  mène au parent logique (`fallback`) au lieu d'une maison méconnaissable.
  Ajoutée là où elle manquait : `/notifications`, page « adresse inconnue »,
  pages web de lecture (`/manga/:id/read`, `/read-offline` → fiche).
- **Plus de connexion empilée** : `push('/login')` (notifications, lecture
  partagée) ouvrait la connexion PAR-DESSUS l'app avec `PopScope(canPop:
  false)` → retour bloqué. Remplacé par `goToLogin` / `goToLoginCallback`
  (rappel différé d'un SnackBar). `/change-password` : retour par `popOrGo`
  vers `/profile` ; groupes vides : `go('/home')` au lieu de `/` (démarrage).
- **Position conservée** : `PageStorageKey` sur les listes principales
  (accueil + carrousels, bibliothèque liste/grille, recherche — clé par
  requête —, recommandations, « Tout voir », notifications, amis, groupes,
  boîte de réception, stats, auteur). Bibliothèque : `Expanded` à clé stable
  (un bandeau « action en cours » / hors ligne recréait la liste → retour en
  haut après une action faite dans la fiche).
- Tests : `test/core/router/navigation_back_test.dart` (routeur de test à
  l'image de l'app : position, fiche → reco → reco, retour Android sur un
  onglet, lien direct), `navigation_invariants_test.dart` (fils de détente).


### 🎨 Refonte visuelle « aniverse » + police des cartes (2026-12-07)

Branche `feat/design-aniverse` (base `origin/master`, v0.19.0). **Non poussée,
non fusionnée.**

- **Police** : cause trouvée — `titleSmall` / `bodySmall` redéfinis sans
  famille dans `AppTheme` → titres des cartes en Roboto / police système,
  ligne d'infos à 10 px ; `JetBrainsMono` jamais déclarée (8 fichiers) ;
  Poppins sur le détail. Nouvelle `AppTypography` (Freeman affichage +
  Manrope texte), testée.
- **Thème** : surfaces empilées, bordures fines, `AppComponentThemes`
  (boutons/pastilles pilule, navigation, fenêtres, champs…).
- **Composants** : `MangaCard` découpée (cover / meta / open) et restylée
  (2:3, pastilles sombres, progression sur la jaquette, appui) ; `MangaRow`,
  `AppChip`, `AppCard`, `AppListTile`, `CoverBadge`, `HomeSectionHeader`.
- **Navigation** : `NavigationBar` M3 ; rail latéral ≥ 800 dp.
- **Responsive** : colonnes calculées (`AppBreakpoints.gridColumns`, 2 à 320 dp),
  cartes de carrousel adaptées.
- **Web** : CSP `connect-src` + `fonts.gstatic.com` (polices).
- **Tests** : `test/core/theme/app_typography_test.dart`,
  `test/core/components/aniverse_components_test.dart` (320 dp ×1,3 et
  1024 dp, clair/sombre) ; dossiers touchés verts.
- **À voir à l'écran** : accueil (carrousels, en-têtes), « Tout voir »,
  bibliothèque (grille), recherche (rangées), détail (titre), profil ami,
  recos, barre du bas / rail sur tablette paysage.
- **Reste** : embarquer les polices en assets (premier lancement hors ligne).

### 📊 Historique complet, chiffres clés, calendrier des sorties (2026-12-07)

Branche `feat/historique-calendrier` (app + API, mêmes noms). **Non poussée,
non fusionnée. Déployer l'API AVANT l'app** (endpoints nouveaux ; aucun
endpoint existant modifié, champs de `/user/stats` seulement ajoutés).

- **Historique complet** : `ReadingHistoryService` (`/user/stats/history`,
  curseur), `ReadingHistoryBloc` (cache page 1 `cached_reading_history`,
  défilement infini, doublons écartés), `ReadingHistoryGrouping` (pur, par
  jour local), page `/stats/history` (se reconstruit depuis l'URL), bouton
  « Voir tout l'historique » dans `StatsHistorySection`.
- **Stats** : `StatsKeyFiguresSection` (7 j, mois vs mois précédent, série en
  cours + record, jours actifs + moyenne), `StatsBarChartSection` (12 mois,
  jours de la semaine ; données préparées par `StatsChartData`, pur),
  `StatsTopSeriesSection`, genres en barres avec décomptes (`genreCounts`,
  repli sur les chips si absents).
- **Calendrier** : feature `release_calendar/` (DTO, service + cache
  `cached_release_calendar`, bloc, `ReleaseCalendarGrouping` pur, page
  `/release-calendar`), bouton calendrier dans `LibraryTopBar` (optionnel).
  Chaque sortie porte « Estimé », la confiance, le rythme et un éventuel
  retard ; avertissement en tête ; séries sans estimation résumées en bas.
- **i18n** : 38 clés × 7 langues.
- **Tests** : `test/features/stats/` (bloc, helpers, DTO, page, chiffres
  clés), `test/features/release_calendar/` (DTO, tri, bloc, page).
- **À vérifier sur appareil** : rendu 320 dp / texte ×1,3 des chiffres clés
  et du calendrier ; calendrier réel une fois l'API déployée et le
  remplissage nocturne passé (vide avant).

### 📴 Démarrage hors ligne / connexion lente (2026-12-07)

Branche `fix/hors-ligne-demarrage` (base `origin/master`, v0.19.0). **Non
poussée, non fusionnée.**

- L'app s'ouvre sur l'accueil en < 2 s quel que soit le réseau :
  `StartupSessionGate` (budget 1,5 s), version / « Quoi de neuf ? » en
  arrière-plan.
- `HttpService` : délai 10 s par défaut, 5 s au démarrage (paramètre
  `timeout` par appel), client injectable.
- Cache d'abord : fiche (sans `/library/all`), stats, profil, recos.
- `CoverCacheManager` (2000 couvertures), consentement RGPD retenté.
- Tests : `http_service_timeout_test`, `startup_session_gate_test`,
  `app_update_service_timeout_test`, `stats_bloc_offline_test`, cas ajouté
  dans `detail_bloc_offline_test`. Détail : `known-issues.md`.
- ⏳ À vérifier sur téléphone (mode avion, connexion bridée).

### 📖 Lecteur : chapitre lu dans la page + barre du haut progressive (2026-10-13)

Branche `feat/lecteur-detection-barre` (base `1946568`, v0.18.1). **Non poussée,
non fusionnée.**

**Détection du chapitre hors URL (aniverse.fr)**
- `PageChapterParser` (pur) + `PageChapterProbe` (un `evaluateJavascript`,
  lecture seule) : JSON-LD `Chapter`, `og:title`, `document.title`, fil
  d'Ariane. Sources fortes en désaccord → rien ; jamais le texte des liens ;
  segments « suivant / next / previous… » ignorés ; décimal, intervalle,
  année → rien. Vérifié sur la vraie page aniverse.fr (chapitre 1).
- Utilisé SEULEMENT quand l'URL ne donne aucun numéro. Déclencheurs :
  `onTitleChanged` (branché en production), `onLoadStop`, 0,5 s / 1,5 s après
  `onUpdateVisitedHistory`.
- `ChapterDetectionQueue` (pur, testé) remplace la garde en ligne de
  `_handleDetected` ; `ChapterChangeClassifier.classify` extrait de
  `detectChapterChange`. `ChapterCommitPolicy` inchangée.
- Lien de lecture : après N → N+1 détecté par la page, l'adresse affichée est
  enregistrée telle quelle (jamais réécrite).
- Barre du haut du lecteur en ligne : « Chapitre N » + titre de l'œuvre.
- **Bug corrigé** : un UUID d'URL (`…-c41b-…`) donnait « chapitre 41 » et le
  lien de lecture était réécrit dans l'UUID (`maskOpaqueIds`).

**Barre du haut progressive (en ligne + hors ligne)**
- `ReaderBarVisibility` (pur) au prorata, en pixels logiques (Android :
  pixels physiques convertis), marge 12 dp, zone haute 32 dp, recalage à la
  moitié. `ReaderBarController` : seule la barre se reconstruit.
- Pendant le mouvement, page à hauteur fixe décalée sous la barre (jamais
  recouverte) ; recalage 150 ms après le dernier défilement, doigt levé ; un
  seul redimensionnement au repos. Immersif quitté dès que la barre revient.
- Hors ligne : HTML lu et nettoyé une fois (il l'était toutes les 2 s).

**Chiffres** : 830 tests verts (751 + 1 échec CRLF avant — le fil de détente
lit désormais les sources en `\n`) ; analyze 33 infos / 0 avertissement /
0 erreur (identique).

**À valider sur appareil** : aniverse.fr — premier chapitre, « Chapitre
suivant » (N → N+1 enregistre N, lien = page affichée), retour arrière, titre
de la barre ; un site déjà suivi par l'URL (aucun changement) ; barre :
fluidité du glissement de la WebView (Hybrid Composition), recalage, bas de
chapitre (recul du navigateur), mode immersif ; iOS : unités de
`onScrollChanged` (points ÷ échelle d'après le source du plugin).
### 👥 Lecture partagée : « Ma progression » réelle, plus de pages empilées (2026-10-13)

Branche `fix/progression-lecture-partagee` (base `1946568`, v0.18.1). Retour :
« ma copine était à 105, je voulais 124 sur Solo Leveling, ça refusait ; et
au retour il fallait appuyer plein de fois sur retour ».

- **Progression typée** : `ChapterProgressService.save` →
  `ChapterProgressResult` scellé (enregistré, total rattrapé, total dépassé,
  limite 429, hors ligne, session 401/403, hors bibliothèque 404, échec +
  code). Même HTTP que `LibraryService.saveChapterProgress`, dont le booléen
  (lecteur) est inchangé. Diffuse `changes` : `LibraryBloc` recharge (une
  fois par rafale), une fiche ouverte en dessous se relit (`RefreshMangaDetail`).
  Lazy singleton GetIt sans `dependsOn`.
- **Groupe** : « Marquer ma progression » ouvre `ReadingGroupProgressDialog`
  (saisie, −/+, « Me caler sur <membre> »), puis `UpdateMyGroupProgress`
  (rattrapage du total + ajout à la bibliothèque si absent) → groupe relu,
  `ReadingGroupProgressUpdated` → message par raison. « Ouvrir le manga »
  conservé. `ReadingGroupDetailBloc` déplacé en `part`, injectable.
- **Navigation** : `pushOrPop` (`core/router/navigation_helpers.dart`) —
  groupe ⇄ fiche reviennent à la page du dessous. `RouteVisibilityListener`
  (`ModalRoute.isCurrentOf`) : groupe, liste et carte « Lecture partagée »
  relus au retour ; poll 30 s suspendu quand la page est recouverte.
- **Fiche** : un refus émet `DetailActionFailed` (un `DetailLoaded`) → la
  page reste, bandeau avec la raison + « Réessayer » qui relance
  l'enregistrement ; `LateDetailView.progressFailureAttempt` annule
  l'affichage anticipé. Course chargement/enregistrement corrigée
  (`_progressWrites` + `_keepNewerProgress`). Note refusée : rollback + message.
- **Copier le lien** : groupe relu avant le calcul, lien personnel recalé sur
  le prochain chapitre, presse-papiers refusé → message + lien sélectionnable,
  utilisateur non identifié → action désactivée et expliquée (plus de
  chapitre 1 en silence).
- **File hors ligne** : `OfflineAction.confirmedByUser` ; au rejeu, un 406
  affirmé est rattrapé (signalement + un essai), un refus définitif de
  progression est annoncé (`notifyOfflineProgressRefused`). « Déjà dans la
  bibliothèque » (409, ou 400 « Manga already saved ») = succès en ligne et
  au rejeu. Mise en file partagée : `OfflineWriteQueue`.
- **Divers** : `getCustomLink` lit l'entrée de bibliothèque (plus de
  `GET /mangas/:id` par titre) ; lecteur hors ligne : `_commitChapter`
  vérifie le résultat, signale au-delà du total, annonce un refus.
- **i18n** : 26 clés × 7 langues.
- **Chiffres** : 814 tests verts (752 avant), +62 ; 1 échec préexistant propre à Windows (CRLF, cf. known-issues). `flutter analyze` : 33 infos, 0 avertissement (identique à la base).

**À valider sur appareil / web** : parcours 105 → 124 depuis le groupe
(téléphone ET navigateur), retour arrière après plusieurs allers-retours
groupe ⇄ fiche, copie du lien sur Safari/Firefox (geste utilisateur),
rejeu hors ligne d'une progression au-delà du total.
### 🔔 Centre de notifications + social fiabilisé (2026-10-13)

Branche `feat/notifications-lecture-partagee` (Flutter ; **contrat API
`/notifications` + `/friends/sent` + `relation` codé en parallèle côté
serveur — déployer l'API d'abord**). Retour utilisateur : « on m'a envoyé une
recommandation, rien ne me l'a signalé » + « une demande d'ami jamais reçue ».

- **Centre de notifications** `/notifications` (`features/notifications/`) :
  cloche en haut à droite de l'accueil (pastille des non lues), lignes
  groupées par jour (Aujourd'hui / Hier / Plus tôt), défilement infini
  (`before`), tirer pour rafraîchir, « Tout marquer comme lu », toucher →
  lu + écran concerné, lecture seule hors ligne (`cached_notifications`).
  Contenu borné à 480 px au-delà de 768 px. Style sobre translucide
  (`AppSurfaces`, inspiration aniverse). `NotificationsBloc` (une instance
  par ouverture, lecture optimiste dans `notifications_read_handlers.dart`).
- **Notifications locales, un seul chemin** : `NotificationCountsService`
  interroge aussi `/notifications/unread-count` ; quand il augmente, les
  lignes récentes passent par `NotificationAlerter` (clé anti-doublon
  commune `friendship:<id>` / `share:<id>`, première passe silencieuse PAR
  source, jamais un silence définitif, interrupteurs respectés). Ancien
  serveur : boîte de réception + demandes en attente prennent le relais.
  Cause de la demande d'ami jamais notifiée : `FriendsBloc` recréé à chaque
  ouverture avec `_lastPendingCount = -1` → logique retirée du BLoC.
  Interrupteurs ajoutés : « Demandes acceptées », « Lectures partagées »
  (`NotificationFamily`, canal Android `reading_groups`).
- **Pastille « Recommandations reçues » qui ne s'éteignait jamais** :
  `mark-seen` répond 201, le client n'acceptait que 200.
- **Deux gestes clarifiés** : bouton étincelles = « Titres similaires » /
  « Suggérer un titre similaire » (vote public) ; « Recommander à un ami »
  (barre du haut + entrée dans la feuille des titres similaires). Bandeau
  « Recommandé par Léa : « message » » sur la fiche (`ReceivedShareBanner`).
- **Amis** : erreurs de recherche affichées, réponses périmées ignorées
  (numéro de génération), relation de chaque résultat (Ajouter / Demande
  envoyée / Accepter / Ami), confirmation avant envoi, section « Demandes
  envoyées » annulable, cache amis 5 min + relecture forcée (page et
  sélecteurs), 409/403/429 lisibles.
- **Erreurs serveur lisibles partout** : `ApiException` +
  `userFacingErrorMessage` (`core/network/`) — fini « Exception: …403 {json} ».
- **Commentaires** : « Supprimer » sur mes commentaires seulement,
  « Signaler » (confirmation, 201 accepté) sur ceux des autres.
- **Profil** : `GET /user/information` n'est mis en cache que sur un 200.

**Tests** : 752 → 813 verts (+61 ; 1 échec préexistant CRLF inchangé) ; nouveaux tests :
DTO / présentation / regroupement des notifications, BLoC notifications,
page + cloche, alertes du compteur, messages d'erreur, service profil,
BLoC + recherche amis, bandeau « Recommandé par », menu des commentaires.

**À valider sur appareil** : notifications locales réelles (demande d'ami,
recommandation, ajout à une lecture partagée) avec le nouveau serveur ;
cloche + centre sur téléphone (320 dp, texte ×1,3) et sur le web (≥ 768 px).
### 🌐 Web : URL réelles, retour du navigateur, souris, plus de version périmée (2026-10-13)

Branche `fix/navigation-web` (base v0.18.1). Retours : « retour = page de
connexion », « F5 = accueil, aucune page n'a d'URL », « on ne voit pas ce qui
est cliquable », « ancienne page de connexion sur un autre ordinateur ».

- **URL** : `usePathUrlStrategy()` + `optionURLReflectsImperativeAPIs` ; pages
  reconstructibles sans extra (`/profile/edit` recharge le profil,
  `/friends/:id` retrouve le nom) ; `RouteExtrasCodec`.
- **Onglets** : `StatefulShellRoute` (`/home`, `/library`, `/search`,
  `/profile`), conteneur `MainTabsPager` (glissement au doigt conservé,
  coupé souris / pavé / web), retour Android → accueil (`MainTabsBackScope`).
- **Garde** : `AuthSession` + `resolveAuthRedirect` (pure) ; `/login?from=` ;
  session rejetée jamais redirigée ; `AuthNavigation` (transitions en
  remplacement d'historique), `POST /auth/logout` au mieux.
- **Historique** : `HistoryAwareRouteInformationProvider` — retour in-app =
  `history.go(-n)`, restauration redirigée = remplacement, `await push`
  gardés vivants ; `popOrGo` / `AppBackButton` ; 9 `push('/login')` →
  `goToLogin` ; déclencheur `message.contains(...)` de la bibliothèque retiré.
- **Souris** : `HoverFeedback` / `HoverZoom` (cartes, rangées),
  `ClickableCursor` (12 `GestureDetector`), flèches de carrousel ≥ 768 px,
  `AppScrollBehavior` (souris/pavé sur web, physique de la plateforme).
- **Version périmée** : build `--pwa-strategy=none`, bootstrap sans service
  worker, interrupteur d'arrêt, nettoyage dans `index.html`, nginx sans cache
  long, bandeau « Recharger » (`WebVersionWatcher`, `MT_WEB_BUILD`).
- **Tests** : 752 → 800 verts (+ 1 échec préexistant, CRLF, cf.
  known-issues) ; analyze 33 infos / 0 avertissement (identique).
- **À valider connecté** : connexion → retour à `from`, retour du
  navigateur après connexion / déconnexion, onglets et fiches en F5,
  survol des cartes, flèches des carrousels ; Android : glissement entre
  onglets, retour → accueil puis sortie.

### 🗣️ Retours utilisateurs d'octobre — sessions, file hors ligne, fenêtres, barres système (2026-10-06)

- Sessions multi-appareils fiabilisées (client `SessionRefresher` + API rotation tolérante, gardes 401).
- File hors ligne : fusion, abandon des refus, rejeux multiples, bandeaux refaits (`OfflineBanner`, `PendingSyncBanner`).
- Fenêtres uniques (`app_modals.dart`), `SystemBarsInset`, conteneurs M3 du thème.
- Pastilles par source + défilement vers la section + routage des notifications.
- « Si vous avez aimé » : suggestions MangaUpdates ; feuille à la taille du contenu.
- Lecteur : barre auto-masquée (en ligne + hors ligne), portrait inversé ; biométrie avec secours code.
- Passe petits écrans (320 dp, texte ×1,3, fr/de/ja) : audit de code + balayage de tous les tests de widgets. Grilles : cover = 3:4 de la colonne, bloc texte × taille de texte (`MangaCard.textBlockHeightFor`, `HomeLayoutMetrics.cardHeightFor`). Lignes : boutons sous le texte sous un seuil, icônes avec infobulle, `Wrap`, `AlertDialog(scrollable: true)`. Onglets : `SliverSafeArea`. Fiche : `DetailHeroLayout`. Lecteur : barre qui réserve sa place. Textes français codés en dur traduits (téléchargement de chapitres, « Bonjour, », « Terminé », « chapitres »). Tests : `small_screen_components_test`, `small_screen_cards_test`, `small_screen_rows_test`, `detail_actions_small_screen_test`, `detail_hero_layout_test`.

### 🗣️ Retours utilisateurs de septembre — 6 correctifs et 5 nouveautés (2026-09-30)

Branche `claude/brave-pasteur-gszxre` (Flutter + API, **déployer l'API d'abord**).

**Corrections**
- **Bibliothèque qui clignote** (1re ouverture, frappe ou simple appui dans la
  recherche, geste retour prédictif maintenu) : `FutureBuilder` recréé à chaque
  rendu autour de toute la liste + un `FutureBuilder` par ligne. Filtrage
  synchrone mémorisé (`LibraryGroupingCache`), `newChaptersCount` calculé une
  fois par chargement, `ListView.builder` + clés `muId`, génération de
  chargement (seul le plus récent émet), `RefreshLibrary(completer)`,
  `LibraryInitial` → indicateur (affichait « Erreur »). `MyApp` ne se
  reconstruit plus pendant l'animation du clavier. Fil de détente
  `library_rendering_invariants_test.dart`.
- **Nom d'utilisateur « jamais appliqué »** : le `displayName` était enregistré
  mais l'app affichait partout `username`. En-tête du profil + salutation de
  l'accueil sur le nom à afficher ; effacement possible (`null`) ; avatar
  renvoyé seulement s'il change (413 au-delà de 100 ko côté API, limite
  relevée à 300 ko).
- **Historique de recherche** : plus d'enregistrement à chaque pause de frappe
  (validation clavier, résultat ouvert, reprise d'un terme) ; débuts de frappe
  nettoyés (`SearchHistoryService.merge`, pure).
- **Genres populaires** : ouvrent `/home/section/genre:<G>` (vrai filtrage par
  genre) au lieu de chercher le mot dans les titres ; 14 genres canoniques MU
  traduits (7 langues).

**Nouveautés**
- **Note globale** MangaUpdates + Manga Tracker au prorata des votes, total
  affiché, détail par source, rafraîchie après un vote (`GET /mangas/:muId/ratings`).
- **Recommandations de la communauté** : feuille « Si vous avez aimé ce titre »
  (votes MU + app, « je recommande aussi », ajout via recherche) —
  `CommunityRecommendationsCubit`, `CommunityService`, `MangaPickerCubit`.
- **Pages auteur** `/authors/:authorId` : mini bio, repères, genres, œuvres
  (grille « Tout voir ») ; noms cliquables sur la fiche (`DetailPeopleValue`).
- **Lien depuis le site de la dernière lecture** : suggestion dans « Ajouter un
  lien » (`LastSiteLinkPolicy`, pure, bibliothèque en cache), lecteur en mode
  « recherche de lien » **en lecture seule** + « Ceci est le nouveau lien »
  (bandeau et menu ⋮). Invariant ajouté dans `CLAUDE.md`.
- **Lecture à deux** : « Copier le lien de lecture » (vrai presse-papiers).

**Chiffres** : Flutter 644 tests verts (581 avant), analyze 37 infos / 0
avertissement ; API 671 verts (642 avant) dont 9 d'intégration PostgreSQL.

**Non traité** : lien Discord expiré (hors code — voir known-issues).

**À valider sur appareil** : fluidité de la bibliothèque (Pixel, geste retour
maintenu) ; page auteur avec les vraies réponses MangaUpdates (hôte
injoignable depuis l'environnement de dev) ; parcours « Chercher sur le site »
→ « Ceci est le nouveau lien » sur un vrai site de lecture.

### 📥 Téléchargements fiabilisés + pubs en surimpression + sélection par intervalle (2026-09-27)

Branches empilées sur `fix/reader-cloudflare-handoff` : `fix/reader-ad-overlays`,
`fix/reader-downloads`, `feat/downloads-ux`. Validé sur Pixel 9 Pro XL.

- **Pubs** : passe « surimpressions » géométrique (`AdOverlayRules`) — la
  pop-up « VPN activé recommandé » (iframe `about:blank` hors `<body>`)
  est retirée 0,7 s après le chargement ; rien touché pendant un défi.
- **Téléchargements** : `DownloadReadinessPolicy` (plus de déclenchement
  sur cookie), `ChapterImageSource` (vraie adresse des images
  différées), en-têtes Referer/cookies/UA, refus d'un chapitre sans image,
  une seule fermeture du lecteur (la série ne meurt plus), `DownloadBatch`
  (bilan, annulation), mode téléchargement en lecture seule (le lien de
  lecture n'est plus réécrit).
- **Hors ligne** : page « images seules » (`OfflineChapterPage`) ; page
  textuelle (roman) gardée complète.
- **Fenêtre de téléchargement** : ouverte sur le premier non lu, « Lu » et
  « déjà téléchargé » signalés, intervalle par bouton, appui long ou
  glisser (`ChapterSelectionList`, `ChapterRangeSelection`).
- **Tests** : 581 verts.
- **Reste à faire** : chaînes en dur préexistantes de la fenêtre de
  téléchargement (« Tout sélectionner »…) à passer en i18n ; cookies
  `cf_clearance` stockés en clair dans SharedPreferences par
  `_saveCookiesForDomain` (dette sécurité préexistante).

### 🛡️ Lecteur : boucle Cloudflare résolue — vérification confiée à une WebView brute (2026-09-27)

Branche `fix/reader-cloudflare-handoff` (base `a5b345c`, v0.16.0). Validé sur
Pixel 9 Pro XL (manga-scantrad.io) : défi intercepté, réussi en 2,8 s dans la
WebView brute, chapitre rechargé dans le lecteur, aucun chapitre ni
téléchargement ni position touchés.

- **Diagnostic** : journal `ReaderDiagnostics` (`MT_READER_DIAG`, désactivé
  par défaut) + DevTools. Cause mesurée : Cloudflare délivre un `cf_clearance`
  au lecteur puis le refuse — environnement flutter_inappwebview classé robot.
  UA, garde anti-redirection, `X-Requested-With`, bloqueur, réseau écartés.
- **Correctif** : `CloudflareChallenge` (pur) + `ChallengeHandoffView`
  (webview_flutter sans ajout) + `ChallengeHandoffBanner` (i18n 7 langues).
- **Effets de bord corrigés** : plus de téléchargement automatique ni de
  timer de position sur la page « Un instant… ».
- **Tests** : `cloudflare_challenge_test.dart`,
  `challenge_handoff_banner_test.dart`, 4 nouveaux fils de détente dans
  `reader_invariants_test.dart`. Suite complète : 519 tests verts.
- **Suites identifiées** (chantiers séparés) : pubs en surimpression non
  retirées (iframe `about:blank` plein écran hors `<body>`), fiabilité des
  téléchargements (déclenchement prématuré, enchaînement multiple).

### ⭐ Recommandations : ordre cohérent + geste « pas intéressé » découvrable (2026-09-09)

Branche `feat/reco-order-dismiss` (base `a4e055d`, v0.15.0).

**Deux constats utilisateur**

1. *« Les recommandations de la page d'accueil, une fois que je déplie, ne
   sont pas forcément les mêmes dans l'ordre. Ou alors c'est à cause du
   cache. »* — ce n'était pas le cache.
2. Le rejet « pas intéressé / déjà vu » est livré et fonctionne, mais **zéro
   rejet enregistré** depuis la création de la table le 6 septembre : le geste
   est un appui long sans aucun indice visuel.

**Cause de l'incohérence d'ordre — côté serveur**

`limit` et `offset` font partie de la clé de cache de `GET /recommendations`
(`recommendation.service.ts:178-180`) : `limit=10` (accueil) et `limit=50`
(« Tout voir ») sont deux calculs **complets et indépendants**. Et ce calcul
n'est pas déterministe — tris sans départage secondaire, ordre d'insertion
produit par `Promise.all`, troncature sur un `getRawMany()` sans `ORDER BY`,
et écritures en base lancées en tâche de fond par la requête précédente (dont
la colonne `type`, qui pilote l'entrelacement par type d'œuvre). L'entrelacement
lui-même est stable par préfixe : il s'applique avant la pagination.

**Correction côté application**

Une seule **page canonique** demandée par les deux écrans
(`lib/features/recommendations/recommendations_paging.dart`), l'accueil
n'affichant que ses premiers éléments. Le parcours passe de deux classements
serveur à un seul, et ouvrir « Tout voir » après l'accueil ne coûte plus de
requête. `getPersonalizedRecommendations` gagne `forceRefresh` pour que
« tirer pour rafraîchir » garde un effet.

**Découvrabilité (sans toucher au geste)**

- `DismissRecommendationTip` — astuce montrée **une seule fois** en tête de la
  page « Toutes les recommandations », mémorisée dès l'affichage via
  `RecommendationTipStore` (préférence d'appareil, hors GetIt, hors purge).
- `DismissibleRecommendationCard.showDismissAction` — bouton explicite sur les
  cartes de cette page **uniquement**. Il ouvre la feuille qui demande la
  raison : aucun rejet accidentel possible. Accueil et page par genre
  inchangés.

**Chiffres** : 482 tests verts (460 avant), `flutter analyze` 40 informations,
0 erreur, 0 avertissement (identique à la base).

**Reste à faire côté serveur** — voir `known-issues.md` : sortir `limit` /
`offset` de la clé de cache et paginer après le cache, départages secondaires
sur les tris, et vivier cold start indépendant de `limit`.

### 🏠 Accueil : carrousels paginés, indicateur bibliothèque, crédit MangaUpdates (2026-09-09)

Branche `feat/home-carousel-ux` (base `a4e055d`, v0.15.0). Aucun changement
d'API : le contrat `GET /mangas/home/sections/:id?page&limit` existait déjà.

Demande produit : *« J'ai vu "Voir tous", mais il faudrait quand même mettre un
petit scroll sur le côté qui permet de loader les suivantes sans faire "Voir
tous". Ce serait pas mal aussi, par exemple, pour les autres catégories, de
voir si on l'a déjà dans notre bibliothèque ou pas. Mais ça demande peut-être
plus d'appels. »* — la réponse au « peut-être plus d'appels » est **non** :
l'indicateur ne coûte aucune requête.

**Livré**

- **Pagination des carrousels** — le carrousel réutilise `HomeSectionPageBloc`,
  celui de la page « Tout voir », au lieu d'une seconde pagination. Le BLoC
  gagne une taille de page configurable (`limit`) et un évènement
  `SeedSectionPage` qui déclare l'aperçu déjà affiché comme page 1, **sans
  requête**. Append, déduplication par `muId`, garde hors ligne et gestion
  d'échec restent écrits une seule fois : les deux surfaces ne peuvent plus
  diverger. « Tout voir » est conservé (vue en grille).
- **Une page vide ferme la pagination** quel que soit le `total` annoncé.
  Sans ça, un carrousel arrivé au bout redemandait la même page à chaque
  geste. Profite aussi à la grille « Tout voir ».
- **`LibraryIndexService`** (core/services, 113 lignes) — index mémoire des
  `muId` possédés, dérivé du cache local `cached_library`. **Zéro appel
  réseau**, donc juste hors ligne. Exposé en `ValueListenable`, consommé par
  `LibraryOwnedIdsBuilder` : pas de BLoC supplémentaire. Tenu à jour par
  (1) `OfflineCacheService.libraryCacheObserver` — callback branché dans
  `setupServiceLocator`, le cache (core) ne dépend pas de ses consommateurs ;
  (2) marquage optimiste sur ajout / retrait dans `LibraryService` ;
  (3) lecture paresseuse au premier affichage. Reçoit `null` à la purge :
  l'index vit en mémoire, `purgeUserScopedCache()` ne l'atteindrait pas, et
  un appareil partagé signalerait la bibliothèque du compte précédent.
- **Pastille « déjà dans ma bibliothèque »** — haut **droit** de la
  couverture, en icône seule, parce que le haut gauche est déjà pris par la
  pastille de type (Manga / Manhwa / Manhua) et qu'un second badge texte
  serait illisible sur une vignette de 120 px. Variante `.icon` ajoutée à
  `CoverBadge` plutôt qu'un troisième motif de pastille. Annonce
  d'accessibilité traduite : l'information n'est pas portée par la couleur.
- **Crédit MangaUpdates** — bas de défilement de l'accueil et de la page
  « Tout voir », plus mention permanente au pied du profil (il n'existe pas
  d'écran « À propos », et « Mes données » ne traite que les données
  personnelles).
- `HomeSectionCard` : la configuration de carte partagée par le carrousel et
  la grille vit désormais à un seul endroit.

**Garde-fous respectés** : ordre d'enregistrement GetIt inchangé
(`LibraryIndexService` ajouté en fin, `registerLazySingleton` sans
`dependsOn` ; la factory `HomeSectionPageBloc` n'est pas touchée, le
carrousel construit son BLoC lui-même). Aucun texte en dur, 7 langues,
aucune émoji, tokens de thème uniquement.

**Chiffres** : 481 tests verts (460 sur la base), `flutter analyze`
40 informations, 0 erreur, 0 avertissement (identique à la base).
`manga_card.dart` repasse de 407 à 328 lignes (extraction de
`manga_card_progress.dart`, aucun changement visuel).

**Dette assumée** : `library.service.dart` dépassait déjà la limite de
400 lignes (422) et passe à 439 (+ 1 helper d'index de 11 lignes). Découpage
à traiter dans une session dédiée, hors du périmètre de cette branche.

**Reste à valider sur appareil** : fluidité du chargement en cours de
défilement sur une vraie liste de 20 titres, lisibilité de la pastille sur
des couvertures claires (thème clair **et** sombre), et allers-retours
accueil → fiche → ajout → retour.

### 📖 Lecteur : reprise de lecture inter-appareils + fiabilité de la position (2026-09-06)

Branche `feat/reading-position-client` (base `fix/reader-progress-semantics`,
PR #63). **Dépend de l'API PR #83 — déployer l'API en premier.**

Demande utilisateur : *« il faut vérifier que le suivi est bien enregistré,
c'est-à-dire même en base. Quand on s'arrête en plein milieu d'un chapitre, il
faut regarder les données. Si on le rouvre sur tablette et tout, vérifier que
ça fonctionne bien. »*

**Livré**

- `ReadingPositionService` — `PUT /library/reading-position` +
  `GET /library/:muId/reading-position`. Throttle 1 envoi / 10 s / manga,
  `flush()` immédiat à la sortie, en arrière-plan et dans `dispose()`. Jamais
  bloquant, jamais visible : 400/404 abandonnent, 429/5xx/réseau conservent.
  Hors ligne, **une seule** position en attente par manga.
- `ReadingPositionCalculator` (pure) — pixels ⇄ pourcentage. Une position en
  pixels n'a de sens que sur l'écran qui l'a mesurée.
- `ReadingResumePolicy` (pure) — quel chapitre ouvrir, à quelle position,
  faut-il demander. **Reprise silencieuse** sur `dernier lu + 1`, **question**
  sur un autre chapitre (les deux issues ont un coût, aucune n'est devinable).
- `ReaderViewportProbe` + `WebViewResultParser` — une seule façon de lire un
  retour de WebView (Map Android **et** chaîne iOS/web).
- `ReadingPositionStore` — persistance locale (pixels + marque-page au format
  serveur), purgée par `purgeUserScopedCache()`.

**Quatre défauts locaux corrigés** (détail dans `known-issues.md`) : position
≥ 85 % jamais sauvegardée, garde-fous de restauration inertes sur Android,
course restauration/timer, positions non purgées à la déconnexion.

**Chiffres** : 460 tests verts (362 avant), `flutter analyze` 40 informations,
0 erreur, 0 avertissement (identique à la base). `scroll_position_service.dart`
passe de 425 à 296 lignes.

**Reste à valider sur appareil** : reprise réelle téléphone ↔ tablette sur le
même compte, comportement de la modale de reprise, absence de saut de scroll
sur les lecteurs lents, et le fait que la position atterrit bien en base.

---

### 📖 Lecteur : progression décalée d'un chapitre — corrigée (2026-09-06)

Branche `fix/reader-progress-semantics` (base v0.14.0).

Le passage 133 → 134 enregistrait **133 et 134** : arriver sur un chapitre le
marquait comme lu. La progression avait donc un chapitre d'avance en
permanence (`cc586a0`, v0.8.0, amplifié par `59ab81e` en v0.12.1). Effet en
cascade : `_lastCommitted == _currentChapter` rendait la garde de la modale
« Avez-vous fini le chapitre N ? » toujours fausse — la modale était
**structurellement morte depuis un an**, et de toute façon injoignable au
geste retour d'Android 13+ (`WillPopScope` ignoré quand
`enableOnBackInvokedCallback` est déclaré).

Livré :
- `ChapterCommitPolicy` (pure, sans Flutter ni GetIt) porte la sémantique
  « chapitres lus = dernier chapitre TERMINÉ » ; les deux lecteurs
  l'appellent et exécutent sa décision.
- Saut de chapitres : enregistre le chapitre **quitté** (le code enregistrait
  `newCh - 1` — 134 → 140 enregistrait 139).
- `PopScope` sur les deux lecteurs + garde de réentrance + borne de temps de
  3 s sur la mesure « proche de la fin ».
- Lecteur **hors ligne** aligné : il enregistrait en silence dès 85 %, il
  pose désormais la même question ; passer au chapitre suivant enregistre
  celui qu'on quitte.
- Détections d'URL sérialisées et idempotentes (fin des doublons de PUT, de
  notifications et d'entrées de journal).
- `WidgetsBindingObserver` sur les deux lecteurs (position sauvegardée en
  arrière-plan, **aucun** enregistrement silencieux).
- Modales extraites en widgets testables + tokens de thème (plus aucun
  `Colors.*` en dur dans le lecteur) ; nettoyage HTML hors ligne extrait en
  fonction pure (fichier repassé sous 400 lignes).
- 362 tests verts (329 avant, +33) ; `flutter analyze` 40 infos, 0 erreur,
  0 avertissement (45 avant).
- Sémantique inscrite dans « Lecteur en ligne — invariants » (`CLAUDE.md`) et
  post-mortem dans `known-issues.md`.

**À valider sur appareil** (non reproductible en test unitaire) :
1. Lire jusqu'à la fin du 133, laisser le site enchaîner sur le 134 :
   la bibliothèque doit afficher **133**, pas 134.
2. Quitter le lecteur près de la fin du 134 par le **geste retour
   prédictif** (Android 13+), puis par la flèche de l'AppBar, puis par le
   bouton système : la question doit s'afficher dans les trois cas.
3. Double appui rapide sur retour : une seule modale.
4. Sauter du 134 au 140 depuis le site, répondre « oui » : la bibliothèque
   doit afficher **134**.
5. Vérifier en base (côté API) que le pointeur correspond bien au dernier
   chapitre terminé.
6. Lecteur hors ligne : arriver en fin de chapitre téléchargé et quitter →
   la question doit s'afficher (elle n'existait pas).
7. Basculer l'app en arrière-plan en pleine lecture, revenir : la position
   doit être conservée, et **aucun** chapitre ne doit avoir été enregistré.

### 🔒 Lecteur : protection anti-redirection rétablie + garde-fous (2026-09-05)

Régression v0.13.0 : le correctif Cloudflare appelait `controller.setSettings`
pour poser un user-agent, ce qui remettait `useShouldOverrideUrlLoading` à
`false` côté Android → garde anti-redirection jamais appelé, toutes les pubs
passaient. Rétabli (`initialUrlRequest` + `initialSettings` une seule fois,
`useShouldOverrideUrlLoading: true` explicite), décision extraite dans
`ReaderNavigationPolicy` (pure, testée), interrupteur `Switch` du bloqueur
rétabli, UA de la plateforme laissé intact, `X-Requested-With` retiré.
Garde-fous : 3 fichiers de tests (politique, réglages, fil de détente sur le
source) + **workflow CI `flutter-ci.yml`** (analyze + test sur chaque PR —
aucun test ne tournait en CI jusque-là) + section « Lecteur en ligne —
invariants » dans `CLAUDE.md`. État des recherches Cloudflare dans
`known-issues.md` (problème actif, à tester sur appareil).

### 🎨 Design System V1 « Refined Classic » — Refonte massive (2026-05-18)

Bundle handoff Claude Design extrait dans `.claude-design/` (hors repo, gitignoré). Application du design system V1 à **9 pages + 5 dialogs + 1 feature** en une session :

**Tokens infrastructure** :
- Police globale Inter → **Manrope** (`app_theme.dart`)
- Tokens `AppColors.ds*` (light + dark) ajoutés : `dsBg`, `dsBgInset`, `dsHairline`, `dsBorder`, `dsText2`, `dsText3`, `dsRedSoft`, `dsSurfaceDark` (conversions oklch → hex depuis `tokens.css`)

**Primitives partagés créés** :
- `core/components/pastel_tile.dart` — 7 couleurs light+dark (red/yellow/blue/green/purple/pink/teal)
- `features/profile/widgets/profile_menu_row.dart` — row menu avec PastelTile leading
- `features/library/widgets/library_section.dart` — collapsible V1 card
- `features/manga/widgets/reading_progress_bar.dart` — LinearProgressIndicator + tabular counter
- `features/profile/widgets/profile_dialog_shell.dart` — shell de dialog V1 + boutons cancel/confirm

**Pages refondues** :
- ✅ **Modifier mon profil** — hero avatar 96px sans gradient, 4 sections groupées, focused state barre rouge gauche, chips genre red-soft+border, CTA radius 14 height 52 halo rouge
- ✅ **Mon compte** — header clean centré 88px, highlight card "Nouveau" bordée rouge, 7 sections, footer mono "MANGA TRACKER · vX.Y.Z". `profile.dart` 838 → 282 lignes + 7 widgets extraits. Suppressions `profile_option_tile.dart`, `profile_section.dart`, `changelog_card.dart`. « Informations du compte » retirée sur demande.
- ✅ **Recherche** — pill input 14px radius + border rouge dynamique, history card hairline + rows refresh+×, chips genres horizontaux wrap responsive (fix: `Container(alignment)` retiré pour ne plus stretcher), Icons.search_outlined
- ✅ **Statistiques** — `stats_view.dart` 415 → 148L + 6 widgets, hero "Membre depuis X mois" pastel red, 4 sections (Vue d'ensemble / Statuts / Genres / Dernière lecture), pull-to-refresh
- ✅ **Mes amis** — pill search avec border focus, segmented pill chips Tab1/Tab2, FriendsSectionCard custom indent 66px sous avatar
- ✅ **Recommandations (Inbox)** — InboxShareTile 295L (sender + manga + date + pill NOUVEAU + cover thumb), InboxFilterChips (Toutes/Non lues/Lues), groupage par date, badge sync `NotificationCountsService` préservé
- ✅ **Lectures à deux** — list + detail réécrites, hero dual-avatar you-vs-friend, progress comparison bars, polling 30s préservé
- ✅ **Bibliothèque** — `library_bloc_view.dart` 676 → 282L + 6 widgets, **bordures rouges éliminées** des sections (list + grid), **MangaRow.showProgressBar=true** affiche LinearProgressIndicator au lieu de la pill orange ; pour Home/Search le default `false` conserve la pill (désormais red-soft + texte rouge cohérent V1)
- ✅ **Mes données (RGPD)** — info banner + 3 sections (Données / Mes droits / Suppression), tap delete → dialog V1
- ✅ **Notifications** — UI V1 3 toggles (chapitres / demandes ami / shares) + permission info

**Dialogs refondus** (`profile_dialogs.dart` 285 → 62L façade + 6 fichiers dans `widgets/dialogs/`) :
- Logout (red PastelTile) / Delete account (red border 1.5px danger) / Change password (yellow PastelTile + reuse PasswordFields) / Theme selector (purple + pattern focused row) / Biometric reconnect info (purple)

**Feature ajoutée** :
- ✅ **Local notifications pour demandes d'ami + shares reçus** : `NotificationService.showFriendRequestNotification` + `showShareReceivedNotification` (2 channels Android + Darwin iOS), 2 nouvelles prefs `friendRequestNotificationsEnabled` + `shareReceivedNotificationsEnabled`, détection via `FriendsBloc._notifiedPendingIds` + `NotificationCountsService._notifiedShareIds` (anti-doublon + first-poll skip)

**Bugs corrigés en passing** :
- Avatar data URI non sauvegardé : `user.service.dart` skippait silencieusement les `data:image/` (commentaire stale). Fix : accepte data: URIs comme l'API le valide déjà
- Avatar ProfileHeader fallback person même après upload : `Image.network` ne sait pas afficher les data: URIs. Fix : `_resolveImage()` aligné sur `AppAvatar` (MemoryImage si data:, NetworkImage si http)
- Badge "Nouveau" perpétuel sur highlight card : fallback `_changelogInfo = newChangelog ?? allChangelogs` rendait `hasNew` toujours true. Fix : flag `_hasNewChangelog` explicite, dialog utilise version déjà traduite en mémoire
- Chips Genres populaires en colonne verticale : `Container(alignment: Alignment.center)` sans contrainte width = Flutter expand à 100%. Fix : retrait alignment au profit de `Center(widthFactor: 1)`
- MangaRow look daté : double BoxShadow Material 3 → hairline 1px + ombre subtile + radius 16 + density réduite (70×96 cover, padding 10)
- Search bar logo : 🦊 emoji → mask_logo.png 22px → **Icons.search_outlined** (le logo app à 22px était cluttery, magnifying glass est plus design)
- Bannière "action en cours" library : `Colors.blue` hardcodé → `dsBgInset` + primary

**i18n** : ~80 nouvelles clés ARB ajoutées dans les 7 langues (fr/en/de/ja/ko/pt/es), incluant retrofix de 3 clés `newChapter*` qui n'existaient qu'en FR.

**Validation** : `flutter analyze` clean sur tous les fichiers touchés (les 1-6 issues pré-existantes dans `custom_selectors_page.dart` / autres fichiers non-touchés ne sont pas dans ce périmètre).

**Reste à faire** :
- Auth flow (login + register + forgot + reset + verify + startup) — agent en cours
- Page Langues — V1 léger (queued)
- TODO push notif strings dynamiquement traduites (services n'ont pas de BuildContext, hardcoded FR pour l'instant — keys ARB déjà en place pour activation future)
- TODO navigation depuis le tap d'une notif (`_onNotificationTapped` → `/friends` pour friend req, `/manga/:muId` pour share)

### Design System V1 — Page « Mon compte » (2026-05-18 — entrée initiale)
- ✅ Page profil refondue selon le design V1 Claude Design : avatar centré clean sans gradient, sections groupées en cards iOS-style, PastelTile 7 couleurs (red/yellow/blue/green/purple/pink/teal), highlight card « Nouvelles fonctionnalités » bordée rouge, footer mono « MANGA TRACKER · vX.Y.Z-dev ». Comportement métier intact (biométrie, thème, langue, logout, GDPR, password, Discord, downloads, custom selectors). Découpage en `pastel_tile.dart` (core), `profile_menu_row.dart`, `profile_header.dart`, `profile_highlight_card.dart`, `profile_body.dart`, `profile_sections.dart`, `profile_dialogs.dart` ; suppressions `profile_option_tile.dart`, `profile_section.dart`, `changelog_card.dart`.

### Authentification
- ✅ Login / Logout avec persistance JWT
- ✅ Register + suppression de compte
- ✅ Changement de mot de passe
- ✅ Authentification biométrique (`BiometricService` + `local_auth`)
- ✅ Refresh automatique des tokens (via `HttpService`)
- ✅ **[Phase 1 — Mai 2026]** Fix race condition tokens : `logout()` `await` désormais les 2 `deleteSecureData` (sinon fenêtre où le refresh existait encore avec un accessToken déjà supprimé)
- ✅ **[Phase 1 — Mai 2026]** `tryBiometricLogin` : suppression des double-writes redondants (les tokens étaient écrits 2× — fenêtre de race si la 1ère requête partait entre les 2 writes)
- ✅ **[Refresh rejected fix — 2026-05-18]** `refreshAccessToken()` retourne désormais un enum `RefreshResult { success, networkError, rejected }` au lieu d'un bool. Le 401/403 du serveur (session purgée en DB, JWT_REFRESH_SECRET changé, token signé par une autre instance) est traité comme `rejected` → `startup_page.dart` purge les tokens + redirige vers `/login` au lieu de laisser passer en cache. Le 5xx/timeout/SocketException restent `networkError` → tolérance hors-ligne légitime. `http_service.dart` switch sur les 3 cas et appelle `_auth.logout()` quand le refresh est rejeté pour éviter une boucle au prochain boot. Corrige le bug "je relance l'app, je suis pas authentifié mais je vois quand même mon cache" — l'user va maintenant droit au login quand le serveur l'a effectivement déconnecté.
- ✅ **[Login/Register dark mode — 2026-05-18]** Bug "moitié sombre / moitié claire" sur la page login en dark : cause = `Scaffold(backgroundColor: Colors.grey[200])` hardcodé. Fix complet : login.view.dart réécrit (structure alignée sur register, 5 sous-widgets privés), `AuthLogo` nouveau composant partagé (logo enveloppé dans container `surfaceContainerHighest` + border `outlineVariant` → cadre adaptatif au thème), `SquareTile` theme-aware (`outlineVariant` + `surfaceContainerHighest` au lieu de `Colors.white` + `Colors.grey[100]`), tous les `Colors.X` hardcodés (grey/red/orange) remplacés par tokens `colorScheme`. Cohérence visuelle login ↔ register garantie via `AuthLogo` partagé + même `Scaffold`/SafeArea/LayoutBuilder/ConstrainedBox(maxWidth: 480).
- ✅ **[Profile UX cleanup — 2026-05-18]** 3 bugs UX corrigés en batch :
  1. **Badge "Nouveau" changelog supprimé** (`changelog_card.dart` réécrit, 126 lignes vs 286). L'item reste cliquable pour ouvrir le `ChangelogDialog` (qui re-traduit lui-même), mais plus de badge non-persistant qui reflashait à chaque ouverture du profil. La popup au démarrage suffit à signaler les nouveautés.
  2. **Avatar picker DiceBear supprimé** (`avatar_picker_sheet.dart` supprimé). Remplacé par un simple `TextFormField` avec validation URL (require_protocol http/https), preview live de l'avatar via setState, fallback initial si URL vide/invalide. Clés ARB nettoyées + remplacées (`avatarUrlLabel`, `avatarUrlInvalid` × 7 langues). Upload multipart toujours TODO (nécessite multer + sharp + NAS volume).
  3. **Slider notation commentaire supprimé** (`comment_input.dart` réécrit, 91 lignes vs 136). Le Slider 1-10 + bouton "Ajouter une note" supprimés ; la signature `onSubmit(content, int? rating)` est conservée pour compat BLoC mais appelée avec `rating: null`. La rangée "Votre note" en bas du detail manga utilise déjà `UserRatingStars` (5 étoiles tap-to-rate mappées 0-10) — pas de duplication réelle, juste un pattern visuel commun.

### Bibliothèque
- ✅ Add / Remove / Get (CRUD complet)
- ✅ Filtrage du contenu mature
- ✅ Statuts de lecture (`ReadingStatus`)
- ✅ Progression par chapitres (`readChaptersCount`)
- ✅ Mode offline complet (cache + queue + sync)
- ✅ **[Phase 5 — Mai 2026]** `LibraryService.recordChapterLog`, `toggleChapterSkip`, `getChapterLog` — log additif des sessions (replays, hors-séries skippés, scroll position pour reprise de lecture). DTO `ChapterLogDto`. Pas encore intégré dans la UI (TODO : icône skip sur la liste détail).
- ✅ **[2026-09-05]** Bascule auto « À jour » → « En cours » quand un nouveau chapitre est détecté — voir section « Bascule auto » ci-dessous.

### Amis (Phase 6)
- ✅ **[Phase 6 — Mai 2026]** `FriendsService` côté Flutter avec cache 24h (`cached_friends`), méthodes `getAcceptedFriends`, `getPendingRequests`, `sendRequest`, `updateStatus`, `deleteFriendship`, `searchUsers`. DTOs `FriendshipDto` (avec helper `displayName`), `UserSearchResultDto`. Enregistré dans GetIt.
- ✅ **[Phase 6.1 — Mai 2026]** UI complète : `FriendsBloc` (events Load/Search/Send/Respond/Remove), `FriendsListPage` avec onglets *Amis* (acceptés) + *Demandes* (pending) avec badges compteurs, `UserSearchField` réutilisable (debounce 300 ms), `FriendListTile` partagé. Route `/friends`. Tile dans Profile (icône People, couleur teal). 7 langues complètes (15 nouvelles clés). 0 issue flutter analyze.
- ✅ **[Phase 6.2 + 8.2 — Mai 2026]** Badge unifié sur l'icône Profile du `BottomNavBar` : `NotificationCountsService` (polling 60s sur `/friends/pending` + `/sharing/inbox/unseen-count`, expose `Stream<int>`), `_NotifBadgedIcon` via `Badge.count` Material 3. Refresh forcé après acceptation d'une demande d'ami ou ouverture de l'Inbox (`getIt<NotificationCountsService>().refresh()`). Service `start()/stop()` géré par le shell `BottomNavbar`.

### Commentaires (Phase 7)
- ✅ **[Phase 7 — Mai 2026]** `CommentsService` côté Flutter (DTOs `CommentDto`, `CommentsPage`, enum `CommentSort`). Méthodes `listForManga`, `listReplies`, `create`, `reply`, `update`, `delete`, `report`. Enregistré dans GetIt.
- ✅ **[Phase 7.1 — Mai 2026]** UI complète : `CommentsBloc` (par muId, events Load/LoadMore/Post/Edit/Delete/ChangeSort), `CommentsSection` widget self-contained avec `BlocProvider`, `CommentInput` (validation 3-2000 chars + rating optionnel via Slider 1-10), `CommentTile` (avatar + displayName + date relative + rating + menu delete). Intégré au bas de `late_detail.view.dart`. Toggle `SegmentedButton` Recent/Top. Pagination "Load more". 7 langues complètes (16 nouvelles clés ICU pluriels). 0 issue flutter analyze.

### Partage entre amis (Phase 8)
- ✅ **[Phase 8 — Mai 2026]** `SharingService` côté Flutter avec DTOs `MangaShareDto` (helper `isNew`). Méthodes `shareMangaWithFriends`, `getInbox`, `markAllSeen`, `getUnseenCount`. Enregistré dans GetIt.
- ✅ **[Phase 8.3 — Mai 2026]** `ReadingGroupsService` côté Flutter + DTOs `ReadingGroupDto` / `ReadingGroupMemberDto` (avec helper `effectiveName`, `effectiveDisplayName`). Méthodes `createGroup` (avec invitations initiales), `getMyGroups`, `getGroup` (à poll 30s pour la sync), `invite`, `leave`. Enregistré dans GetIt (`dependsOn: [HttpService]`).
- ✅ **[Phase 8.3 UI — Mai 2026]** Pages reading groups complètes : `ReadingGroupsBloc` (LoadReadingGroups, LeaveGroupRequested) + `ReadingGroupDetailBloc` dédié (LoadGroupDetail + Timer 30s `PollGroupDetail` cancel au close), `ReadingGroupsListPage` (cards avec membres + progression), `ReadingGroupDetailPage` (header coloré + bouton "Ouvrir le manga" + liste détaillée membres avec badge OWNER + progression). Routes `/reading-groups` + `/reading-groups/:groupId`. Tile dans Profile (icône `groups_outlined`, couleur indigo). 11 nouvelles clés × 7 langues = 77 traductions. 0 issue flutter analyze.
- 🔴 **[Phase 8.3 TODO restant]** Bouton "Lire à deux" sur la fiche manga (modal pour créer un groupe depuis `detail_bloc_view.dart`). Reste à câbler — 1280 lignes du fichier détail à toucher avec précaution.
- ✅ **[Phase 8.1 — Mai 2026]** UI complète : `ShareMangaSheet` modal (multi-select amis avec checkboxes, message 280 chars, bouton Envoyer), `InboxPage` (cartes avec badge "Nouveau", tap pour ouvrir le manga, mark-as-seen auto au mount), bouton share dans AppBar de `detail_bloc_view.dart`, tile Inbox dans Profile. Route `/inbox`. 13 nouvelles clés × 7 langues = 91 traductions.
- ✅ **[Phase 8.2 — Mai 2026]** Badge BottomNavBar (cf. Phase 6.2) inclut désormais les shares non-vues — service unifié + polling 60s.

### Recommandations
- ✅ Liste paginée, sections par genre, pépites cachées, cold start bibliothèque vide
- ✅ **[2026-08-28]** « Pas intéressé / déjà vu » — appui long sur une carte → feuille modale (déjà lu / pas intéressé / vu ailleurs) → SnackBar avec annulation immédiate. `RecommendationDismissalService` (lazy singleton **sans `dependsOn`** : dépendances résolues à l'appel, l'ordre du service locator n'est pas touché), `DismissibleRecommendationCard` (centralise le mapping DTO → `MangaCard`, avant dupliqué ×3), `MangaCard.onLongPress` optionnel (nul ailleurs → aucun autre écran modifié), event `DismissRecommendation` sur `HomePageBloc`. Cache local invalidé à chaque rejet, sinon le titre revient pendant 2 h. i18n ×7 (14 clés). +19 tests.

### Mode hors ligne (correctifs-août)
- ✅ **[2026-08-31]** Mode offline réparé et frontière assouplie — cause racine : l'exception `InvalidCredentialsException` levée localement (sans appel réseau) et la détection `on SocketException` (code mort sur web) empêchaient le repli sur le cache. Solution : `failure_classifier.dart` (taxonomie 4 modes), `SessionExpiredException` (credentials absents = sessionExpired), cache servi en lecture sur `network`, `sessionExpired` **et** `sessionRejected` (401/403 — décision produit : l'authentification ne peut pas bloquer des données déjà en cache). Contrepartie : `AuthService.logout()` purge le cache via `offline_cache_purge.dart` ; `clearSessionTokens()` (invalidation automatique) le conserve. `SessionRejectedBanner` non bloquant. 26 tests (classifier, DetailBloc, LibraryBloc, LibraryService, SearchBloc web).
- ✅ **[2026-08-31]** Progression de lecture conservée hors ligne — `LibraryService.getLibraryEntry` dispose d'un repli cache ; avant, la fiche s'affichait comme si le manga n'était pas dans la bibliothèque.

### Bascule auto « À jour » → « En cours » (2026-09-05)

Branche `feat/auto-status-en-cours` (base `59a86a1`), pendant API `feat/auto-status-en-cours` (base `d7fd6fd`). **Déployer l'API avant l'app.**

- **Règle produit** : *« si on détecte un nouveau chapitre sur un manga que j'ai marqué "à jour", c'est qu'on n'est plus à jour : on est "en cours" »*. « À jour » = `ReadingStatus.caughtUp`, « En cours » = `ReadingStatus.reading` (valeurs de fil identiques à l'API). Pas de statut « abandonné » / « en pause » : `readLater` et `completed` sont ceux qui ne bougent jamais.
- **Partage des rôles** : l'API bascule quand `manga.total_chapters` **augmente** (sync nocturne, signalement communautaire, refresh des détails) — donc aussi app fermée ; un rafraîchissement de la bibliothèque suffit alors. L'app bascule sur la détection **locale** (site de scan via le lien personnalisé), invisible pour l'API.
- **Fichiers** : `lib/features/library/services/reading_status_auto_update_rule.dart` (décision pure `shouldFlipToReading`) ; `reading_status_auto_update.service.dart` (`reconcileLibrary` : `hasNewChapters` + bascule + **un seul** `PUT /library/status` par manga grâce à un mémo levé quand l'API confirme + `cacheLibrary` ; `onNewChapterDetected` : détection ponctuelle, serveur prévenu + entrée du cache patchée). **Non enregistré dans GetIt** (résolution paresseuse) → ordre du service locator inchangé.
- **Branchements** : `LibraryBloc._enrichWithNewChapters` (1 lecture `getAllNewChapters()` au lieu de N `hasNewChapters`), `ChapterCheckBackgroundService` (io, après `addNewChapter`), `DetailBloc._checkForNewChapters` → event `ReadingStatusAutoFlipped` (reflet local, aucun appel réseau). `MangaQuickViewDto.copyWith` (nouveau) — l'ancien enrichissement reconstruisait le DTO à la main et **perdait `userReportedTotalChapters`**, corrigé au passage. `web_view_io.dart` **non touché** (autre session) : le lecteur passe par `saveChapterProgress` → l'API recalcule le statut.
- **Décisions** : mémo anti-doublon par instance de service ; session rejetée / erreur HTTP → rien mémorisé, nouvelle tentative au chargement suivant ; hors ligne → `OfflineAction.updateMangaStatus` en file et entrée « En cours » tout de suite. L'entrée apparaît « En cours » dès que la règle s'applique, même si l'appel réseau échoue (la détection locale est la vérité côté app, l'API converge). `DetailBloc` reste au-dessus des seuils (949 l., 921 avant : +1 event + handler de 8 lignes), pas de refonte ici.
- **Tests** : +25 (205 → 230) — règle (9), service mocktail (12 : un seul appel, dédup cache→réseau, ré-armement après confirmation API, cache patché, session rejetée), `LibraryBloc` (4).
- **Reste à faire** : vérifier sur téléphone après une vraie détection (lien personnalisé) ; PR / merge non faits (push de branche uniquement).

### Lecteur intégré (correctifs-août)
- ✅ **[2026-08-31]** Correctif boucle Cloudflare — cause racine : le script du bloqueur de publicités supprimait les éléments de la vérification Cloudflare du DOM (iframe Turnstile = `iframe[sandbox]`, attribut `[data-cfasync]`, correspondance sous-chaîne sur « ad »). Solution : `ChallengeAllowlist` (liste blanche domaines CF/hCaptcha/reCAPTCHA par suffixe), nettoyage DOM suspendu pendant un défi, « ad » reconnu en mot entier, script rendu arrêtable et idempotent, `WebViewUserAgent` (retrait `; wv`/`Version/4.0`/`Build/…`), `ChallengeLoopDetector` + `ChallengeEscapeDialog` (porte de sortie après 3 défis en 90 s). i18n ×7. 4 fichiers de tests unitaires.
- ✅ **[2026-08-31]** Barre d'actions du lecteur à deux niveaux — `ReaderActionBar` : actions rapides (Rafraîchir, Bloqueur) + menu trois points (Télécharger, Copier URL, Mode interactif, Aide). Bouton Rafraîchir préserve la position de lecture.

### Accueil « catalogue » (2026-09-05 — branche `feat/home-catalog-sections`)
- ✅ **Accueil en sections façon catalogue** : `GET /mangas/home/sections` (contrat codé contre fixtures, API implémentée en parallèle — **déployer l'API avant l'app**). Liste verticale de sections dans l'ordre du serveur, chacune = en-tête (`PastelTile` + icône Material outlined par `kind` + titre traduit + « Tout voir ») + carrousel horizontal de `MangaCard` (proxy cover, titre, note, **pastille de type** `CoverBadge` quand l'item porte `type`). Squelettes (`AppSkeletonBox`), états vide/erreur via `AppEmptyState` / `AppErrorState`, pull-to-refresh, bandeau hors ligne / session rejetée. Responsive via `HomeLayoutMetrics` (largeur de carte 120 → 160 et cover 3:4 selon `AppBreakpoints`, contenu centré `AppContentWidth`).
- ✅ **Page « Tout voir »** `/home/section/:id` (`HomeSectionPage` + `HomeSectionPageBloc` factory GetIt paramétrée) : grille paginée scroll infini (`page`/`limit`, dédoublonnage `muId`), même en-tête + compteur pluriel de titres, 404 → état « section introuvable », hors ligne → aperçu du cache de l'accueil sans pagination. Titre immédiat via `HomeSectionExtras` (kind + params) ou déduit de la réponse sur accès direct (F5 web).
- ✅ **Couche données** : `HomeSectionKind` (+ `tryParse`, kind inconnu → ignoré), `HomeSectionParams` / `HomeSectionDto` / `HomeSectionsDto` / `HomeSectionsPageDto`, `MangaQuickViewDto.type` / `.genres` optionnels ; `HomeSectionsService` (limit borné 5..40, cache `cached_home_sections`, dépendances résolues à l'appel) ; `HomeSectionsBloc` (cache d'abord, `classifyFailure`, un seul chargement en vol). Enregistrements GetIt **ajoutés en fin, lazy, sans `dependsOn`**.
- ✅ **i18n** : 36 clés × 7 langues (`homeSection*`, `genre*` pour 15 genres fréquents — table `HomeSectionL10n`, repli sur le nom brut).
- ✅ **`HomePageBloc` allégé** : ne charge plus tendances / nouveautés / populaires (remplacés par les sections) — utilisateur + recommandations uniquement ; l'ancienne redirection forcée vers `/login` depuis la vue est retirée (cohérent avec la frontière offline 2026-08-31). `MangaService` intact (autres écrans).
- ✅ **Tests** : +70 (205 → 275) — DTO/fixtures (15), service (16), `HomeSectionsBloc` (11), `HomeSectionPageBloc` (8), helper l10n (10), widget tests accueil (5) + « Tout voir » (5) en fr. Piège à retenir : dans un `testWidgets`, **créer les BLoCs dans le corps du test** (pas dans `setUp`), sinon leurs streams naissent hors de la zone FakeAsync et le `BlocBuilder` ne reçoit jamais les émissions entre deux `pump`.
- 🔴 **Reste à faire** : valider sur téléphone + Chrome avec l'API réelle ; `home_page.dart` (ancienne vue non-BLoC) et `homepage_manga_list.dart` sont désormais du code mort à supprimer dans une session dédiée ; les `_section` handlers `LoadPopularMangas` / `LoadNewMangas` / `LoadTrendingMangas` de `HomePageBloc` ne sont plus dispatchés (à retirer avec `HomePageDataLoader.snapshotCache`).

### Mangas
- ✅ Page d'accueil — `HomePageBloc` (utilisateur + recommandations) + `HomeSectionsBloc` (sections catalogue, cf. ci-dessus)
- ✅ Page de détails — `DetailBloc` (factory)
- ✅ Affichage genres avec Chip Material 3 (Wrap)
- ✅ Recherche
- ✅ **[Phase 4 — Mai 2026]** `RefreshableMangaImage` accepte `useProxy: true` → URL stable `/mangas/:muId/cover?size=...` côté API (zéro placeholder, cache CDN 30j). `MangaCard` et `MangaRow` activent désormais le proxy. `MangaQuickViewDto.coverProxyUrl({size})` helper côté DTO.

### Profil
- ✅ Page Profile modernisée (Material 3, composants réutilisables)
- ✅ Changement de mot de passe
- ✅ Suppression de compte
- ✅ Cache infos utilisateur (7 jours, mise à jour en arrière-plan)
- ✅ Changelog intégré
- ✅ **[Phase 2 — Mai 2026]** Page Statistiques `/stats` accessible depuis Profile : total mangas, répartition par statut (barres proportionnelles), chapitres lus, temps de lecture estimé, taux de complétion, dernière lecture, top 5 genres. Cache 1h via StorageService. Responsive 1/2 colonnes via LayoutBuilder. 7 langues complètes (i18n).
- ✅ **[Phase 3 — Mai 2026]** Page d'édition profil `/profile/edit` : displayName, bio (max 500), avatar URL (preview live), date de naissance (DatePicker), genre (ChoiceChips), opt-in profil public. `UserInformationDto` étendu avec `effectiveDisplayName` (fallback username). PATCH `/user/profile` côté API. HttpService gagne la méthode `patchWithAuthTokens`. 7 langues complètes.
- 🔴 **[Phase 3 TODO]** Widget `AvatarPicker` (sélection image cross-platform via `cross_file` / `image_picker` + upload multipart). Repoussé à une session dédiée — le formulaire actuel accepte une URL externe en attendant.

### Infrastructure
- ✅ Architecture BLoC complète
- ✅ Mode offline-first (OfflineCacheService, CacheHelperService, SyncService)
- ✅ i18n 7 langues (FR, EN, DE, JA, KO, PT, ES)
- ✅ Sélecteur de langue dans le profil
- ✅ Composants réutilisables dans `core/components/` (8 composants)
- ✅ `AppRadius` pour la cohérence des arrondis
- ✅ CI/CD GitHub Actions (`release_workflow.yml`) — APK Android + GitHub Releases
- ✅ **[Phase 9 — Mai 2026]** `ResponsiveLayoutMixin` dans `core/utils/responsive_layout.dart` : 4 breakpoints (compact 600 / medium 840 / expanded 1240 / large 1440), helpers `horizontalPadding`, `maxContentWidth`, `gridColumns`, `isMobile/isTablet/isDesktop`. Adopté dans `home_page.dart`.
- ✅ **[Phase 10 — Mai 2026]** `AppSpacing` dans `core/theme/app_spacing.dart` : tokens xs/s/m/l/xl/jumbo + helpers EdgeInsets pré-fabriqués (paddingAllM, paddingHorizontalM, etc.) — remplace les `EdgeInsets.all(16)` magiques.
- 🔴 **[Phase 9/10 TODO]** Adoption progressive du mixin et d'AppSpacing dans les 4 autres pages cibles (`library_bloc_view.dart`, `detail_bloc_view.dart`, `language_selector_button.dart`, etc.). Les pages actuelles fonctionnent déjà, l'enjeu est la cohérence — refactor session-par-session sans risquer la stabilité.
- 🔴 **[Phase 10 TODO]** Refactor des 253 `Colors.*` hardcodés dans 15 fichiers. Étendre `AppColors` avec tokens `surface/inputFill/dividerColor` par brightness. Bascule dark/light propre à valider page par page.

### 🎨 Design System (Session 2026-05-18)

Session de durcissement du design system pour résoudre la critique "les couleurs orange sont moches" + "design Stats/Profile pas joli" + "Detail c'est bien".

#### Primitives `core/components/` créés
- ✅ **`AppCard`** + variantes `tonalPrimary` / `outlined` — carte de contenu standard (radius xxxl, padding 16, surfaceContainerLow)
- ✅ **`AppListTile`** — tile avec leading/title/subtitle/trailing tonal
- ✅ **`AppAvatar`** (small/medium/large) — avatar circulaire avec fallback initiale, plus de CircleAvatar ad-hoc disséminé
- ✅ **`AppChip`** + variantes `primary` / `outlined` — pastilles M3 (radius xl)
- ✅ **`AppCountBadge`** — compteur inline ("12 mangas") 
- ✅ **`AppEmptyState`** — icône + titre + sub + CTA tonal (rouge override)
- ✅ **`AppErrorState`** — error + bouton retry tonal (rouge override)
- ✅ **`OfflineBanner`** — bandeau hors ligne avec `errorContainer` (remplace `Colors.orange` hardcodé partout)

#### Règle de design durcie
- `.claude/rules/flutter-widgets.md` : règle DURE "vérifier `core/components/` AVANT de créer un widget visuel ; si pas trouvé → créer dans `core/components/` (pas dans `features/X/widgets/`)". Tableau des primitives + section "Modern Material 3 Google look" avec règles esthétiques.

#### Pages refactorées vers les primitives (0 nouveau issue analyze)
- ✅ `StatsView` — `AppCard.tonalPrimary` hero, `AppCard` stats, `AppChip` genres, `AppEmptyState`/`AppErrorState`. Supprimé 4 widgets feature-specific redondants.
- ✅ `InboxPage` — `AppCard` (background highlightée si non-vue), `AppAvatar.large`, `AppChip.primary` badge NOUVEAU
- ✅ `FriendsListPage` + `FriendListTile` + `UserSearchField` — `AppCard`, `AppAvatar`, `IconButton.filledTonal`, `AppEmptyState`/`AppErrorState`
- ✅ `ReadingGroupsListPage` + `ReadingGroupDetailPage` — `AppCard.tonalPrimary` hero, `AppChip.primary` badges OWNER + members count, `AppAvatar`
- ✅ `CommentsSection` + `CommentTile` — `AppCard`, `AppAvatar`, `AppChip.primary` rating + sort. **Remplacement SegmentedButton orange par 2 AppChip cliquables**.
- ✅ `ProfileEditView` — Hero avatar cliquable 120px avec badge ✏️, sections labels colorées (`profileSectionIdentity`, `Demographics`, `Privacy`), `AppCard` partout
- ✅ `ProfileHeader` (Phase 3.1) — étendu pour afficher displayName + bio + avatarUrl du Phase 3, badge ✏️ pour ouvrir Profile Edit
- ✅ `ShareMangaSheet` — utilise `AppAvatar`

#### Bugs fixés en session
- ✅ **Auth `column User.createdAt does not exist`** : `npm run migration:run` a appliqué les 5 migrations
- ✅ **Search 500** (MU API durcie) : `safeLimit = 20` par défaut + log détaillé du body MU response
- ✅ **Cover 404 sur `/thumb/`** : `medium_cover_url` toujours préféré, 302 redirect au lieu de fetch Node
- ✅ **PATCH /user/profile 400** (chaînes vides) : skip empty strings + filtrer avatarUrl sans protocole. **Debug logs ajoutés** pour diagnostic si bug persiste.
- ✅ **Cache HTTP `immutable`** sur cover 404 : remplacé par `max-age=300` (5 min) → si une URL casse, le browser réessaye max 5 min plus tard
- ✅ **SegmentedButton orange** (Recent/Top commentaires) → 2 `AppChip` cliquables
- ✅ **`Colors.orange` hardcodé** dans 5 fichiers → primitive `OfflineBanner` + `theme.error`
- ✅ **`FilledButton.tonal` orange par défaut** dans `AppEmptyState`/`AppErrorState` → override style `primaryContainer`/`onPrimaryContainer` (rouge tonal)
- ✅ **Tag "À jour" orange** (`AppColors.accent` dans `reading_status.enum.dart`) → teal `#00897B`

#### Features ajoutées
- ✅ **Bouton "Lire à deux"** dans AppBar fiche manga (icône groups_outlined) → ouvre `CreateReadingGroupSheet` (nom optionnel + multi-select amis) → après création, navigation vers `/reading-groups/:id`
- ✅ **AvatarPickerSheet** — modal 8 styles DiceBear + shuffle + bouton "Importer" disabled (Coming Soon)
- ✅ **Bouton "Lire à deux"** sur fiche manga + bouton "Partager"

#### TODOs résiduels (en attente du user)
- 🔴 Diagnostic exact du PATCH 400 persistant (logs Flutter ou DevTools nécessaires)
- 🔴 Précisions du user sur ce qui déplaît dans Stats / Profile (en attendant, refonte safe-only)
- 🔴 Upload avatar multipart (multer + sharp + volume NAS, ~3h infra)

### 🚀 Prochaine grande étape : **Google Play Store readiness**

Demandée par l'user le 2026-05-18 — **à faire dans une session dédiée**, pas maintenant.

**Skill** : `/playstore-readiness` (déjà existant — voir `.claude/skills/playstore-readiness/SKILL.md`)

**Checklist principale** :
- 🔴 **Signing** : retirer `key.properties` du repo + rotation keystore (CRITIQUE sécurité)
- 🔴 **App Bundle** (`.aab`) au lieu d'APK pour la release (Play Store 2024+ obligatoire)
- 🔴 **targetSdkVersion ≥ 34** (exigence Play Store 2024+)
- 🔴 **ProGuard / R8** activés en release (`minifyEnabled true`, `shrinkResources true`)
- 🔴 **Privacy policy URL** publique et stable (hébergée — actuellement dans `legal/PRIVACY_POLICY.md` à publier)
- 🔴 **Permissions Android** : chaque permission dans `AndroidManifest.xml` doit avoir une justification user-facing claire
- 🔴 **Tests minimum** : 1 widget test + 1 BLoC test par feature
- 🔴 **Accessibilité** : labels TalkBack, contraste WCAG AA, font scaling
- 🔴 **Performance** : cold start < 5s, pas de jank > 16ms
- 🔴 **Upload Play Console automatisé** (alpha / beta / prod) via CI/CD
- 🔴 **Screenshots store** (phone + 7" tablet + 10" tablet) — 8 visuels recommandés
- 🔴 **Feature graphic** 1024×500 + icône 512×512
- 🔴 **Privacy form Play Console** : data safety section (quelles données on collecte, partage, type)

**Estimation** : 1 jour complet de boulot + back-and-forth avec Play Store review.

---

## 🔴 À faire

### 🔒 Sécurité (PRIORITÉ HAUTE — voir known-issues.md)
- 🔴 **Retirer `key.properties` du repo** + rotation du mot de passe keystore
- 🔴 Ajouter `android/key.properties`, `*.jks` au `.gitignore`

### 🌐 Cross-platform (évolution iOS/Web — PRIORITÉ HAUTE)
- 🔴 Audit complet via skill `/cross-platform-audit`
- 🔴 Abstraire `workmanager` derrière `BackgroundTaskService` (impl Android/iOS/Web)
- 🔴 Abstraire `notification_service.dart` avec Darwin fallback iOS
- 🔴 Retirer / abstraire `dart:io` direct dans `lib/`
- 🔴 Migration vers `go_router` (obligatoire avant build web)

### 📱 Play Store quality (évolution)
- 🔴 Build **App Bundle** (`.aab`) en plus de l'APK dans la CI
- 🔴 Upload Play Console automatisé (alpha / beta / prod)
- 🔴 Vérifier `targetSdkVersion` ≥ 34
- 🔴 ProGuard / R8 activés en release
- 🔴 Privacy policy URL
- 🔴 Tests : 1 widget + 1 BLoC test par feature minimum
- 🔴 Audit accessibilité (`Semantics`, contraste, TalkBack)

### 🎨 Design system (évolution)
- 🔴 Créer `lib/core/theme/app_spacing.dart`
- 🔴 Promouvoir `MangaCard`, `MangaRow`, `OfflineBanner`, `LoadingSkeleton`, `EmptyState`, `ErrorState` vers `core/components/`
- 🔴 Migration progressive `EdgeInsets.all(16)` → `AppSpacing.m`

### Court terme (v0.4.0)
- 🔴 Activer le thème sombre (code préparé dans `AppTheme`)
- 🔴 Migration vers `go_router`
- 🔴 Écrire les tests BLoC
- 🔴 GitHub Actions : lint + tests + build App Bundle
- 🔴 Photo de profil (backend prêt)
- 🔴 Proxy images MangaUpdates (endpoint CORS côté API)

### Moyen terme (v0.5.0)
- 🔴 Onboarding utilisateur (âge, langue, genres favoris)
- 🔴 Google OAuth2
- 🔴 Statistiques utilisateur (chapitres lus, streak, top genres)
- 🔴 Historique de recherche
- 🔴 **iOS readiness** (skill `/ios-readiness`)
- 🔴 **Web readiness** (skill `/web-readiness`)

### Long terme (v0.6.0+)
- 🔴 Recommandations LightFM
- 🔴 Alertes nouvelles sorties (Firebase Messaging multi-plateforme)
- 🔴 Espace communautaire
- 🔴 Calendrier des sorties
- 🔴 Privacy Manifest iOS (exigence iOS 17+)

---

## 🐛 Bugs résolus (résumé)

- ✅ Race conditions `DetailBloc` → factory dans GetIt
- ✅ Faux positifs offline → détection via `SocketException` *(supersédé — voir ci-dessous)*
- ✅ Perte actions offline → gestion échecs `SyncService`
- ✅ `readChaptersCount` incorrect après suppression → reset explicite
- ✅ **[2026-08-31]** Mode hors ligne inutilisable (token expiré, token rejeté) → `classifyFailure()` + frontière assouplie + `SessionExpiredException`
- ✅ **[2026-08-31]** Boucle Cloudflare indéfinie dans le lecteur → bloqueur JS réécrit, `ChallengeAllowlist`, `ChallengeLoopDetector`
- ✅ **[2026-12-07]** Fiche manga : seule la section du chapitre en cours (dernier lu + 1) est ouverte, elle suit la progression tant que l'utilisateur n'a pas ouvert/fermé de section ; défilement vers elle à l'ouverture. Décision pure `ChapterSectionHelper.sectionIndexToOpen` (testée). L'ancien état persisté des sections (obsolète) n'est plus restauré.
- ✅ **[2026-08-31]** Progression de lecture perdue hors ligne → `LibraryService.getLibraryEntry` avec repli cache

> Voir `.claude/memory-bank/known-issues.md` pour le détail (et 7 problèmes actifs détectés à l'audit cross-platform de mai 2026).

---

## 📈 Progression globale

**≈ 58% du MVP** (23/40 fonctionnalités principales).

Prochaines priorités :
1. Sécurité (retirer `key.properties`)
2. Cross-platform (abstractions pour iOS/Web)
3. Design system (AppSpacing + composants promus)
4. Tests (couverture BLoC + widget)
5. Play Store quality (App Bundle + accessibilité)
