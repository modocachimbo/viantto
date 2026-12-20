import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../modelos.dart';
import '../tema.dart';

/// Dibujos a color de cada vehículo, vistos de costado.
///
/// Se dibujan en un lienzo de 120 × 64 y se pueden escalar a cualquier tamaño.
class IlustracionVehiculo extends StatelessWidget {
  const IlustracionVehiculo(this.tipo, {super.key, this.ancho = 72});

  final TipoVehiculo tipo;
  final double ancho;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    _svg(tipo),
    width: ancho,
    height: ancho * 64 / 120,
    excludeFromSemantics: true,
  );

  static String _svg(TipoVehiculo tipo) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 64">'
      '<ellipse cx="60" cy="59" rx="52" ry="4" fill="#0D2B24" opacity=".12"/>'
      '${_cuerpos[tipo]}</svg>';

  static String _rueda(num x, num y, num r) =>
      '<circle cx="$x" cy="$y" r="$r" fill="#0D2B24"/>'
      '<circle cx="$x" cy="$y" r="${r * 0.45}" fill="#C9D6D1"/>';

  static final Map<TipoVehiculo, String> _cuerpos = {
    TipoVehiculo.taxi:
        // Letrero TAXI en el techo.
        '<rect x="52" y="8" width="20" height="8" rx="2" fill="#0D2B24"/>'
        '<rect x="55" y="10.5" width="14" height="3" rx="1" fill="#7CFF00"/>'
        // Carrocería amarilla.
        '<path d="M8 44Q8 34 19 32L34 30L46 18Q49 15 54 15H80Q86 15 90 20L101 31'
        'Q113 33 113 42V46Q113 50 109 50H12Q8 50 8 46Z" fill="#FFC928"/>'
        '<path d="M8 42H113V46Q113 50 109 50H12Q8 50 8 46Z" fill="#E8A800"/>'
        // Ventanas.
        '<path d="M49 20Q51 18 54 18H63V30H39Z" fill="#0D2B24"/>'
        '<path d="M67 18H80Q84 18 87 22L95 30H67Z" fill="#0D2B24"/>'
        '<path d="M50 21H58L52 27H44Z" fill="#3C5E55"/>'
        // Franja a cuadros.
        '<rect x="20" y="36" width="80" height="3" fill="#0D2B24" opacity=".85"/>'
        '<path d="M65 30V48" stroke="#E8A800" stroke-width="1.5"/>'
        // Luces.
        '<rect x="106" y="36" width="7" height="4" rx="2" fill="#FFFFFF"/>'
        '<rect x="8" y="36" width="5" height="4" rx="2" fill="#E53935"/>'
        '${_rueda(32, 50, 9)}${_rueda(91, 50, 9)}',
    TipoVehiculo.mototaxi:
        // Toldo oscuro y parantes.
        '<path d="M28 10H88Q94 10 94 16V19H24V14Q24 10 28 10Z" fill="#0D2B24"/>'
        '<rect x="26" y="18" width="3" height="20" fill="#0D2B24"/>'
        '<rect x="88" y="18" width="3" height="22" fill="#0D2B24"/>'
        '<rect x="24" y="17" width="70" height="3" fill="#7CFF00"/>'
        // Parabrisas.
        '<path d="M91 20H99L97 34H91Z" fill="#CFE3F0"/>'
        // Asiento de pasajeros.
        '<rect x="34" y="25" width="26" height="12" rx="4" fill="#1D4A3F"/>'
        // Cabina lima.
        '<path d="M22 35H92Q100 35 104 42L106 46Q107 50 103 50H24Q19 50 19 45V38'
        'Q19 35 22 35Z" fill="#7CFF00"/>'
        '<path d="M19 44H107Q107 50 103 50H24Q19 50 19 45Z" fill="#5FD010"/>'
        '<rect x="62" y="38" width="22" height="3" rx="1.5" fill="#0D2B24" opacity=".5"/>'
        // Manubrio y horquilla.
        '<path d="M97 23L103 21" stroke="#0D2B24" stroke-width="3" stroke-linecap="round"/>'
        '<path d="M99 34L107 50" stroke="#0D2B24" stroke-width="3.5" stroke-linecap="round"/>'
        '<rect x="102" y="38" width="6" height="4" rx="2" fill="#FFFFFF"/>'
        '${_rueda(40, 51, 8)}${_rueda(107, 52, 7)}',
    TipoVehiculo.moto:
        '${_rueda(28, 47, 12)}${_rueda(93, 47, 12)}'
        // Escape y chasis.
        '<rect x="30" y="40" width="26" height="4" rx="2" fill="#A8B2B0"/>'
        '<path d="M28 47L50 34H76L93 47" stroke="#0D2B24" stroke-width="4" '
        'fill="none" stroke-linejoin="round"/>'
        '<rect x="54" y="35" width="18" height="11" rx="3" fill="#3C5E55"/>'
        // Tanque lima y asiento.
        '<path d="M52 33Q57 22 72 24L82 31Q70 36 52 33Z" fill="#7CFF00"/>'
        '<path d="M34 30H54L52 35H36Q32 35 34 30Z" fill="#0D2B24"/>'
        // Horquilla, manubrio y faro.
        '<path d="M84 20L93 47" stroke="#0D2B24" stroke-width="4" stroke-linecap="round"/>'
        '<path d="M80 18L90 20" stroke="#0D2B24" stroke-width="3.5" stroke-linecap="round"/>'
        '<circle cx="91" cy="27" r="3.5" fill="#FFFFFF" stroke="#0D2B24" stroke-width="1.5"/>'
        '<path d="M20 34Q26 30 34 31" stroke="#0D2B24" stroke-width="3" '
        'fill="none" stroke-linecap="round"/>',
    TipoVehiculo.carga:
        // Caja de carga blanca con franja lima.
        '<rect x="6" y="12" width="72" height="38" rx="4" fill="#FFFFFF" '
        'stroke="#C9D6D1" stroke-width="1.5"/>'
        '<rect x="6" y="36" width="72" height="5" fill="#7CFF00"/>'
        '<rect x="12" y="17" width="2" height="16" rx="1" fill="#DCE4E0"/>'
        // Cabina verde noche.
        '<path d="M80 18H96Q101 18 104 23L111 34Q113 37 113 41V47Q113 50 110 50H80Z" '
        'fill="#1D4A3F"/>'
        '<path d="M86 22H96Q99 22 101 26L106 34H86Z" fill="#CFE3F0"/>'
        '<rect x="106" y="40" width="7" height="4" rx="2" fill="#FFFFFF"/>'
        '<rect x="78" y="44" width="35" height="6" fill="#0D2B24"/>'
        '${_rueda(26, 50, 9)}${_rueda(96, 50, 9)}',
  };
}

