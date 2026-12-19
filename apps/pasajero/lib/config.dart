/// Configuración de la app.
///
/// Se cambia al compilar, sin tocar el código:
///   flutter run --dart-define=USAR_FIREBASE=true --dart-define=MAPS_API_KEY=xxxx
///
/// Sin esos valores la app funciona en "modo demo": datos simulados en el
/// teléfono y un mapa dibujado, para probar el diseño y el flujo completo.
class Config {
  /// true: usa Firebase (login por SMS, Firestore y Cloud Functions).
  static const bool usarFirebase = bool.fromEnvironment('USAR_FIREBASE');

  /// Clave de Google Maps para la web. En Android e iOS la clave va en
  /// android/local.properties e ios/Runner/AppDelegate.swift (ver README).
  static const String mapsApiKey = String.fromEnvironment('MAPS_API_KEY');

  /// true: muestra el mapa real de Google Maps.
  static const bool usarGoogleMaps = bool.fromEnvironment('USAR_GOOGLE_MAPS');

  /// Código que acepta el login en modo demo.
  static const String codigoDemo = '123456';

  /// Números de emergencia en Perú.
  static const String policia = '105';
  static const String samu = '106';
  static const String bomberos = '116';
}
