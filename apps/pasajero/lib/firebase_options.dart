// Archivo provisional.
//
// Cuando exista el proyecto de Firebase, se reemplaza ejecutando:
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=<id-del-proyecto>
// Mientras tanto la app corre en modo demo (USAR_FIREBASE=false).

import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Falta configurar Firebase: ejecuta "flutterfire configure".',
  );
}
