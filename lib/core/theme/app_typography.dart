import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typographie de l'application (refonte « aniverse », 2026-12).
///
/// Deux familles, chacune avec un rôle unique — comme aniverse.fr, qui
/// compose ses titres dans une linéale condensée et son texte courant dans
/// une linéale neutre :
///
/// - **Freeman** (affichage) : `display*`, `headline*` et `titleLarge` —
///   titres de page, en-têtes de section (« Tendances »), titres de fenêtre ;
/// - **Manrope** (texte) : tout le reste — titres de carte (`titleSmall`),
///   corps, libellés, pastilles.
///
/// ## Pourquoi ce fichier (cause du « petit problème de police »)
///
/// L'ancien thème faisait `GoogleFonts.manropeTextTheme().copyWith(
/// titleSmall: TextStyle(...), bodySmall: TextStyle(...))`. `copyWith` sur un
/// `TextTheme` **remplace** le style entier : ces deux styles perdaient
/// Manrope, puis `ThemeData` les complétait avec la typographie par défaut
/// de la plateforme (Roboto sur Android, police système sur le web). Or
/// `titleSmall` est le titre des cartes manga et `bodySmall` leur ligne
/// année / note : les cartes étaient dans une autre police que le reste de
/// l'écran, et `bodySmall` tombait à 10 px.
///
/// Ici, chaque style part du style Google Fonts de sa famille et ne fait
/// que `copyWith` : la famille ne peut plus se perdre. Verrouillé par
/// `test/core/theme/app_typography_test.dart`.
class AppTypography {
  AppTypography._();

  /// Famille du texte courant.
  static String get textFamily => GoogleFonts.manrope().fontFamily!;

  /// Famille des titres d'affichage.
  static String get displayFamily => GoogleFonts.freeman().fontFamily!;

  /// Échelle complète, couleurs dérivées de [scheme].
  ///
  /// Tailles en dp **avant** le facteur de texte de l'utilisateur : rien ici
  /// ne bloque `MediaQuery.textScaler`.
  static TextTheme textTheme(ColorScheme scheme) {
    TextStyle text(
      double size,
      FontWeight weight,
      double height, [
      double letterSpacing = 0,
    ]) => GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: scheme.onSurface,
    );
    // Freeman n'existe qu'en une graisse : on ne lui demande rien d'autre,
    // sinon le moteur fabriquerait un gras artificiel.
    TextStyle display(double size, double height) => GoogleFonts.freeman(
      fontSize: size,
      fontWeight: FontWeight.w400,
      height: height,
      letterSpacing: 0.2,
      color: scheme.onSurface,
    );

    return TextTheme(
      displayLarge: display(48, 1.1),
      displayMedium: display(40, 1.1),
      displaySmall: display(32, 1.15),
      headlineLarge: display(30, 1.15),
      headlineMedium: display(26, 1.2),
      headlineSmall: display(23, 1.2),
      titleLarge: display(21, 1.25),
      titleMedium: text(16, FontWeight.w700, 1.3),
      titleSmall: text(14, FontWeight.w700, 1.3),
      bodyLarge: text(16, FontWeight.w400, 1.5),
      bodyMedium: text(14, FontWeight.w400, 1.45),
      bodySmall: text(
        12,
        FontWeight.w500,
        1.4,
      ).copyWith(color: scheme.onSurfaceVariant),
      labelLarge: text(14, FontWeight.w600, 1.3),
      labelMedium: text(12, FontWeight.w600, 1.3, 0.1),
      labelSmall: text(11, FontWeight.w600, 1.3, 0.2),
    );
  }

  /// Chiffres alignés (compteurs, dates, « 12 / 140 ») dans la famille du
  /// texte. Remplace l'ancienne `fontFamily: 'JetBrainsMono'`, jamais
  /// déclarée : ces textes retombaient en silence sur la police système.
  static TextStyle tabular(TextStyle? style) => (style ?? const TextStyle())
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
