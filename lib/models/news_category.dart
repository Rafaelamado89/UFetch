import 'package:flutter/material.dart';

/// Categoria temática. O [id] corresponde ao parâmetro `category` da GNews.
class NewsCategory {
  const NewsCategory({
    required this.id,
    required this.namePt,
    required this.nameEn,
    this.visible = true,
  });

  final String id;
  final String namePt;
  final String nameEn;
  final bool visible;

  String name(String languageCode) => languageCode == 'pt' ? namePt : nameEn;

  IconData get icon => _icons[id] ?? Icons.article_outlined;
  Color get color => _colors[id] ?? Colors.blueGrey;

  NewsCategory copyWith({bool? visible}) => NewsCategory(
        id: id,
        namePt: namePt,
        nameEn: nameEn,
        visible: visible ?? this.visible,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'namePt': namePt,
        'nameEn': nameEn,
        'visible': visible,
      };

  factory NewsCategory.fromJson(Map<String, dynamic> json) => NewsCategory(
        id: json['id']?.toString() ?? '',
        namePt: json['namePt']?.toString() ?? '',
        nameEn: json['nameEn']?.toString() ?? '',
        visible: json['visible'] != false,
      );

  /// Lista inicial (guardada em SharedPreferences no primeiro arranque).
  static const List<NewsCategory> defaults = [
    NewsCategory(id: 'general', namePt: 'Geral', nameEn: 'General'),
    NewsCategory(id: 'world', namePt: 'Mundo', nameEn: 'World'),
    NewsCategory(id: 'nation', namePt: 'Nacional', nameEn: 'Nation'),
    NewsCategory(id: 'business', namePt: 'Economia', nameEn: 'Business'),
    NewsCategory(id: 'technology', namePt: 'Tecnologia', nameEn: 'Technology'),
    NewsCategory(id: 'entertainment', namePt: 'Cultura', nameEn: 'Entertainment'),
    NewsCategory(id: 'sports', namePt: 'Desporto', nameEn: 'Sports'),
    NewsCategory(id: 'science', namePt: 'Ciência', nameEn: 'Science'),
    NewsCategory(id: 'health', namePt: 'Saúde', nameEn: 'Health'),
  ];

  static const Map<String, IconData> _icons = {
    'general': Icons.newspaper,
    'world': Icons.public,
    'nation': Icons.flag_outlined,
    'business': Icons.trending_up,
    'technology': Icons.memory,
    'entertainment': Icons.theater_comedy_outlined,
    'sports': Icons.sports_soccer,
    'science': Icons.science_outlined,
    'health': Icons.favorite_border,
  };

  static const Map<String, Color> _colors = {
    'general': Color(0xFF3F51B5),
    'world': Color(0xFF00897B),
    'nation': Color(0xFF6D4C41),
    'business': Color(0xFF2E7D32),
    'technology': Color(0xFF5E35B1),
    'entertainment': Color(0xFFD81B60),
    'sports': Color(0xFFEF6C00),
    'science': Color(0xFF0277BD),
    'health': Color(0xFFC62828),
  };
}
