import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/main_shell.dart';
import 'state/app_scope.dart';

class UFetchApp extends StatelessWidget {
  const UFetchApp({super.key});

  static const Color _seed = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return MaterialApp(
      title: 'U-Fetch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      // null = idioma do dispositivo; caso contrário, o escolhido nas Definições.
      locale: controller.locale,
      supportedLocales: const [Locale('pt'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Idioma inicial a partir do dispositivo: PT se for português, senão EN.
      localeResolutionCallback: (deviceLocale, supported) {
        if (deviceLocale?.languageCode == 'pt') return const Locale('pt');
        return const Locale('en');
      },
      home: const MainShell(),
    );
  }
}
