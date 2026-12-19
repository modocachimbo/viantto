import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../modelos.dart';
import '../tema.dart';

/// Mapa de fondo. Con Google Maps activado muestra el mapa real; si no,
/// un mapa dibujado con los mismos puntos (útil para el modo demo).
class MapaViantto extends StatelessWidget {
  const MapaViantto({
    super.key,
    required this.origen,
    this.destino,
    this.vehiculo,
    this.relleno = EdgeInsets.zero,
  });

  final Coordenada origen;
  final Coordenada? destino;
  final Coordenada? vehiculo;

  /// Zona tapada por el panel, para no dibujar puntos debajo.
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) {
    if (Config.usarGoogleMaps) {
      return _MapaGoogle(
        origen: origen,
        destino: destino,
        vehiculo: vehiculo,
        relleno: relleno,
      );
    }
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: destino == null ? 0 : 1),
        duration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          size: Size.infinite,
          painter: _PintorMapa(origen, destino, vehiculo, relleno, t),
        ),
      ),
    );
  }
}

class _PintorMapa extends CustomPainter {
  _PintorMapa(
    this.origen,
    this.destino,
    this.vehiculo,
    this.relleno,
    this.trazo,
  );

  final Coordenada origen;
  final Coordenada? destino;
  final Coordenada? vehiculo;
  final EdgeInsets relleno;
  final double trazo;

  @override
  void paint(Canvas canvas, Size size) {
    // Fondo y mar (Huacho mira al oeste).
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE8EEEA),
    );

    // Encuadre: todos los puntos dentro del área visible.
    final puntos = [origen, ?destino, ?vehiculo];
    var minLat = puntos.map((p) => p.lat).reduce(math.min);
    var maxLat = puntos.map((p) => p.lat).reduce(math.max);
    var minLng = puntos.map((p) => p.lng).reduce(math.min);
    var maxLng = puntos.map((p) => p.lng).reduce(math.max);
    const minimo = 0.012;
    if (maxLat - minLat < minimo) {
      final c = (maxLat + minLat) / 2;
      minLat = c - minimo / 2;
      maxLat = c + minimo / 2;
    }
    if (maxLng - minLng < minimo) {
      final c = (maxLng + minLng) / 2;
      minLng = c - minimo / 2;
      maxLng = c + minimo / 2;
    }
    final arriba = relleno.top + 96;
    final abajo = math.max(arriba + 60, size.height - relleno.bottom - 28);
    final area = Rect.fromLTRB(
      relleno.left + 48,
      arriba,
      math.max(relleno.left + 108, size.width - relleno.right - 48),
      abajo,
    );
    final escala = math.min(
      area.width / (maxLng - minLng),
      area.height / (maxLat - minLat),
    );
    final cLat = (minLat + maxLat) / 2;
    final cLng = (minLng + maxLng) / 2;
    Offset aPantalla(Coordenada c) => Offset(
      area.center.dx + (c.lng - cLng) * escala,
      area.center.dy - (c.lat - cLat) * escala,
    );

    // Mar: todo lo que está al oeste de la costa (aprox. lng -77.618).
    final costaX = area.center.dx + (-77.618 - cLng) * escala;
    if (costaX > -size.width && costaX < size.width * 2) {
      final mar = Path()
        ..moveTo(costaX - 30, -10)
        ..quadraticBezierTo(
          costaX + 25,
          size.height * 0.45,
          costaX - 10,
          size.height + 10,
        )
        ..lineTo(-10, size.height + 10)
        ..lineTo(-10, -10)
        ..close();
      canvas.drawPath(mar, Paint()..color = const Color(0xFFCFE3F0));
    }

    // Calles: una cuadrícula ligeramente girada, que se mueve con el mapa.
    final paso = math.max(28.0, escala * 0.0045);
    final origenRejilla = aPantalla(const Coordenada(-11.1067, -77.6050));
    final grande = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final chica = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 4;
    canvas.save();
    canvas.translate(origenRejilla.dx, origenRejilla.dy);
    canvas.rotate(-0.12);
    final alcance = size.longestSide * 1.6;
    final n = (alcance / paso).ceil();
    for (var i = -n; i <= n; i++) {
      final d = i * paso;
      final p = i % 4 == 0 ? grande : chica;
      canvas.drawLine(Offset(d, -alcance), Offset(d, alcance), p);
      canvas.drawLine(Offset(-alcance, d), Offset(alcance, d), p);
    }
    // Algunas manzanas verdes (parques).
    final parque = Paint()..color = const Color(0xFFD5E8D2);
    for (final (x, y) in const [
      (1, 1),
      (-3, 2),
      (5, -2),
      (-2, -5),
      (7, 6),
      (-6, 7),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * paso + 4, y * paso + 4, paso - 8, paso - 8),
          const Radius.circular(4),
        ),
        parque,
      );
    }
    canvas.restore();

    final o = aPantalla(origen);

    // Ruta.
    if (destino != null) {
      final d = aPantalla(destino!);
      final control = Offset(
        (o.dx + d.dx) / 2 + (d.dy - o.dy) * 0.18,
        (o.dy + d.dy) / 2 - (d.dx - o.dx) * 0.18,
      );
      final ruta = Path()
        ..moveTo(o.dx, o.dy)
        ..quadraticBezierTo(control.dx, control.dy, d.dx, d.dy);
      final metrica = ruta.computeMetrics().first;
      final parcial = metrica.extractPath(0, metrica.length * trazo);
      canvas.drawPath(
        parcial,
        Paint()
          ..color = VColores.noche.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        parcial,
        Paint()
          ..color = VColores.noche
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
      // Destino: cuadrado lima.
      canvas.drawCircle(d, 13, Paint()..color = VColores.noche);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: d, width: 12, height: 12),
          const Radius.circular(3),
        ),
        Paint()..color = VColores.lima,
      );
    }

    // Origen: punto con halo.
    canvas.drawCircle(
      o,
      22,
      Paint()..color = VColores.lima.withValues(alpha: 0.28),
    );
    canvas.drawCircle(o, 10, Paint()..color = VColores.noche);
    canvas.drawCircle(o, 4.5, Paint()..color = VColores.lima);

    // Vehículo del conductor.
    if (vehiculo != null) {
      final v = aPantalla(vehiculo!);
      canvas.drawCircle(
        v,
        17,
        Paint()..color = VColores.noche.withValues(alpha: 0.2),
      );
      canvas.drawCircle(v, 14, Paint()..color = VColores.noche);
      canvas.drawCircle(
        v,
        14,
        Paint()
          ..color = VColores.lima
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      final flecha = Path()
        ..moveTo(v.dx, v.dy - 7)
        ..lineTo(v.dx + 6, v.dy + 6)
        ..lineTo(v.dx, v.dy + 3)
        ..lineTo(v.dx - 6, v.dy + 6)
        ..close();
      canvas.drawPath(flecha, Paint()..color = VColores.lima);
    }
  }

  @override
  bool shouldRepaint(_PintorMapa old) =>
      old.origen != origen ||
      old.destino != destino ||
      old.vehiculo != vehiculo ||
      old.relleno != relleno ||
      old.trazo != trazo;
}

