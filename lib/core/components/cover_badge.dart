import 'package:flutter/material.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';

/// Petite pastille posee sur une cover (type d'oeuvre, appartenance a la
/// bibliotheque…). A placer dans un `Stack` au-dessus de l'image.
///
/// Deux variantes, un seul composant — pour ne pas multiplier les motifs de
/// pastille dans l'application :
/// - [CoverBadge] : texte court, pilule sombre translucide, haut gauche ;
/// - [CoverBadge.icon] : icone Material seule, fond `primary`, haut droit.
///   Reservee aux informations binaires ou le texte serait de trop sur une
///   vignette de 120 px. L'information n'est jamais portee par la seule
///   couleur : la forme (icone) la porte aussi, et [semanticsLabel] l'annonce
///   aux lecteurs d'ecran.
class CoverBadge extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final String? semanticsLabel;
  final AlignmentGeometry alignment;

  const CoverBadge({
    super.key,
    required String this.label,
    this.alignment = Alignment.topLeft,
  })  : icon = null,
        semanticsLabel = null;

  const CoverBadge.icon({
    super.key,
    required IconData this.icon,
    required String this.semanticsLabel,
    this.alignment = Alignment.topRight,
  }) : label = null;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isIcon = icon != null;
    // Langage aniverse (2026-12) : pilule sombre translucide à bordure fine,
    // lisible sur n'importe quelle jaquette, en clair comme en sombre (une
    // jaquette est une image : son fond ne suit pas le thème).
    final Widget pill = DecoratedBox(
      decoration: BoxDecoration(
        color: isIcon ? scheme.primary : AppColors.coverScrim,
        borderRadius: AppRadius.circularFull,
        border: Border.all(color: AppColors.onCoverHairline),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isIcon ? AppSpacing.xs : AppSpacing.s,
          vertical: AppSpacing.xs - 1,
        ),
        child: isIcon
            ? Icon(icon, size: AppSpacing.m - 2, color: scheme.onPrimary)
            : Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.onCover,
                    ),
              ),
      ),
    );

    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s - 2),
        // Le texte se lit tout seul ; l'icone, elle, n'a de sens que si un
        // lecteur d'ecran peut l'annoncer.
        child: semanticsLabel == null
            ? pill
            : Semantics(label: semanticsLabel, child: pill),
      ),
    );
  }
}
