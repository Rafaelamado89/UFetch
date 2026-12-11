import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';
import '../models/news_category.dart';

/// Persistência local com SharedPreferences:
///  - favoritos (lista JSON de artigos completos, para funcionar offline)
///  - lista de categorias (ordem + visibilidade)
///  - preferência de idioma da interface e idioma das notícias
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kFavorites = 'favorites_v1';
  static const _kCategories = 'categories_v1';
  static const _kUiLanguage = 'ui_language';
  static const _kNewsLanguage = 'news_language';

  // ---------- Favoritos ----------
  List<Article> loadFavorites() {
    final raw = _prefs.getString(_kFavorites);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Article.fromJson)
          .where((a) => a.id.isNotEmpty)
          .toList();
    } catch (_) {
      // Dados corrompidos: não deixar a app falhar no arranque.
      return [];
    }
  }

  Future<void> saveFavorites(List<Article> favorites) =>
      _prefs.setString(_kFavorites, jsonEncode(favorites.map((a) => a.toJson()).toList()));

  // ---------- Categorias ----------
  List<NewsCategory> loadCategories() {
    final raw = _prefs.getString(_kCategories);
    if (raw == null) return List.of(NewsCategory.defaults);
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(NewsCategory.fromJson)
          .where((c) => c.id.isNotEmpty)
          .toList();
      return list.isEmpty ? List.of(NewsCategory.defaults) : list;
    } catch (_) {
      return List.of(NewsCategory.defaults);
    }
  }

  Future<void> saveCategories(List<NewsCategory> categories) =>
      _prefs.setString(_kCategories, jsonEncode(categories.map((c) => c.toJson()).toList()));

  // ---------- Idiomas ----------
  /// null = seguir o idioma do dispositivo.
  String? loadUiLanguage() => _prefs.getString(_kUiLanguage);

  Future<void> saveUiLanguage(String? code) =>
      code == null ? _prefs.remove(_kUiLanguage) : _prefs.setString(_kUiLanguage, code);

  /// null = ainda não definido (usa o idioma da interface).
  String? loadNewsLanguage() => _prefs.getString(_kNewsLanguage);

  Future<void> saveNewsLanguage(String code) => _prefs.setString(_kNewsLanguage, code);
}
