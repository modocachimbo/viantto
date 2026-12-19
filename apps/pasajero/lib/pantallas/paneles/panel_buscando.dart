import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';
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
    required this.onAceptar,
    required this.onRechazar,
  });

  final Oferta oferta;
  final DateTime ahora;
  final VoidCallback onAceptar;
  final VoidCallback onRechazar;

  @override
  Widget build(BuildContext context) {
    final c = oferta.conductor;
    final restante = oferta.vence.difference(ahora).inSeconds.clamp(0, 25);
    final etiquetas = [
      if (!oferta.esContraoferta) 'Acepta tu precio' else 'Contraoferta',
      if (c.verificado) 'Verificado',
      if (c.mujer) 'Conductora',
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: oferta.esContraoferta ? VColores.borde : VColores.noche,
          width: oferta.esContraoferta ? 1 : 2,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AvatarIniciales(c.iniciales),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${c.nombre.split(' ').first} ${c.nombre.split(' ').length > 1 ? '${c.nombre.split(' ')[1][0]}.' : ''} · ★ ${c.calificacion.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${c.vehiculo} · ${c.placa}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: VColores.grisTexto,
                        ),
                      ),
                      Text(
                        etiquetas.join(' · '),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: VColores.exito,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'S/ ${oferta.precio}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${oferta.minutosLlegada} min',
                      style: const TextStyle(
                        fontSize: 12,
                        color: VColores.grisTexto,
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
                      minimumSize: const Size(0, 44),
                      side: const BorderSide(color: VColores.borde),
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
                      minimumSize: const Size(0, 44),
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
            minHeight: 3,
            backgroundColor: VColores.fondo,
            color: restante < 8 ? const Color(0xFFFFA726) : VColores.lima,
            semanticsLabel: 'La oferta vence en $restante segundos',
          ),
        ],
      ),
    );
  }
}
