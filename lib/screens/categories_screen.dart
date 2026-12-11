import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../models/news_category.dart';
import '../services/prefs_service.dart';
import 'news_list_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _prefs = PrefsService();
  List<NewsCategory> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final hidden = await _prefs.loadHiddenCategories();
    if (!mounted) return;
    setState(() {
      _categories = NewsCategory.all
          .where((category) => !hidden.contains(category.id))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(title: Text(strings.navCategories)),
      body: _categories.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(strings.noCategories, textAlign: TextAlign.center),
              ),
            )
          : GridView.count(
              padding: const EdgeInsets.all(12),
              crossAxisCount: isLandscape ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                for (final category in _categories)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewsListScreen(category: category),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(category.icon, size: 36),
                          const SizedBox(height: 8),
                          Text(category.label(strings)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
