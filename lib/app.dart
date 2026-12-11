import 'package:flutter/material.dart';

import 'screens/main_shell.dart';

class UFetchApp extends StatelessWidget {
  const UFetchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'U-Fetch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // TODO: suporte PT/EN (localizationsDelegates, supportedLocales, locale)
      home: const MainShell(),
    );
  }
}
