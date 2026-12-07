# Documentation : Design System — Manga Tracker Flutter

## Refonte « aniverse » (2026-12) — à lire en premier

Langage visuel inspiré d'aniverse.fr (relevé au navigateur : styles calculés,
desktop + 375 px), **couleur d'accentuation inchangée** (`AppColors.primary`).
Tout passe par le thème et les composants partagés : un écran n'a rien à
restyler.

| Sujet | Règle |
|-------|-------|
| Typographie | `AppTypography` (`core/theme/app_typography.dart`) : **Freeman** (affichage) pour `display*`, `headline*`, `titleLarge` (titres de page, en-têtes de section, barres, fenêtres) ; **Manrope** pour tout le reste. `titleSmall` 14/w700 = titre de carte ; `bodySmall` 12 ; `labelSmall` 11. ❌ Jamais `TextTheme.copyWith(x: TextStyle(...))` (perd la famille) ni `fontFamily:` en dur ; chiffres alignés : `AppTypography.tabular(style)`. Test : `test/core/theme/app_typography_test.dart`. |
| Surfaces | `surface` < `surfaceContainerLow` (cartes) < `surfaceContainer` (fenêtres) < `High` (pastilles, champs) < `Highest`. Bordures fines `outlineVariant`, **pas d'ombre**. Sombre presque noir (`AppColors.darkBackground`). |
| Jaquettes | `MangaCard` : ratio **2:3** (`MangaCard.coverAspect`), coins `AppRadius.cover` (14), fine bordure, pastilles en pilule sombre (`CoverBadge`, `AppColors.coverScrim` / `onCover`), progression bibliothèque posée en bas de jaquette (dégradé + compteur + barre de 3 dp). Titre sous la jaquette (2 lignes), une ligne d'infos discrète (`MangaCardMeta`). Survol : zoom ; appui : `PressScale` (0,97). |
| Formes | Boutons, pastilles, indicateurs de navigation : pilule (`StadiumBorder`). Cartes `AppRadius.card` (16), champs `xl` (12), fenêtres/feuilles `AppRadius.sheet` (24). |
| Composants thémés | `AppComponentThemes` : AppBar plate (titre Freeman), Card, Chip, Filled/Outlined/Text/Elevated, NavigationBar/Rail (indicateur pilule `primary` 14 %), Dialog, BottomSheet, SnackBar flottant, Input rempli, Divider, ListTile, TabBar. |
| Navigation | `MainNavigationBar` (barre du bas M3) ; `MainNavigationRail` à partir de `AppBreakpoints.desktop` (800 dp). |
| Responsive | `AppBreakpoints` : colonnes de covers = largeur utile ÷ largeur mini de cover (100 / 120 / 128 dp), 2..8, 4 max sur téléphone → 320 dp : 2 ; 360-412 : 3 ; 600 : 4 ; 768 : 5 ; 1024 : 6 ; ≥ 1100 : 7. Carrousels : `carouselCardWidth` (≈ 2,6 cartes sur téléphone, 140/152/168 au-delà). Contenu borné à 1100 dp. |

### Cause du « petit problème de police » (corrigée)

`GoogleFonts.manropeTextTheme().copyWith(titleSmall: TextStyle(...),
bodySmall: TextStyle(fontSize: 10, ...))` remplaçait ces deux styles
entiers : sans famille, `ThemeData` les complétait avec la typographie de la
plateforme (Roboto sur Android, police système sur le web). Or `titleSmall`
est le titre des cartes manga et `bodySmall` leur ligne d'infos : les cartes
étaient dans une autre police que le reste, à 9-10 px (tailles réécrites en
dur dans la carte). S'y ajoutaient `fontFamily: 'JetBrainsMono'` (8 fichiers,
police jamais déclarée → repli silencieux) et Poppins (détail du titre).

