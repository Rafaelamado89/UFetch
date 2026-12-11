import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../app_strings.dart';
import '../services/news_service.dart';

/// Mensagem de erro com botão "Tentar novamente".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  String _message(AppStrings strings) => switch (error) {
        MissingApiKeyException() => strings.missingKey,
        FirebaseException() => strings.firebaseError,
        SocketException() || http.ClientException() => strings.noInternet,
        TimeoutException() => strings.timeoutError,
        FormatException() => strings.invalidResponse,
        _ => '${strings.loadError}: $error',
      };

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 8),
            Text(_message(strings), textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: Text(strings.retry)),
          ],
        ),
      ),
    );
  }
}
