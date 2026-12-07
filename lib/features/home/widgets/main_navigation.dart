import 'package:flutter/material.dart';
import 'package:mangatracker/core/theme/app_breakpoints.dart';

/// Une destination des onglets principaux : icône au repos (outlined),
/// icône sélectionnée (pleine), libellé traduit.
class MainDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Enveloppe facultative de l'icône (pastille de compteur).
  final Widget Function(Widget icon)? decorate;

  const MainDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.decorate,
  });

  Widget _icon(IconData data) {
    final widget = Icon(data);
    return decorate == null ? widget : decorate!(widget);
  }
}

/// Navigation des onglets principaux, adaptée à la largeur (refonte
/// « aniverse », 2026-12) :
/// - téléphone et tablette portrait : barre du bas Material 3 à indicateur
///   pilule ([MainNavigationBar]) ;
/// - à partir de [AppBreakpoints.desktop] (tablette paysage, web) : rail
///   latéral ([MainNavigationRail]) — une barre du bas de 1 200 dp de large
///   éloigne les onglets du contenu.
///
/// Styles portés par le thème (`navigationBarTheme`, `navigationRailTheme`).
class MainNavigation {
  MainNavigation._();

  /// Le rail latéral remplace-t-il la barre du bas à cette largeur ?
  static bool useRail(double width) => width >= AppBreakpoints.desktop;
}

class MainNavigationBar extends StatelessWidget {
  final List<MainDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const MainNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      destinations: [
        for (final d in destinations)
          NavigationDestination(
            icon: d._icon(d.icon),
            selectedIcon: d._icon(d.selectedIcon),
            label: d.label,
            tooltip: d.label,
          ),
      ],
    );
  }
}

class MainNavigationRail extends StatelessWidget {
  final List<MainDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const MainNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // SafeArea : sous une encoche en paysage, le rail reste visible.
    return SafeArea(
      right: false,
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        groupAlignment: -0.85,
        destinations: [
          for (final d in destinations)
            NavigationRailDestination(
              icon: d._icon(d.icon),
              selectedIcon: d._icon(d.selectedIcon),
              label: Text(
                d.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
