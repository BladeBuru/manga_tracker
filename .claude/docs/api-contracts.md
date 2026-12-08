# Documentation : Contrats API — Manga Tracker Flutter

Liste des endpoints API consommés par l'application Flutter.

## Base URL

```
dev  : http://localhost:3000
prod : https://api.manga-tracker.com  (à confirmer)
```

Configurable via `flutter_dotenv` :
- `.env.development`
- `.env.production`

---

## Authentification

Toutes les requêtes protégées utilisent `HttpService` qui gère le JWT automatiquement.

```
Header : Authorization: Bearer <accessToken>
```

En cas d'expiration (401) → `HttpService` rafraîchit automatiquement via `POST /auth/refresh`
(`SessionRefresher` : un seul échange à la fois).

**Sémantique (depuis 2026-10)** : l'API répond **401** (jamais 403) à un jeton
absent, invalide ou expiré, sur les deux gardes. Seul un 401/403 **avec le
corps JSON de l'API** (`{"statusCode": 401, …}`) est un refus de session ; une
page HTML de pare-feu ou une coupure réseau ne le sont pas.

**Rotation tolérante** : chaque refresh crée une nouvelle session et marque
l'ancienne `rotated_at`. Un refresh token déjà échangé reste accepté **2 min**
(rejeu d'une réponse perdue, deux appareils/onglets) et renvoie la session
courante de la chaîne ; au-delà → 401. Tolérance d'horloge : 30 s.

### Endpoints Auth

| Méthode | Route | Auth | Corps | Réponse Flutter |
|---------|-------|------|-------|-----------------|
| `POST` | `/auth/register` | Public | `{ email, password, name }` | `{ accessToken, refreshToken }` |
| `POST` | `/auth/login` | Public | `{ email, password }` | `{ accessToken, refreshToken }` |
| `POST` | `/auth/refresh` | RefreshToken | — | `{ accessToken, refreshToken }` — **401** si session inconnue / rotation hors délai ; non limité par le throttler |

---

## Mangas

| Méthode | Route | Auth | Query | DTO Flutter |
|---------|-------|------|-------|-------------|
| `GET` | `/mangas/popular` | JWT | `?page=1&limit=20` | `List<MangaQuickViewDto>` |
| `GET` | `/mangas/trending` | JWT | `?page=1&limit=20` | `List<MangaQuickViewDto>` |
| `GET` | `/mangas/new` | JWT | `?page=1&limit=20` | `List<MangaQuickViewDto>` |
| `POST` | `/mangas/search` | JWT | body JSON `{search_pattern, page?, limit?}` | `SearchResultsPageDto` (enveloppe `{results, totalHits, page, perPage, hasMore}`) — tri par pertinence MangaUpdates ; tableau nu `List<MangaQuickViewDto>` si `page` absent (rétrocompat ≤ 0.11.0) |
| `GET` | `/mangas/:muId` | JWT | — | `MangaDetailsDto` — dont `aggregated_rating` (note globale MU + Manga Tracker au prorata des votes), `mu_rating_votes`, `total_rating_votes` |
| `GET` | `/mangas/:muId/ratings` | JWT | — | `RatingSummaryDto` `{mu_rating, mu_rating_votes, community_rating, community_rating_count, aggregated_rating, total_rating_votes}` — lu en base, relu après un vote |
| `GET` | `/mangas/:muId/community-recommendations` | JWT | — | `{sourceMuId, items: CommunityRecommendationDto[]}` — `{muId, title, year, mediumCoverUrl, rating, type, muVotes, appVotes, totalVotes, recommendedByMe, muSuggested}`, tri par total puis votes app puis poids de suggestion MU. `muSuggested` = suggestion calculée par MangaUpdates (lien `category`), affichée même sans vote |
| `PUT` | `/mangas/:muId/community-recommendations/:targetMuId` | JWT | body `{title?}` (fiche minimale si cible inconnue) | `CommunityRecommendationDto` — idempotent ; **400** source = cible, **404** source inconnue, **429** > 60 votes/h |
| `DELETE` | `/mangas/:muId/community-recommendations/:targetMuId` | JWT | — | `CommunityRecommendationDto` |
| `GET` | `/authors/:authorId` | JWT | — | `AuthorDetailsDto` `{id, name, actualName, associatedNames, imageUrl, bio, birthday, birthplace, genres, officialSite, works[], worksComplete}` — **404** inconnu, **503** MangaUpdates indisponible |
| `GET` | `/mangas/home/sections` | JWT | `?limit=20` (5..40, items par section) | `HomeSectionsDto` — `{generatedAt, sections: [{id, kind, params, items}]}` |
| `GET` | `/mangas/home/sections/:id` | JWT | `?page=1&limit=40` grille « Tout voir », `?page=N&limit=20` carrousels de l'accueil (5..40) | `HomeSectionsPageDto` — `{id, kind, params, page, limit, total, items}` ; **404** si `id` inconnu → `HomeSectionNotFoundException` |

### Accueil catalogue (`/mangas/home/sections`) — 2026-09-05

Consommé par `HomeSectionsService` (`features/home/services/`), `HomeSectionsBloc`
(accueil) et `HomeSectionPageBloc` — **un seul BLoC de pagination pour deux
surfaces** (2026-09-09) : la page « Tout voir » `/home/section/:id` (grille,
`limit = 40`) et le carrousel horizontal de l'accueil (`limit = 20`).

- `items[]` = même JSON que `/mangas/popular` (`muId, title, year,
  mediumCoverUrl, largeCoverUrl, rating`) **+ champs optionnels** `type`
  (string : `Manga`, `Manhwa`, `Manhua`…) et `genres` (string[]). Parsés par
  `MangaQuickViewDto.fromJson` (`type` / `genres` nullables, `toJson`
  rétrocompatible avec l'ancien cache).
- **Les sections ne portent pas de titre** : le client le déduit de `kind` +
  `params` via `HomeSectionL10n.title()` (ARB `homeSection*`, placeholders
  `genre` / `type` / `year`). L'**ordre des sections est celui du serveur**.
- `kind` connus (`HomeSectionKind`) : `latest`, `popular`, `top_rated`,
  `type` (`params.type`), `genre` (`params.genre`), `year` (`params.year`,
  entier), `community`, `hidden_gems`. Un `kind` **inconnu est ignoré sans
  planter** (`HomeSectionKind.tryParse` → `null` → section écartée) ; sur la
  page `/:id`, un `kind` inconnu conserve la page, le titre retombe sur l'`id`.
- Sections `type:*` possiblement absentes au début : rien n'est supposé, la
  liste affichée est exactement celle du serveur, sections vides masquées.
- `id` peut contenir `:` et des espaces (`genre:Slice of Life`) → encodé
  avec `Uri.encodeComponent` dans le chemin.
- Pagination : `hasMore = page * limit < total` (repli : page pleine ⇒
  suite) ; les doublons entre pages (insertion serveur entre deux appels)
  sont dédoublonnés côté client sur `muId`. Une page **vide** ferme la
  pagination **quoi qu'annonce `total`** — sinon un carrousel arrivé au bout
  redemanderait la même page à chaque geste de défilement.
- Carrousels de l'accueil (2026-09-09) : l'aperçu de `GET
  /mangas/home/sections?limit=20` est déclaré comme **page 1** sans requête
  supplémentaire (`SeedSectionPage`), et le défilement horizontal enchaîne
  sur `?page=2&limit=20`. Le `limit` du carrousel **doit** rester égal à
  celui de l'aperçu, sinon la page 2 chevaucherait ou sauterait des titres.
  Hors ligne, aucune requête n'est tentée : la section reste telle quelle.
- Fixtures du contrat : `test/fixtures/home_sections.json`,
  `test/fixtures/home_section_page.json`.

---

## Recommandations

| Méthode | Route | Auth | Query / Corps | DTO Flutter |
|---------|-------|------|---------------|-------------|
| `GET` | `/recommendations` | JWT | `?limit=50&offset=0&genre=` | `List<MangaQuickViewDto>` |
| `GET` | `/recommendations/by-genre` | JWT | `?topGenres=5&perGenre=10` | `Map<String, List<MangaQuickViewDto>>` |
| `GET` | `/recommendations/sleepers` | JWT | `?limit=20` | `List<MangaQuickViewDto>` |
| `POST` | `/recommendations/dismissals/:muId` | JWT | `{ reason }` | `DismissalDto` (201) |
| `DELETE` | `/recommendations/dismissals/:muId` | JWT | — | — (204) |
| `GET` | `/recommendations/dismissals` | JWT | — | `List<DismissalDto>` |

### Rejets « pas intéressé / déjà vu »

`reason` est **obligatoire** et vaut `already_read`, `not_interested` ou
`seen_elsewhere` (cf. `DismissalReason.wireValue` — à garder aligné sur l'enum
de l'API). Un titre écarté est retiré de **tous** les chemins de
recommandation côté serveur : liste paginée, sections par genre, pépites,
cold start, et recommandations de la fiche détail.

Codes de retour utiles : `429` quota atteint (60 rejets/heure et par
utilisateur), `404` manga inconnu au rejet ou rejet déjà annulé au retrait.
Un `404` sur le `DELETE` est traité côté app comme un succès — le résultat
voulu est atteint.

⚠️ Après un rejet ou une annulation, **invalider le cache local des
recommandations** (`OfflineCacheService.invalidateRecommendationsCache`) :
la première page est mise en cache 2 h, sinon le titre écarté réapparaît.

---

## Bibliothèque

| Méthode | Route | Auth | Corps | DTO Flutter |
|---------|-------|------|-------|-------------|
| `GET` | `/library` | JWT | — | `List<MangaQuickViewDto>` |
| `GET` | `/library/:muId` | JWT | — | `MangaQuickViewDto` |
| `POST` | `/library` | JWT | `{ muId }` | — |
| `DELETE` | `/library/:muId` | JWT | — | — |
| `PATCH` | `/library/:muId/status` | JWT | `{ readingStatus }` | — |
| `PATCH` | `/library/:muId/chapter` | JWT | `{ readChaptersCount }` | — |
| `PATCH` | `/library/:muId/custom-link` | JWT | `{ customLink }` | — |
| `PUT` | `/library/reading-position` | JWT | `{ muId, chapter, positionPercent }` | — |
| `GET` | `/library/:muId/reading-position` | JWT | — | `ReadingPositionDto?` |
| `GET` | `/library/release-calendar?days=14` | JWT | — | `ReleaseCalendarDto` |

### Calendrier des sorties estimées (API 2026-12)

**Déployer l'API AVANT l'application** (sinon `404` → page en erreur, rien
d'autre n'est touché). `days` : 1 à 60, défaut 14.

```json
{
  "today": "2026-12-07",
  "horizonDays": 14,
  "entries": [{
    "muId": 13933874837, "title": "…", "coverUrl": "…|null",
    "readingStatus": "reading", "userReadChapters": 130,
    "nextChapter": 132, "expectedOn": "2026-12-12",
    "windowStart": "2026-12-11", "windowEnd": "2026-12-13",
    "confidence": "high|medium|low", "confidenceScore": 0.92,
    "rhythm": "weekly|fixed_interval", "intervalDays": 7,
    "weekday": 6, "missedSlots": 0,
    "lastReleaseOn": "2026-11-28", "lastChapter": 131
  }],
  "summary": { "total": 0, "predicted": 0, "beyondHorizon": 0,
               "insufficientData": 0, "irregular": 0, "hiatus": 0,
               "completed": 0 }
}
```

Les dates sont des **jours** (`YYYY-MM-DD`, UTC côté serveur), lus en date
locale par `ReleaseCalendarDto.parseDay`. Ce sont des **estimations** déduites
des sorties passées connues de MangaUpdates (dates de scantrad, pas de dates
officielles) : l'écran l'affiche (« Estimé », confiance, avertissement).
`weekday` : jour ISO (1 = lundi). `missedSlots > 0` → « En retard sur son
rythme ». Page `/release-calendar`, ouverte par l'icône calendrier de la
barre « Bibliothèque ».

### Position de lecture (reprise inter-appareils, API PR #83)

**Déployer l'API AVANT l'application.**

`PUT /library/reading-position` — `chapter` entier ≥ 0, `positionPercent`
entre 0 et 100 (0 % = haut de page, 100 % = bas de page, cf.
`ReadingPositionCalculator`).

| Code | Signification | Réaction du client |
|------|---------------|--------------------|
| `200` | `{ "ok": true }` | position confirmée, file vidée |
| `400` | hors bornes | **abandon** (réessayer donnerait la même réponse) |
| `404` | manga hors bibliothèque | **abandon** |
| `429` | > 60 requêtes/min/utilisateur | position **conservée**, nouvel essai après une fenêtre de throttle |
| `5xx` / réseau | — | position **conservée** |

`GET /library/:muId/reading-position` — `200` →
`{ "chapter": number, "positionPercent": number, "updatedAt": "ISO-8601" }`,
`204` **sans corps** si aucune position en cours. Le client rend `null` sur
`204`, sur toute autre réponse et sur échec réseau : la reprise retombe alors
sur la mémoire locale, puis sur `dernier lu + 1`.

`GET /library/all` renvoie en plus, en champs **optionnels** (présents en bloc
ou absents) : `currentChapter`, `currentPositionPercent`,
`currentPositionUpdatedAt` — lus par `MangaQuickViewDto`.

🔒 **Le serveur remet ces champs à `null` de lui-même** quand le chapitre en
cours devient terminé. Cette règle **n'est pas** réimplémentée côté client : il
se contente de cesser d'envoyer (`ReadingPositionService.forget`) et de refuser
de rouvrir un chapitre `<= dernier lu` (`ReadingResumePolicy`).

⚠️ **Débit** : le lecteur mesure sa position toutes les 5 s. Le client limite à
**un envoi / 10 s / manga**, plus un envoi immédiat à la sortie du lecteur et au
passage en arrière-plan. Hors ligne, **une seule** position est retenue par
manga (la dernière), jamais une file d'actions à rejouer.

---

## Utilisateur

| Méthode | Route | Auth | Corps | DTO Flutter |
|---------|-------|------|-------|-------------|
| `GET` | `/user/information` | JWT | — | `UserInformationDto` (`username` immuable côté app, `displayName` affiché) |
| `PATCH` | `/user/profile` | JWT | `{ displayName?, bio?, avatarUrl?, dateOfBirth?, gender?, isProfilePublic? }` — `displayName: null` efface le nom à afficher ; corps ≤ 300 ko | `UserInformationDto` |
| `PUT` | `/user/name` | JWT | `{ name }` (3-32 car., pas d'email) — **409** si pris | `UserInformationDto` (non utilisé par l'app) |
| `PUT` | `/user/password` | JWT | `{ currentPassword, newPassword }` | — |
| `DELETE` | `/user/delete` | JWT | — | — |
| `GET` | `/user/stats` | JWT | — | `UserStatsDto` |
| `GET` | `/user/stats/history?limit=30&cursor=` | JWT | — | `ReadingHistoryPageDto` |

### Statistiques et historique complet (API 2026-12)

`GET /user/stats` — champs **ajoutés** (absents d'une ancienne API → valeurs
vides, `ReadingActivityDto.empty`) : `activity` (`chaptersLast7Days`,
`chaptersLast30Days`, `chaptersThisMonth`, `chaptersPreviousMonth`,
`activeDaysLast30`, `currentStreakDays`, `longestStreakDays`,
`averagePerActiveDay`), `chaptersPerMonth` (`{"YYYY-MM": n}`, 12 mois),
`chaptersByWeekday` (7 entiers, index 0 = lundi), `topSeries` (5 max :
`muId`, `title`, `coverUrl`, `chaptersRead`, `lastReadAt`). Seules les
données de l'utilisateur connecté.

`GET /user/stats/history` — historique complet du journal de lecture, plus
récent d'abord, pagination par curseur : `limit` 1-100 (défaut 30), `cursor`
= `nextCursor` de la page précédente. Réponse `{ "items": [{ "id",
"muId", "mangaTitle", "coverUrl", "chapterNumber", "isBonus", "readAt" }],
"nextCursor": "123" | null }`. `null` = fin. Page `/stats/history`, ouverte
par « Voir tout l'historique » sous « Dernières lectures ».

---

## Social : notifications, amis, recommandations, commentaires (2026-10)

> Règle commune : **tout code 2xx est un succès** (`isHttpSuccess`), plusieurs
> POST répondent 201 (`/sharing/inbox/mark-seen`, `/mangas/comments/:id/report`).
> Toute autre réponse lève `ApiException` (`lib/core/network/api_exception.dart`) ;
> le texte affiché vient de `userFacingErrorMessage` : `message` NestJS rédigé
> (chaîne, pas une liste de validation), sinon texte de l'app par code
> (429 « Trop de tentatives, réessayez dans un instant », 5xx, 403, 404, 409).

### Centre de notifications (`NotificationsService`)

| Méthode | Route | Réponse |
|---------|-------|---------|
| `GET` | `/notifications?limit=30&before=<ISO>` | `{ items: [...], unreadCount, nextBefore \| null }` |
| `GET` | `/notifications/unread-count` | `{ count }` (interrogé toutes les 60 s par `NotificationCountsService`) |
| `POST` | `/notifications/:id/read` | 200 `{ ok: true }` |
| `POST` | `/notifications/read-all` | 200 `{ updated }` |

Ligne : `{ id, type, createdAt, readAt|null, actor: {id, username, displayName|null}|null, manga: {muId, title, coverUrl|null}|null, data }`.
`id` / `actor.id` lus en nombre OU chaîne (gardés en `String`), `muId` entier
depuis un nombre ou une chaîne. **Type inconnu → ligne ignorée.**

| `type` | `data` | Toucher → |
|--------|--------|-----------|
| `friend_request` | `{ friendshipId }` | `/friends?tab=pending` |
| `friend_accepted` | `{ friendshipId }` | `/friends/:actorId` |
| `manga_share` | `{ shareId, message\|null }` | `/manga/:muId` |
| `reading_group_invite` | `{ groupId, groupName\|null }` | `/reading-groups/:groupId` |
| `new_chapters` | `{ latestChapter, previousTotal, readChapters }` | `/manga/:muId` |

Côté serveur : `friend_request` passe en lue quand la demande est acceptée ou
supprimée, `manga_share` quand `/sharing/inbox/mark-seen` est appelé.
Cache : première page sous `cached_notifications`.

### Amis (`FriendsService`)

| Méthode | Route | Note |
|---------|-------|------|
| `GET` | `/friends` | amis acceptés — cache `cached_friends` **5 min**, relu à l'ouverture de la page Amis et des sélecteurs |
| `GET` | `/friends/pending` | demandes reçues |
| `GET` | `/friends/sent` | **nouveau** — demandes envoyées (même forme ; l'autre = destinataire). 404 (ancien serveur) → liste vide |
| `GET` | `/friends/search?q=` | pseudo OU nom affiché ; renvoie aussi les personnes liées, avec `relation: none \| pending_sent \| pending_received \| friends` (absent → `none`) |
| `POST` | `/friends/request` | `{ addresseeId }` — **409** si une demande existe déjà (`message` en français) |
| `PATCH` | `/friends/:id` | `{ status }` (accepter / bloquer) |
| `DELETE` | `/friends/:id` | supprimer un ami, refuser une demande reçue, **annuler une demande envoyée** |

### Recommandations entre amis (`SharingService`)

| Méthode | Route | Note |
|---------|-------|------|
| `POST` | `/sharing/manga/:muId` | « Recommander à un ami » `{ friendIds, message? }` |
| `GET` | `/sharing/inbox` | « Recommandations reçues » ; dernière réponse gardée en mémoire (bandeau « Recommandé par » de la fiche, `getInboxCached`) |
| `POST` | `/sharing/inbox/mark-seen` | répond **201** (accepté) ; marque aussi lues les lignes `manga_share` du centre |
| `GET` | `/sharing/inbox/unseen-count` | repli du compteur |

« Suggérer un titre similaire » (`PUT /mangas/:muId/community-recommendations/:target`)
est un **vote public** sans destinataire ni notification — distinct de
l'envoi à un ami.

### Commentaires (`CommentsService`)

| Méthode | Route | Note |
|---------|-------|------|
| `DELETE` | `/mangas/comments/:id` | auteur seulement (403 sinon) — « Supprimer » n'est proposé que sur mes commentaires |
| `POST` | `/mangas/comments/:id/report` | répond **201** ; « Signaler » sur les commentaires des autres |

### Profil

`GET /user/information` n'est lu et mis en cache **que sur un 200** : un 429
ou un 500 ne remplace plus le profil par un utilisateur vide.

---

## DTOs Flutter

### `MangaQuickViewDto`
```dart
class MangaQuickViewDto {
  final String muId;
  final String title;
  final String? coverUrl;
  final double? score;
  final ReadingStatus? readingStatus;
  final int? readChaptersCount;
  final String? customLink;

  factory MangaQuickViewDto.fromJson(Map<String, dynamic> json) { ... }
}
```

### `MangaDetailsDto`
```dart
class MangaDetailsDto {
  final String muId;
  final String title;
  final String? description;
  final String? coverUrl;
  final double? score;
  final List<String> genres;
  final List<AuthorDto> authors;
  final List<SeasonChapterDto> chapters;
  final String? releaseStatus;
  final String? customLink;
  final ReadingStatus? readingStatus;
  final int? readChaptersCount;

  factory MangaDetailsDto.fromJson(Map<String, dynamic> json) { ... }
}
```

### `UserInformationDto`
```dart
class UserInformationDto {
  final String id;
  final String email;
  final String? name;
  final DateTime createdAt;

  factory UserInformationDto.fromJson(Map<String, dynamic> json) { ... }
}
```

### `ReadingStatus` (enum)
```dart
enum ReadingStatus {
  reading,
  completed,
  onHold,
  dropped,
  planToRead;

  String get apiValue => switch (this) {
    reading => 'reading',
    completed => 'completed',
    onHold => 'on_hold',
    dropped => 'dropped',
    planToRead => 'plan_to_read',
  };
}
```

---

## Gestion des erreurs dans HttpService

```dart
try {
  final data = await _httpService.getWithAuthTokens('/api/mangas/trending');
} on SocketException {
  // Mode offline → cache
} on InvalidTokenException {
  // RefreshToken expiré → déconnecter
} catch (e) {
  // Autre erreur → afficher message
}
```

HttpService gère :
- 401 → refresh auto → retry
- Timeout → SocketException
- 4xx/5xx → Exception avec message
- 429 (Throttle) → afficher rate-limit message à l'utilisateur

---

## Clés de cache offline

| Endpoint | Clé cache |
|----------|-----------|
| `GET /mangas/popular + trending + new` | `cached_homepage` |
| `GET /mangas/home/sections` (réponse complète, enveloppe `{cachedAt, data}`) | `cached_home_sections` (préfixe `cached_` → purgé à la déconnexion) |
| `GET /mangas/home/sections/:id` | — (pas de cache par page ; hors ligne, la page 1 retombe sur l'aperçu de `cached_home_sections`) |
| `GET /library` | `cached_library` |
| `GET /mangas/:muId` | `cached_manga_detail_<muId>` |
| `POST /mangas/search` (page 1) | `cached_search_<query>` |
| `GET /users/profile` | `cached_user_info` (TTL 7 jours) |
| `GET /notifications` (page 1) | `cached_notifications` |
| `GET /friends` | `cached_friends` (TTL 5 min, repli hors ligne) |
| `GET /user/stats/history` (page 1 seulement) | `cached_reading_history` |
| `GET /library/release-calendar` | `cached_release_calendar` |

---

## Évolution multi-clients

Le front Flutter cible Android (actuel), iOS et Web (à venir). L'API doit avoir le domaine web futur dans son `CORS_ORIGINS` whitelist (côté `API-mangaTracker/`). Coordonner les déploiements.
