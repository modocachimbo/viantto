import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Ancho a partir del cual la app usa el diseño de tablet.
const double anchoTablet = 720;

bool esTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= anchoTablet;

/// Panel de contenido sobre el mapa.
///
/// En celular es una hoja que sube desde abajo; en tablet es una tarjeta
/// flotante a la izquierda, para que el mapa se vea completo.
class PanelAdaptable extends StatelessWidget {
  const PanelAdaptable({
    super.key,
    required this.child,
    this.altoMaximo = 0.86,
    this.oscuro = false,
  });

  final Widget child;

  /// Fracción máxima de la pantalla que ocupa en celular.
  final double altoMaximo;
  final bool oscuro;

  @override
  Widget build(BuildContext context) {
    final tamano = MediaQuery.sizeOf(context);
    final fondo = oscuro ? VColores.noche : VColores.blanco;
    final sombra = [
      BoxShadow(
        color: VColores.noche.withValues(alpha: 0.14),
        blurRadius: 24,
        offset: const Offset(0, -6),
      ),
    ];

    if (esTablet(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 96, 24, 24),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Container(
            width: 420,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: sombra,
            ),
            child: Material(
              color: fondo,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: child,
              ),
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: tamano.height * altoMaximo),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: sombra,
          ),
          child: Material(
            color: fondo,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: oscuro
                              ? VColores.nocheBorde
                              : const Color(0xFFCBD5D1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Zona del mapa que tapa el panel, para centrar los puntos.
  /// [fraccion] es cuánto de la altura tapa el panel en celular.
  static EdgeInsets rellenoMapa(BuildContext context, {double fraccion = 0.5}) {
    final t = MediaQuery.sizeOf(context);
    return esTablet(context)
        ? const EdgeInsets.only(left: 444)
        : EdgeInsets.only(bottom: t.height * fraccion);
  }
}
