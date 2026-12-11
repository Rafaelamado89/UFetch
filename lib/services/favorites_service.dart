import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/article.dart';
import 'prefs_service.dart';

/// Favoritos guardados no Firestore:
/// users/{deviceId}/favorites/{artigo}
class FavoritesService {
  final _prefs = PrefsService();

  Future<CollectionReference<Map<String, dynamic>>> _collection() async {
    final userId = await _prefs.loadDeviceId();
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites');
  }

  // O id da GNews pode ser um URL (com "/"), que não é válido como id
  // de documento; por isso é convertido para base64.
  static String _docId(Article article) =>
      base64Url.encode(utf8.encode(article.id));

  /// Ler (get)
  Future<List<Article>> loadFavorites() async {
    final collection = await _collection();
    final snapshot =
        await collection.orderBy('savedAt', descending: true).get();

    return snapshot.docs
        .map((doc) => Article.fromJson(doc.data()))
        .toList(growable: false);
  }

  Future<bool> isFavorite(Article article) async {
    final collection = await _collection();
    final doc = await collection.doc(_docId(article)).get();
    return doc.exists;
  }

  /// Criar (set)
  Future<void> addFavorite(Article article) async {
    final collection = await _collection();
    await collection.doc(_docId(article)).set({
      ...article.toJson(),
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Apagar (delete)
  Future<void> removeFavorite(Article article) async {
    final collection = await _collection();
    await collection.doc(_docId(article)).delete();
  }

  /// Adiciona ou remove; devolve true se ficou nos favoritos.
  Future<bool> toggleFavorite(Article article) async {
    if (await isFavorite(article)) {
      await removeFavorite(article);
      return false;
    }
    await addFavorite(article);
    return true;
  }
}
