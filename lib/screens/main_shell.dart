import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_scope.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Estrutura principal: BottomNavigationBar em portrait e NavigationRail em
/// landscape, alternando entre Início, Categorias, Favoritos e Definições.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  // GlobalKey: preserva o estado dos separadores quando a orientação muda
  // (a IndexedStack muda de posição na árvore entre portrait e landscape).
  final GlobalKey _stackKey = GlobalKey();

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final favCount = AppScope.of(context).favorites.length;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    final pages = <Widget>[
      HomeScreen(onNavigate: _goTo),
      const CategoriesScreen(),
      const FavoritesScreen(),
      const SettingsScreen(),
    ];

    Widget favIcon(IconData icon) => Badge(
          isLabelVisible: favCount > 0,
          label: Text('$favCount'),
          child: Icon(icon),
        );

    final body = IndexedStack(key: _stackKey, index: _index, children: pages);

    if (landscape) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _goTo,
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Icon(Icons.bolt_rounded,
                      color: Theme.of(context).colorScheme.primary, size: 32, semanticLabel: s.appName),
                ),
                destinations: [
                  NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: Text(s.navHome)),
                  NavigationRailDestination(
                      icon: const Icon(Icons.grid_view_outlined),
                      selectedIcon: const Icon(Icons.grid_view_rounded),
                      label: Text(s.navCategories)),
                  NavigationRailDestination(
                      icon: favIcon(Icons.favorite_border),
                      selectedIcon: favIcon(Icons.favorite),
                      label: Text(s.navFavorites)),
                  NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings),
                      label: Text(s.navSettings)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _goTo,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home), label: s.navHome),
          BottomNavigationBarItem(
              icon: const Icon(Icons.grid_view_outlined),
              activeIcon: const Icon(Icons.grid_view_rounded),
              label: s.navCategories),
          BottomNavigationBarItem(
              icon: favIcon(Icons.favorite_border), activeIcon: favIcon(Icons.favorite), label: s.navFavorites),
          BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: s.navSettings),
        ],
      ),
    );
  }
}
