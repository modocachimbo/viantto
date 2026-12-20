# MAPA de Viantto

Guía rápida para ubicar cada cosa sin abrir todo el código.

## Raíz
- `README.md`: qué es, cómo correrlo, decisiones.
- `firebase.json`, `.firebaserc`: configuración de Firebase (proyecto `viantto-app`, por crear).
- `firestore.rules`: quién puede leer o cambiar cada colección.
- `firestore.indexes.json`: índices de las consultas del servidor.

## apps/pasajero (Flutter)
- `lib/main.dart`: arranque, proveedores de estado, tema.
- `lib/config.dart`: interruptores (USAR_FIREBASE, USAR_GOOGLE_MAPS), números de emergencia, código demo.
- `lib/tema.dart`: colores de marca (`VColores`) y tema Montserrat.
- `lib/modelos.dart`: Coordenada, Lugar, TipoVehiculo (tarifas), MetodoPago, Preferencia, Conductor, Oferta, EstadoViaje, SolicitudViaje, Usuario.
- `lib/estado/pedido.dart`: `Pedido` (estado del viaje y sus etapas) y `Sesion`.
- `lib/servicios/servicio_auth.dart`: login por SMS (demo y Firebase).
- `lib/servicios/servicio_viajes.dart`: solicitudes, ofertas y seguimiento (demo simulado y Firebase).
- `lib/servicios/lugares.dart`: lugares conocidos de Huacho y Huaura para el buscador.
- `lib/pantallas/carga.dart`: pantalla de carga animada.
- `lib/pantallas/bienvenida.dart`: presentación, número, código y nombre.
- `lib/pantallas/principal.dart`: mapa + panel según la etapa, barra inferior (Inicio, Viajes, Pagos, Perfil).
- `lib/pantallas/pestanas.dart`: pestañas Actividad, Pagos y Perfil.
- Servicios (enum `Servicio` en modelos.dart): Viajes y Envíos funcionan; Comida aparece como "Pronto". Envíos usa el mismo flujo de oferta con paquete y quien recibe (`_DetalleEnvio` en panel_armar.dart); en Functions, `crearSolicitud` guarda `servicio` y `envio`.
- `lib/pantallas/paneles/panel_inicio.dart`: saludo, buscador, vehículos, lugares.
- `lib/pantallas/paneles/panel_armar.dart`: ruta, vehículo, precio, pago, preferencias.
- `lib/pantallas/paneles/panel_buscando.dart`: ofertas en vivo, subir precio, aceptar o rechazar.
- `lib/pantallas/paneles/panel_viaje.dart`: conductor en camino y viaje en curso, PIN, llamar, SOS.
- `lib/pantallas/paneles/panel_fin.dart`: pago Yape/Plin, estrellas, propina, favorito.
- `lib/pantallas/buscar_destino.dart`: buscador de lugares.
- `lib/pantallas/seguridad.dart`: centro de seguridad y compartir viaje.
- `lib/widgets/mapa.dart`: mapa dibujado (demo: manzanas, parques, avenidas con nombre, playa) o Google Maps.
- `lib/widgets/ilustraciones.dart`: dibujos a color de cada vehículo, placa peruana, avatar del conductor, insignias.
- `lib/widgets/panel.dart`: panel inferior en celular y lateral en tablet.
- `lib/widgets/comunes.dart`: logo, botones, pastillas, tarjetas de vehículo, avatar.
- `assets/logos/`: logos SVG. `assets/icono/`: icono y splash. `assets/fonts/`: Montserrat.
- `test/pantallas_test.dart`: cada etapa en celular y tablet.

## functions (TypeScript)
- `src/reglas.ts`: tarifas, zona de servicio, PIN, suscripción de conductores (sin Firebase).
- `src/reglas.test.ts`: pruebas de esas reglas.
- `src/index.ts`: funciones `crearSolicitud`, `actualizarPrecio`, `aceptarOferta`, `cancelarSolicitud`, `calificarViaje`, `registrarConductor`, `ofertar`, `marcarLlegada`, `iniciarViaje`, `finalizarViaje`, `expirarSolicitudes`.

## Colecciones de Firestore
- `usuarios/{uid}` (+ `favoritos/{conductorId}`)
- `conductores/{uid}`: datos, suscripción, en línea, ocupado.
- `solicitudes/{id}`: el viaje y su estado (+ `ofertas/{conductorId}`, `privado/pin`).
- `config/{doc}`: tarifas y ajustes del panel.
