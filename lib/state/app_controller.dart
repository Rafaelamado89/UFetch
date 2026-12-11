import 'package:flutter/material.dart';

import '../models/article.dart';
import '../models/news_category.dart';
import '../repositories/local_storage.dart';
import '../services/news_service.dart';

/// Estado global da aplicação (idioma, categorias e favoritos).
/// Os ecrãs reagem às alterações através de [AppScope].
class AppController extends ChangeNotifier {
  AppController({required this.storage, required this.newsService});

  final LocalStorage storage;
  final NewsService newsService;

  String? _uiLanguage;
  String? _newsLanguage;
  List<NewsCategory> _categories = [];
  List<Article> _favorites = [];

  void load() {
    _uiLanguage = storage.loadUiLanguage();
    _newsLanguage = storage.loadNewsLanguage();
    _categories = storage.loadCategories();
    _favorites = storage.loadFavorites();
  }

  // ---------- Idioma ----------
  /// Locale escolhido manualmente (null = idioma do dispositivo).
  Locale? get locale => _uiLanguage == null ? null : Locale(_uiLanguage!);
  String? get uiLanguage => _uiLanguage;

  Future<void> setUiLanguage(String? code) async {
    _uiLanguage = code;
    notifyListeners();
    await storage.saveUiLanguage(code);
  }

  /// Idioma das notícias: preferência guardada, ou o idioma da interface.
  String newsLanguageFor(Locale uiLocale) => _newsLanguage ?? uiLocale.languageCode;

  Future<void> setNewsLanguage(String code) async {
    _newsLanguage = code;
    notifyListeners();
    await storage.saveNewsLanguage(code);
  }

  // ---------- Categorias ----------
  List<NewsCategory> get categories => List.unmodifiable(_categories);
  List<NewsCategory> get visibleCategories => _categories.where((c) => c.visible).toList();

  Future<bool> setCategoryVisible(String id, bool visible) async {
    // Manter sempre pelo menos uma categoria visível.
    if (!visible && visibleCategories.length <= 1) return false;
    _categories = [
      for (final c in _categories) c.id == id ? c.copyWith(visible: visible) : c,
    ];
    notifyListeners();
    await storage.saveCategories(_categories);
    return true;
  }

  Future<void> reorderCategory(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _categories.removeAt(oldIndex);
    _categories.insert(newIndex, item);
    notifyListeners();
    await storage.saveCategories(_categories);
  }

  Future<void> resetCategories() async {
    _categories = List.of(NewsCategory.defaults);
    notifyListeners();
    await storage.saveCategories(_categories);
  }

  // ---------- Favoritos ----------
  List<Article> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(Article article) => _favorites.any((a) => a.id == article.id);

  /// Devolve true se ficou nos favoritos, false se foi removido.
  Future<bool> toggleFavorite(Article article) async {
    final added = !isFavorite(article);
    if (added) {
      _favorites.insert(0, article);
    } else {
      _favorites.removeWhere((a) => a.id == article.id);
    }
    notifyListeners();
    await storage.saveFavorites(_favorites);
    return added;
  }

  Future<void> restoreFavorite(Article article, int index) async {
    if (isFavorite(article)) return;
    _favorites.insert(index < 0 ? 0 : (index > _favorites.length ? _favorites.length : index), article);
    notifyListeners();
    await storage.saveFavorites(_favorites);
  }

  Future<void> clearFavorites() async {
    _favorites = [];
    notifyListeners();
    await storage.saveFavorites(_favorites);
  }
}
