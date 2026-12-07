import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_component_themes.dart';
import 'app_typography.dart';

class AppTheme {
  /// Couleurs « conteneur » (blocs tonals, pastilles, boutons tonals)
  /// calculées par Material 3 à partir du rouge de la marque.
  ///
  /// Sans elles, `ColorScheme.light/dark` retombait sur la couleur pleine :
  /// `primaryContainer` = rouge vif, `secondaryContainer` = rouge vif… Les
  /// blocs « tonals » du design system devenaient rouges, souvent avec du
  /// texte noir (retour utilisateur : « c'est du rouge avec du texte
  /// noir »). Les surfaces, elles, restent celles de l'application.
  static ColorScheme _withTonalContainers(ColorScheme base) {
    final tones = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: base.brightness,
    );
    return base.copyWith(
      primaryContainer: tones.primaryContainer,
      onPrimaryContainer: tones.onPrimaryContainer,
      secondaryContainer: tones.secondaryContainer,
      onSecondaryContainer: tones.onSecondaryContainer,
      tertiaryContainer: tones.tertiaryContainer,
      onTertiaryContainer: tones.onTertiaryContainer,
      errorContainer: tones.errorContainer,
      onErrorContainer: tones.onErrorContainer,
    );
  }

  /// Thème complet : typographie ([AppTypography]) et composants
  /// ([AppComponentThemes]) dérivés du même `ColorScheme`.
  static ThemeData _build(ColorScheme scheme, Color scaffold) {
    final textTheme = AppTypography.textTheme(scheme);
    return AppComponentThemes.apply(
      ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scaffold,
        textTheme: textTheme,
        // Les icônes « outlined » ont un trait fin : un gris trop clair les
        // efface. onSurfaceVariant = texte secondaire du design system.
        iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      ),
      scheme,
      textTheme,
    );
  }

  // **Refactor 2026-05-18** : `secondary` était `accent` (orange #FF9800)
  // → Material 3 utilise `secondary` pour de nombreux composants natifs
  // (bordures SegmentedButton, OutlinedButton, ChipThemeData side…). On
  // utilise `primary` (rouge) comme secondaire ; les rares usages volontaires
  // d'orange passent par `AppColors.warning`.
  //
  // **Refonte 2026-12 (aniverse)** : surfaces empilées (`surfaceContainer*`
  // n'étaient pas renseignées : toutes valaient `surface`, les cartes ne se
  // détachaient pas du fond), texte secondaire `onSurfaceVariant` et
  // bordures fines `outlineVariant` du design system V1.

  // Thème clair
  static final ThemeData light = _build(
    _withTonalContainers(
      const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primary,
        surface: AppColors.background,
        onSurface: AppColors.dsTextLight,
        onSurfaceVariant: AppColors.dsText2Light,
        surfaceContainerLowest: AppColors.background,
        surfaceContainerLow: AppColors.lightContainerLow,
        surfaceContainer: AppColors.lightContainer,
        surfaceContainerHigh: AppColors.lightContainerHigh,
        surfaceContainerHighest: AppColors.lightContainerHighest,
        outline: AppColors.dsText3Light,
        outlineVariant: AppColors.dsHairlineLight,
        shadow: Colors.black,
      ),
    ),
    AppColors.background,
  );

  // Thème sombre
  static final ThemeData dark = _build(
    _withTonalContainers(
      const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimaryText,
        secondary: AppColors.primary,
        surface: AppColors.darkSurface,
        onSurface: Colors.white,
        onSurfaceVariant: AppColors.dsText2Dark,
        surfaceContainerLowest: AppColors.darkContainerLowest,
        surfaceContainerLow: AppColors.darkContainerLow,
        surfaceContainer: AppColors.darkContainer,
        surfaceContainerHigh: AppColors.darkContainerHigh,
        surfaceContainerHighest: AppColors.darkContainerHighest,
        outline: AppColors.dsText3Dark,
        outlineVariant: AppColors.dsHairlineDark,
        shadow: Colors.black,
      ),
    ),
    AppColors.darkBackground,
  );
}
