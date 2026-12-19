# Viantto

**Tú pones el precio, nosotros el camino.**
App de movilidad para Huacho, Huaura y alrededores: el pasajero ofrece un precio
y los conductores de taxi, mototaxi, moto o carga aceptan o hacen una contraoferta.
Pago en efectivo, Yape o Plin, directo al conductor.

## Qué hay en este repositorio

| Carpeta | Qué es | Estado |
|---|---|---|
| `apps/pasajero` | App del pasajero (Flutter: Android, iPhone, tablet y web) | Lista en modo demo |
| `functions` | Servidor: Cloud Functions de Firebase en TypeScript | Escrito, falta desplegar |
| `firestore.rules` | Reglas de seguridad de la base de datos | Escritas, falta desplegar |
| `apps/conductor` | App del conductor | Siguiente etapa |
| `apps/panel` | Panel web de administración | Siguiente etapa |

El mapa de archivos está en [MAPA.md](MAPA.md).

## Modo demo y modo real

Sin configurar nada, la app corre en **modo demo**: el login acepta el código
`123456`, los conductores y sus ofertas son simulados y el mapa es un dibujo.
Así se puede probar todo el flujo sin gastar en servidores.

Para el **modo real** hacen falta:

1. Un proyecto de Firebase (plan Blaze, necesario para Cloud Functions) en la
   región `southamerica-west1` (Santiago, la más cercana).
2. Activar en Firebase: Authentication con teléfono, Firestore y Functions.
3. Una clave de Google Maps (Maps SDK para Android e iOS, y Maps JavaScript para web).

Luego:

```bash
# 1) Conectar la app con Firebase (crea lib/firebase_options.dart)
cd apps/pasajero
dart pub global activate flutterfire_cli
flutterfire configure --project=<id-del-proyecto>

# 2) Clave de Google Maps
#    Android: en apps/pasajero/android/local.properties agregar  MAPS_API_KEY=...
#    iPhone:  en apps/pasajero/ios/Runner/Info.plist, clave MAPS_API_KEY

# 3) Ejecutar en modo real
flutter run --dart-define=USAR_FIREBASE=true --dart-define=USAR_GOOGLE_MAPS=true

# 4) Desplegar servidor y reglas (desde la raíz del repositorio)
npm --prefix functions install
firebase deploy --only functions,firestore
```

## Probar la app del pasajero

```bash
cd apps/pasajero
flutter pub get
flutter run            # en un celular conectado o emulador
flutter test           # pruebas
```

Para el servidor: `npm --prefix functions test`.

## Decisiones tomadas

- Tecnología: Flutter (Dart) + Firebase (Cloud Functions en TypeScript) + Google Maps.
- Vehículos: taxi, mototaxi, moto y carga.
- Pago: efectivo, Yape y Plin por QR o número del conductor (sin comisión de la app).
- Precio negociable: el pasajero ofrece, el conductor acepta o contraoferta.
  No se puede ofrecer menos de la mitad del precio sugerido.
- Conductores: 3 meses gratis y luego S/ 10 por semana (propuesta).
- Seguridad: PIN de 4 dígitos para empezar el viaje, botón SOS (105, 106, 116),
  compartir viaje por WhatsApp, opción de conductora mujer.
- Precio sugerido inicial (se ajusta luego desde el panel):
  taxi S/ 3 + S/ 1.25 por km (mínimo S/ 6), mototaxi S/ 2 + S/ 0.75 por km (mínimo S/ 3),
  moto S/ 1.50 + S/ 0.60 por km (mínimo S/ 3), carga S/ 8 + S/ 1.75 por km (mínimo S/ 12).
