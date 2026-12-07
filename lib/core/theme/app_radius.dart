import 'package:flutter/material.dart';

/// Rayon de bordure utilisé dans l'ensemble de l'application
class AppRadius {
  AppRadius._();

  static const double xs = 4.0;
  static const double sm = 6.0;
  static const double md = 8.0;
  static const double lg = 10.0;
  static const double xl = 12.0;
  static const double xxl = 15.0;
  static const double xxxl = 16.0;
  static const double huge = 18.0;
  static const double jumbo = 20.0;

  /// Forme totalement arrondie (pastille ronde, pill, barre de
  /// progression). Remplace les `BorderRadius.circular(999)` en dur.
  static const double full = 999.0;

  // ─── Rayons sémantiques (refonte « aniverse », 2026-12) ───

  /// Jaquette manga (`rounded-xl` d'aniverse : 14 px).
  static const double cover = 14.0;

  /// Carte de contenu, tuile de liste, champ de saisie.
  static const double card = xxxl;

  /// Fenêtres et feuilles du bas.
  static const double sheet = 24.0;

  static final BorderRadius circularCover = BorderRadius.circular(cover);
  static final BorderRadius circularCard = BorderRadius.circular(card);

  static final BorderRadius circularXs = BorderRadius.circular(xs);
  static final BorderRadius circularSm = BorderRadius.circular(sm);
  static final BorderRadius circularMd = BorderRadius.circular(md);
  static final BorderRadius circularLg = BorderRadius.circular(lg);
  static final BorderRadius circularXl = BorderRadius.circular(xl);
  static final BorderRadius circularXxl = BorderRadius.circular(xxl);
  static final BorderRadius circularXxxl = BorderRadius.circular(xxxl);
  static final BorderRadius circularHuge = BorderRadius.circular(huge);
  static final BorderRadius circularJumbo = BorderRadius.circular(jumbo);
  static final BorderRadius circularFull = BorderRadius.circular(full);

  static BorderRadius circular(double radius) => BorderRadius.circular(radius);
}