class _MapaGoogle extends StatefulWidget {
  const _MapaGoogle({
    required this.origen,
    required this.destino,
    required this.vehiculo,
    required this.relleno,
  });

  final Coordenada origen;
  final Coordenada? destino;
  final Coordenada? vehiculo;
  final EdgeInsets relleno;

  @override
  State<_MapaGoogle> createState() => _MapaGoogleState();
}

class _MapaGoogleState extends State<_MapaGoogle> {
  gm.GoogleMapController? _ctrl;

  gm.LatLng _ll(Coordenada c) => gm.LatLng(c.lat, c.lng);

  @override
  void didUpdateWidget(covariant _MapaGoogle old) {
    super.didUpdateWidget(old);
    if (old.destino != widget.destino || old.origen != widget.origen) {
      _encuadrar();
    }
  }

  void _encuadrar() {
    final c = _ctrl;
    if (c == null) return;
    final d = widget.destino;
    if (d == null) {
      c.animateCamera(gm.CameraUpdate.newLatLngZoom(_ll(widget.origen), 15));
      return;
    }
    final o = widget.origen;
    c.animateCamera(
      gm.CameraUpdate.newLatLngBounds(
        gm.LatLngBounds(
          southwest: gm.LatLng(math.min(o.lat, d.lat), math.min(o.lng, d.lng)),
          northeast: gm.LatLng(math.max(o.lat, d.lat), math.max(o.lng, d.lng)),
        ),
        80,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destino;
    return gm.GoogleMap(
      initialCameraPosition: gm.CameraPosition(
        target: _ll(widget.origen),
        zoom: 15,
      ),
      padding: widget.relleno,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      onMapCreated: (c) {
        _ctrl = c;
        _encuadrar();
      },
      markers: {
        gm.Marker(
          markerId: const gm.MarkerId('origen'),
          position: _ll(widget.origen),
        ),
        if (d != null)
          gm.Marker(
            markerId: const gm.MarkerId('destino'),
            position: _ll(d),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
              gm.BitmapDescriptor.hueGreen,
            ),
          ),
        if (widget.vehiculo != null)
          gm.Marker(
            markerId: const gm.MarkerId('conductor'),
            position: _ll(widget.vehiculo!),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
              gm.BitmapDescriptor.hueAzure,
            ),
          ),
      },
      polylines: {
        if (d != null)
          gm.Polyline(
            polylineId: const gm.PolylineId('ruta'),
            points: [_ll(widget.origen), _ll(d)],
            color: VColores.noche,
            width: 5,
          ),
      },
    );
  }
}