**Reste à faire** : embarquer les fichiers de police (Manrope, Freeman) dans
`assets/google_fonts/` pour qu'ils s'affichent dès le premier lancement hors
ligne (aujourd'hui téléchargés au premier affichage puis mis en cache).

## Tokens

Localisation : `lib/core/theme/`

### `AppColors` ([core/theme/app_colors.dart](../../lib/core/theme/app_colors.dart))

Palette principale :

| Token | Valeur | Usage |
|-------|--------|-------|
| `AppColors.primary` | `Color(0xFFD32F2F)` | Couleur principale (rouge manga) — couleur d'accentuation, inchangée |
| `AppColors.accent` | `Color(0xFFFF9800)` | Accent / actions secondaires |
| `AppColors.success` | (vert) | États success |
| `AppColors.error` | (rouge erreur) | États error |
| `AppColors.warning` | (orange) | États warning, banner offline |
| `AppColors.info` | (bleu) | Infos neutres |

**Préférer** `Theme.of(context).colorScheme.*` quand disponible (Material 3 expose primary, secondary, error, surface, onSurface...).

### `AppRadius` ([core/theme/app_radius.dart](../../lib/core/theme/app_radius.dart))

| Token | Valeur (dp) | Usage typique |
|-------|------------|---------------|
| `AppRadius.xs` | 4 | Très petits éléments (chips) |
| `AppRadius.s` | 8 | Boutons, tags |
| `AppRadius.m` | 12 | Cards |
| `AppRadius.card` | (selon impl) | Cards manga |
| `AppRadius.l` | 16 | Containers |
| `AppRadius.jumbo` | 20 | Modaux, dialogs |

Constantes `BorderRadius` pré-fabriquées : `AppRadius.allMedium`, etc.

### `AppTextStyle` ([core/theme/app_text_styles.dart](../../lib/core/theme/app_text_styles.dart))

Styles de texte (titres, corps, captions). **Préférer `Theme.of(context).textTheme.*`** dans les widgets.

### `AppSurfaces` ([core/theme/app_surfaces.dart](../../lib/core/theme/app_surfaces.dart)) — 2026-10

Surfaces sobres et translucides des composants récents (centre de
notifications, cloche, bandeau « Recommandé par », résultats de recherche
d'amis), inspirées d'aniverse.fr et dérivées du `ColorScheme` :
`muted(scheme)` (surfaceContainerHigh à 90 %), `hairline(scheme)` (onSurface
à 10 %), `unreadTint(scheme)`, `iconButtonSize` = 40, `panelMaxWidth` = 480
au-delà de `panelBreakpoint` = 768. Pour les nouveaux composants ; ne pas
restyler l'existant avec.

### 🆕 `AppSpacing` (À CRÉER)

À créer dans `lib/core/theme/app_spacing.dart` :

```dart
class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double jumbo = 48;
}
```

Aujourd'hui les paddings sont hardcodés (`EdgeInsets.all(16)`). Migration progressive vers `AppSpacing.m`.

---

## Thème

### `AppTheme` ([core/theme/app_theme.dart](../../lib/core/theme/app_theme.dart))

- `useMaterial3: true`
- Light theme actif
- Dark theme préparé (commenté, à activer en v0.4)
- Couleurs dérivées de `AppColors.primary`

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ),
  // ...
)
```

---

## Composants réutilisables

Localisation : `lib/core/components/`

| Composant | Fichier | Usage |
|-----------|---------|-------|
| `AuthButton` | `auth_button.dart` | Bouton auth (login, register, biometric) — variants login/biometric |
| `FilterButton` | `filter_button.dart` | Bouton filtre activable (toggle) |
| `SearchBar` | `search_bar.dart` | Barre de recherche avec icône |
| `PasswordFields` | `password_fields.dart` | Champs mot de passe avec toggle visibility + validation |
| `LanguageSelectorButton` | `language_selector_button.dart` | Sélecteur de langue (modal) |
| `ChangelogDialog` | `changelog_dialog.dart` | Dialog affichant le changelog |
| `WelcomeHeader` | `welcome_header.dart` | En-tête de bienvenue (page accueil) |
| `IntputTextfield` | `intput_textfield.dart` | Champ texte stylisé (note: typo dans le nom) |

### Règles communes

Tous les composants `core/components/` :
- ✅ `const` constructor
- ✅ Paramètres typés explicitement
- ✅ Tokens du thème (jamais de hardcode)
- ✅ Texte affiché passé en paramètre (i18n côté parent) ou via `context.l10n`
- ✅ Accessibilité : `Semantics`, `tooltip`
- ✅ Responsive : `LayoutBuilder` quand pertinent

### Promotion d'un composant

Parcours de maturité :
1. `_NomWidget` privé dans la view → premier usage
2. `lib/features/X/widgets/<nom>.dart` → réutilisé dans la feature
3. `lib/core/components/<nom>.dart` → réutilisé entre features

Voir skill `/add-component`.

---

## Composants à créer (évolution)

| Composant | Raison | Priorité |
|-----------|--------|----------|
| `OfflineBanner` | Centraliser l'affichage du mode offline | Haute |
| `MangaCard` | Carte manga unifiée (image + titre + score) | Haute |
| `MangaRow` | Ligne dans une liste | Haute |
| `MangaGenreChip` | Chip Material 3 avec wrap | Moyenne |
| `LoadingSkeleton` | Skeleton screen générique paramétrable | Moyenne |
| `EmptyState` | État vide avec illustration + action | Moyenne |
| `ErrorState` | État d'erreur avec retry | Moyenne |
| `AdaptiveButton` | Wrapper Cupertino/Material pour iOS adaptive | Basse (après iOS) |

Documenter dans `progress.md` quand créés.

---

## Règles d'usage

### Couleurs

```dart
// ✅
color: Theme.of(context).colorScheme.primary
color: Theme.of(context).colorScheme.surface
color: AppColors.warning  // pour le banner offline

// ❌
color: Colors.blue
color: const Color(0xFF1234)
```

### Espacements

```dart
// ✅ aujourd'hui (en attendant AppSpacing)
padding: const EdgeInsets.all(16)
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)

// ✅ après création de AppSpacing
padding: const EdgeInsets.all(AppSpacing.m)
padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s)
```

### Rayons

```dart
// ✅
borderRadius: BorderRadius.circular(AppRadius.card)

// ❌
borderRadius: BorderRadius.circular(12)
```

### Textes

```dart
// ✅
style: Theme.of(context).textTheme.titleMedium
style: Theme.of(context).textTheme.bodySmall

// ❌
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)
```
