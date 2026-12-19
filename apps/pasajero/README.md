# Viantto · app del pasajero

Flutter, para Android, iPhone, tablets y web. Ver el [README general](../../README.md)
y el [MAPA](../../MAPA.md).

```bash
flutter pub get
flutter run                      # modo demo (código de ingreso 123456)
flutter run --dart-define=USAR_FIREBASE=true --dart-define=USAR_GOOGLE_MAPS=true
flutter test
```

- Icono de la app: se generó con `flutter_launcher_icons` ^0.14 usando
  `flutter_launcher_icons.yaml` (en un proyecto aparte, porque esa versión choca
  con `flutter_svg`).
- Pantalla de carga nativa: `dart run flutter_native_splash:create`.
