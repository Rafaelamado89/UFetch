import 'package:flutter/material.dart';

import '../app_strings.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLanguageChanged});

  final ValueChanged<String> onLanguageChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Widget _otherPage() => switch (_index) {
        1 => const CategoriesScreen(),
        2 => const FavoritesScreen(),
        _ => SettingsScreen(onLanguageChanged: widget.onLanguageChanged),
      };

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      // O Início fica sempre em memória (não repete o pedido à API).
      // Os outros separadores são recriados ao abrir, para lerem os dados
      // guardados mais recentes (favoritos, categorias).
      body: IndexedStack(
        index: _index == 0 ? 0 : 1,
        children: [
          const HomeScreen(),
          _index == 0 ? const SizedBox.shrink() : _otherPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (index) => setState(() => _index = index),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home), label: strings.navHome),
          BottomNavigationBarItem(
              icon: const Icon(Icons.category), label: strings.navCategories),
          BottomNavigationBarItem(
              icon: const Icon(Icons.favorite), label: strings.navFavorites),
          BottomNavigationBarItem(
              icon: const Icon(Icons.settings), label: strings.navSettings),
        ],
      ),
    );
  }
}
