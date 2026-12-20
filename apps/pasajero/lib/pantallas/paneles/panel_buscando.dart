import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';
import '../../widgets/ilustraciones.dart';
import '../../widgets/panel.dart';

/// Esperando ofertas: el pasajero ve las ofertas en vivo, puede subir su
/// precio, aceptar o rechazar.
class PanelBuscando extends StatefulWidget {
  const PanelBuscando({super.key});

  @override
  State<PanelBuscando> createState() => _PanelBuscandoState();
}

class _PanelBuscandoState extends State<PanelBuscando> {
  late final Timer _reloj;

  @override
  void initState() {
    super.initState();
    // Refresca el tiempo que le queda a cada oferta.
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _reloj.cancel();
    super.dispose();
  }

  Future<void> _cancelar(Pedido p) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Cancelar la búsqueda?'),
        content: const Text('Los conductores dejarán de ver tu viaje.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Seguir buscando'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
    if (si ?? false) await p.cancelar();
  }

  /// Etiquetas que ayudan a comparar: la más barata, la más cercana y la
  /// mejor calificada (solo cuando hay más de una oferta).
  List<(String, IconData)> _insignias(Oferta o, List<Oferta> todas) {
    if (todas.length < 2) return const [];
    int menor(int Function(Oferta) f) => todas.map(f).reduce(math.min);
    final mejorNota = todas
        .map((x) => x.conductor.calificacion)
        .reduce(math.max);
    return [
      if (o.precio == menor((x) => x.precio)) ('Mejor precio', Icons.sell),
      if (o.minutosLlegada == menor((x) => x.minutosLlegada))
        ('Más cerca', Icons.near_me),
      if (o.conductor.calificacion == mejorNota)
        ('Mejor calificado', Icons.star_rounded),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    final ahora = DateTime.now();
    final ofertas = p.ofertas.where((o) => o.vence.isAfter(ahora)).toList();

    return PanelAdaptable(
      altoMaximo: 0.72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ofertas.isEmpty
                          ? 'Buscando conductores…'
                          : 'Ofertas de conductores',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tu oferta: S/ ${p.precio} · ${p.tipo.nombre} · ${p.pago.nombre}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: VColores.grisTexto,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: const LinearProgressIndicator(
              minHeight: 4,
              backgroundColor: VColores.fondo,
              color: VColores.lima,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  '¿Nadie acepta? Sube un poco tu oferta',
                  style: TextStyle(fontSize: 12, color: VColores.grisTexto),
                ),
              ),
              for (final d in const [1, 2]) ...[
                const SizedBox(width: 6),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VColores.noche,
                    side: const BorderSide(color: VColores.noche),
                    minimumSize: const Size(0, 40),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => p.cambiarPrecio(d),
                  child: Text('+ S/ $d'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (ofertas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.radar, size: 40, color: VColores.gris),
                  SizedBox(height: 8),
                  Text(
                    'Tu viaje ya está visible para los conductores cercanos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: VColores.grisTexto),
                  ),
                ],
              ),
            )
          else
            for (final o in ofertas)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TarjetaOferta(
                  oferta: o,
                  ahora: ahora,
                  insignias: _insignias(o, ofertas),
                  onAceptar: () => p.aceptar(o),
                  onRechazar: () => p.rechazar(o),
                ),
              ),
          const SizedBox(height: 4),
          BotonSuave(texto: 'Cancelar búsqueda', onPressed: () => _cancelar(p)),
        ],
      ),
    );
  }
}

class _TarjetaOferta extends StatelessWidget {
  const _TarjetaOferta({
    required this.oferta,
    required this.ahora,
    required this.insignias,
    required this.onAceptar,
    required this.onRechazar,
  });

  final Oferta oferta;
  final DateTime ahora;
  final List<(String, IconData)> insignias;
  final VoidCallback onAceptar;
  final VoidCallback onRechazar;

  @override
  Widget build(BuildContext context) {
    final c = oferta.conductor;
    final restante = oferta.vence.difference(ahora).inSeconds.clamp(0, 25);
    final partes = c.nombre.split(' ');
    final nombreCorto = partes.length > 1
        ? '${partes.first} ${partes[1][0]}.'
        : partes.first;
    final destacada = insignias.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: VColores.blanco,
        border: Border.all(
          color: destacada ? VColores.noche : VColores.borde,
          width: destacada ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: VColores.noche.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (insignias.isNotEmpty || oferta.esContraoferta)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final (t, i) in insignias) Insignia(t, icono: i),
                  if (oferta.esContraoferta)
                    const Insignia(
                      'Contraoferta',
                      icono: Icons.swap_horiz,
                      fondo: Color(0xFFFFF1D6),
                      color: Color(0xFF8A5A00),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AvatarConductor(c),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              nombreCorto,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (c.verificado) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 16,
                              color: Color(0xFF1E88E5),
                              semanticLabel: 'Verificado',
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFFFB300),
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              '${c.calificacion.toStringAsFixed(1)} · ${c.viajes} viajes',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: VColores.grisTexto,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          PlacaPeru(c.placa),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              c.vehiculo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: VColores.grisTexto,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'S/ ${oferta.precio}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: VColores.fondo,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${oferta.minutosLlegada} min',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: VColores.noche,
                      minimumSize: const Size(0, 46),
                      side: const BorderSide(color: VColores.borde),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: onRechazar,
                    child: const Text('Rechazar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: VColores.lima,
                      foregroundColor: VColores.noche,
                      minimumSize: const Size(0, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: onAceptar,
                    child: Text('Aceptar por S/ ${oferta.precio}'),
                  ),
                ),
              ],
            ),
          ),
          LinearProgressIndicator(
            value: restante / 25,
            minHeight: 4,
            backgroundColor: VColores.fondo,
            color: restante < 8 ? const Color(0xFFFFA726) : VColores.lima,
            semanticsLabel: 'La oferta vence en $restante segundos',
          ),
        ],
      ),
    );
  }
}
