// Ficheiro placeholder — substitui com `flutterfire configure`
// quando quiseres ligar ao Firebase.
//
// Enquanto este placeholder estiver aqui, o Firebase não inicializa
// (o main.dart apanha a exceção e continua), por isso a app funciona
// normalmente, só sem favoritos persistentes.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // Lança uma excepção propositada para o try/catch do main.dart
    // apanhar e continuar sem Firebase.
    throw UnsupportedError(
      'Firebase não configurado. Corre `flutterfire configure` para gerar este ficheiro.',
    );
  }
}
