import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'config/api_config.dart';
import 'repositories/local_storage.dart';
import 'services/demo_news_service.dart';
import 'services/news_service.dart';
import 'state/app_controller.dart';
import 'state/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Robustez: erros não tratados são registados em vez de terminar a app.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Erro não tratado: $error');
    return true;
  };

  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  final NewsService newsService =
      ApiConfig.hasKey ? GNewsService(ApiConfig.apiKey) : DemoNewsService();

  final controller = AppController(storage: LocalStorage(prefs), newsService: newsService)..load();

  runApp(AppScope(controller: controller, child: const UFetchApp()));
}
