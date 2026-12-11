import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../models/news_category.dart';
import '../services/prefs_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onLanguageChanged});

  final ValueChanged<String> onLanguageChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _prefs = PrefsService();
  String _newsLanguage = 'pt';
  List<String> _hiddenCategories = [];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final newsLanguage = await _prefs.loadNewsLanguage();
    final hidden = await _prefs.loadHiddenCategories();
    if (!mounted) return;
    setState(() {
      _newsLanguage = newsLanguage;
      _hiddenCategories = List.of(hidden);
    });
  }

  Future<void> _changeNewsLanguage(String code) async {
    setState(() => _newsLanguage = code);
    await _prefs.saveNewsLanguage(code);
  }

  Future<void> _toggleCategory(String id, bool visible) async {
    setState(() {
      if (visible) {
        _hiddenCategories.remove(id);
      } else {
        _hiddenCategories.add(id);
      }
    });
    await _prefs.saveHiddenCategories(_hiddenCategories);
  }

  Widget _languageSelector(
    AppStrings strings,
    String selected,
    ValueChanged<String> onChanged,
  ) =>
      SegmentedButton<String>(
        segments: [
          for (final code in ['pt', 'en'])
            ButtonSegment(value: code, label: Text(strings.languageName(code))),
        ],
        selected: {selected},
        onSelectionChanged: (values) => onChanged(values.first),
      );

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final appLanguage = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(strings.navSettings)),
      body: ListView(
        children: [
          _sectionTitle(strings.appLanguage),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _languageSelector(
                strings, appLanguage, widget.onLanguageChanged),
          ),
          _sectionTitle(strings.newsLanguage),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _languageSelector(
                strings, _newsLanguage, _changeNewsLanguage),
          ),
          _sectionTitle(strings.visibleCategories),
          for (final category in NewsCategory.all)
            SwitchListTile(
              secondary: Icon(category.icon),
              title: Text(category.label(strings)),
              value: !_hiddenCategories.contains(category.id),
              onChanged: (visible) => _toggleCategory(category.id, visible),
            ),
        ],
      ),
    );
  }
}
