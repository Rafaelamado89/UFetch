import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';

/// Abre um URL no browser externo, mostrando uma mensagem em caso de falha.
Future<void> openLink(BuildContext context, String url) async {
  final s = AppStrings.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null && uri.hasScheme) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
  }
  if (!ok) {
    messenger.showSnackBar(SnackBar(content: Text(s.cannotOpenLink)));
  }
}
