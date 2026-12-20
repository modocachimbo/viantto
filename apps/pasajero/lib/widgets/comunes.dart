import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../modelos.dart';
import '../tema.dart';
import 'ilustraciones.dart';

/// Logos de la marca (archivos en assets/logos).
class LogoViantto extends StatelessWidget {
  const LogoViantto.horizontal({super.key, this.alto = 28, this.claro = false})
    : _forma = 'horizontal';
  const LogoViantto.vertical({super.key, this.alto = 120, this.claro = false})
    : _forma = 'vertical';
  const LogoViantto.isotipo({super.key, this.alto = 40, this.claro = false})
    : _forma = 'isotipo';

  final double alto;

  /// true para usar sobre fondo oscuro (versión negativa).
  final bool claro;
  final String _forma;

  @override
  Widget build(BuildContext context) {
    final variante = claro ? 'negativo' : 'color';
    final archivo = _forma == 'isotipo'
        ? 'assets/logos/viantto-isotipo-$variante.svg'
        : 'assets/logos/viantto-logo-$_forma-$variante.svg';
    return SvgPicture.asset(archivo, height: alto, semanticsLabel: 'Viantto');
  }
}

/// Botón principal lima, a todo el ancho.
class BotonPrimario extends StatelessWidget {
  const BotonPrimario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cargando = false,
    this.oscuro = false,
    this.icono,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;
  final bool oscuro;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final fondo = oscuro ? VColores.noche : VColores.lima;
    final texto2 = oscuro ? VColores.blanco : VColores.noche;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: fondo,
          foregroundColor: texto2,
          disabledBackgroundColor: VColores.borde,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        onPressed: cargando ? null : onPressed,
        child: cargando
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: texto2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icono != null) ...[
                    Icon(icono, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(child: Text(texto, textAlign: TextAlign.center)),
                ],
              ),
      ),
    );
  }
}

/// Botón suave (gris claro).
class BotonSuave extends StatelessWidget {
  const BotonSuave({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
  });
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          backgroundColor: VColores.fondo,
          foregroundColor: VColores.noche,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: onPressed,
        icon: icono == null ? const SizedBox.shrink() : Icon(icono, size: 18),
        label: Text(texto),
      ),
    );
  }
}

/// Pastilla que se marca (método de pago, preferencias).
class Pastilla extends StatelessWidget {
  const Pastilla({
    super.key,
    required this.texto,
    required this.activa,
    required this.onTap,
    this.icono,
  });

  final String texto;
  final bool activa;
  final VoidCallback onTap;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: activa,
      button: true,
      child: Material(
        color: activa ? VColores.limaSuave : VColores.blanco,
        shape: StadiumBorder(
          side: BorderSide(
            color: activa ? VColores.noche : VColores.borde,
            width: activa ? 2 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icono != null) ...[
                    Icon(icono, size: 16, color: VColores.noche),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    texto,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VColores.noche,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icono de cada tipo de vehículo, con trazo.
class IconoVehiculo extends StatelessWidget {
  const IconoVehiculo(
    this.tipo, {
    super.key,
    this.tamano = 26,
    this.color = VColores.noche,
  });
  final TipoVehiculo tipo;
  final double tamano;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hex = color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
      'stroke="#$hex" stroke-width="1.8" stroke-linecap="round" '
      'stroke-linejoin="round"><path d="${tipo.iconoSvg}"/></svg>',
      width: tamano,
      height: tamano,
      excludeFromSemantics: true,
    );
  }
}

/// Tarjeta para elegir el tipo de vehículo.
class TarjetaVehiculo extends StatelessWidget {
  const TarjetaVehiculo({
    super.key,
    required this.tipo,
    required this.activa,
    required this.onTap,
    this.precio,
  });

  final TipoVehiculo tipo;
  final bool activa;
  final VoidCallback onTap;
  final int? precio;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: activa,
      button: true,
      label: tipo.nombre,
      child: Material(
        color: activa ? VColores.limaSuave : VColores.fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: activa ? VColores.noche : VColores.fondo,
            width: activa ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IlustracionVehiculo(tipo, ancho: 60),
                const SizedBox(height: 6),
                Text(
                  tipo.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  precio == null ? 'desde S/ ${tipo.minimo}' : 'S/ $precio',
                  style: const TextStyle(
                    fontSize: 11,
                    color: VColores.grisTexto,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Círculo con las iniciales del conductor.
class AvatarIniciales extends StatelessWidget {
  const AvatarIniciales(this.texto, {super.key, this.tamano = 44});
  final String texto;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: const BoxDecoration(
        color: VColores.noche,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        texto,
        style: TextStyle(
          color: VColores.lima,
          fontWeight: FontWeight.w800,
          fontSize: tamano * 0.34,
        ),
      ),
    );
  }
}

/// Botón redondo flotante sobre el mapa.
class BotonMapa extends StatelessWidget {
  const BotonMapa({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.onPressed,
    this.oscuro = false,
  });
  final IconData icono;
  final String etiqueta;
  final VoidCallback onPressed;
  final bool oscuro;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: oscuro ? VColores.noche : VColores.blanco,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: VColores.noche.withValues(alpha: 0.3),
      child: IconButton(
        tooltip: etiqueta,
        onPressed: onPressed,
        icon: Icon(icono, color: oscuro ? VColores.lima : VColores.noche),
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      ),
    );
  }
}
