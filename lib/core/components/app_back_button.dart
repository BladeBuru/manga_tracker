import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mangatracker/core/router/auth_redirect.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Bouton de tête d'`AppBar` : **toujours une flèche retour**.
///
/// - Une page est en dessous : retour standard (`maybePop`, qui respecte
///   les `PopScope` de la page) — ou [onBack] s'il est fourni.
/// - Rien en dessous (lien direct, F5, bouton « avance » du navigateur) :
///   la flèche mène au parent logique [fallback] (par défaut l'accueil).
///
/// Avant (2026-12), la page sans rien en dessous montrait une maison : on
/// ne la reconnaissait pas comme « retour », et sans bouton du tout
/// l'utilisateur restait coincé.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onBack;
  final String fallback;
  final Color? color;

  /// Taille d'icône (par défaut celle de l'`AppBar`).
  final double? iconSize;

  const AppBackButton({
    super.key,
    this.onBack,
    this.fallback = homeLocation,
    this.color,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final style =
        iconSize == null ? null : IconButton.styleFrom(iconSize: iconSize);
    if (canPop) return BackButton(onPressed: onBack, color: color, style: style);
    final l10n = AppLocalizations.of(context);
    return IconButton(
      style: style,
      color: color,
      icon: const BackButtonIcon(),
      tooltip: l10n?.back ?? MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => GoRouter.of(context).go(fallback),
    );
  }
}