/// Placa de rodaje al estilo peruano: blanca, con la franja "PERÚ" arriba.
class PlacaPeru extends StatelessWidget {
  const PlacaPeru(this.placa, {super.key, this.grande = false});
  final String placa;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Placa ${placa.split('').join(' ')}',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: VColores.blanco,
          borderRadius: BorderRadius.circular(grande ? 6 : 4),
          border: Border.all(color: VColores.noche, width: grande ? 2 : 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: const Color(0xFF1E5AA8),
              padding: EdgeInsets.symmetric(
                horizontal: grande ? 10 : 6,
                vertical: grande ? 1.5 : 0.5,
              ),
              child: Text(
                'PERÚ',
                style: TextStyle(
                  fontSize: grande ? 8 : 6.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: VColores.blanco,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: grande ? 10 : 6,
                vertical: grande ? 2 : 1,
              ),
              child: Text(
                placa,
                style: TextStyle(
                  fontSize: grande ? 17 : 12,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: VColores.noche,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Avatar del conductor con su vehículo dibujado en una esquina.
class AvatarConductor extends StatelessWidget {
  const AvatarConductor(this.conductor, {super.key, this.tamano = 52});
  final Conductor conductor;
  final double tamano;

  // Colores de fondo para variar los avatares, siempre con buen contraste.
  static const _fondos = [
    Color(0xFF0D2B24),
    Color(0xFF1D4A3F),
    Color(0xFF2E3B55),
    Color(0xFF5A2E44),
    Color(0xFF3E3A1F),
  ];

  @override
  Widget build(BuildContext context) {
    final fondo =
        _fondos[conductor.nombre.codeUnits.fold(0, (a, b) => a + b) %
            _fondos.length];
    return SizedBox(
      width: tamano + 10,
      height: tamano + 4,
      child: Stack(
        children: [
          Container(
            width: tamano,
            height: tamano,
            decoration: BoxDecoration(
              color: fondo,
              shape: BoxShape.circle,
              border: Border.all(color: VColores.lima, width: 2.5),
            ),
            alignment: Alignment.center,
            child: Text(
              conductor.iniciales,
              style: TextStyle(
                color: VColores.blanco,
                fontWeight: FontWeight.w800,
                fontSize: tamano * 0.34,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
              decoration: BoxDecoration(
                color: VColores.blanco,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: VColores.noche.withValues(alpha: 0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: IlustracionVehiculo(conductor.tipo, ancho: tamano * 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta pequeña de color ("Mejor precio", "Verificado").
class Insignia extends StatelessWidget {
  const Insignia(
    this.texto, {
    super.key,
    this.icono,
    this.fondo = VColores.limaSuave,
    this.color = VColores.exito,
  });
  final String texto;
  final IconData? icono;
  final Color fondo;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: fondo,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icono != null) ...[
          Icon(icono, size: 12, color: color),
          const SizedBox(width: 3),
        ],
        Text(
          texto,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    ),
  );
}
