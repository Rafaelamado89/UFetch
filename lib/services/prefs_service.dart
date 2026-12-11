import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Preferências locais: idioma da app, idioma das notícias,
/// categorias escondidas e identificador do dispositivo.
class PrefsService {
  static const _appLanguageKey = 'app_language';
  static const _newsLanguageKey = 'news_language';
  static const _hiddenCategoriesKey = 'hidden_categories';
  static const _deviceIdKey = 'device_id';

  // Idioma da aplicação (null = idioma do dispositivo)
  Future<String?> loadAppLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_appLanguageKey);
  }

  Future<void> saveAppLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appLanguageKey, code);
  }

  // Idioma das notícias
  Future<String> loadNewsLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_newsLanguageKey) ?? 'pt';
  }

  Future<void> saveNewsLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_newsLanguageKey, code);
  }

  // Categorias escondidas pelo utilizador
  Future<List<String>> loadHiddenCategories() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_hiddenCategoriesKey) ?? [];
  }

  Future<void> saveHiddenCategories(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_hiddenCategoriesKey, ids);
  }

  /// Identificador criado na primeira execução. Separa os favoritos
  /// de cada instalação no Firestore (a app não tem login).
  Future<String> loadDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null) {
      id = '${DateTime.now().microsecondsSinceEpoch}'
          '${Random().nextInt(1 << 32)}';
      await prefs.setString(_deviceIdKey, id);
    }
    return id;
  }
}
