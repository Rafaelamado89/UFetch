import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart';
import 'screens/main_shell.dart';
import 'services/prefs_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Se o Firebase falhar, a app continua a funcionar (só os favoritos falham).
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stackTrace) {
    debugPrint('Firebase indisponível: $error\n$stackTrace');
  }

  runApp(const UFetchApp());
}

class UFetchApp extends StatefulWidget {
  const UFetchApp({super.key});

  @override
  State<UFetchApp> createState() => _UFetchAppState();
}

class _UFetchAppState extends State<UFetchApp> {
  final _prefs = PrefsService();

  // null = usa o idioma do dispositivo.
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final code = await _prefs.loadAppLanguage();
    if (!mounted || code == null) return;
    setState(() => _locale = Locale(code));
  }

  Future<void> _changeLanguage(String code) async {
    setState(() => _locale = Locale(code));
    await _prefs.saveAppLanguage(code);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'U-Fetch',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        locale: _locale,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('pt'), Locale('en')],
        localeResolutionCallback: (locale, supportedLocales) {
          final language = locale?.languageCode.toLowerCase();
          return language == 'pt' ? const Locale('pt') : const Locale('en');
        },
        home: MainShell(onLanguageChanged: _changeLanguage),
      );
}
