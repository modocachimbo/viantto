import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';
import '../../widgets/ilustraciones.dart';
import '../../widgets/panel.dart';
import '../seguridad.dart';

/// Conductor en camino y viaje en curso.
class PanelViaje extends StatelessWidget {
  const PanelViaje({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    final o = p.aceptada;
    if (o == null) return const SizedBox.shrink();
    final c = o.conductor;
    final s = p.seguimiento;
    final estado = s?.estado ?? EstadoViaje.conductorEnCamino;
    final minutos = s?.minutos ?? o.minutosLlegada;

    final envio = p.esEnvio;
    final (etiqueta, titulo) = switch (estado) {
      EstadoViaje.conductorLlego => (
        'Tu conductor llegó',
        envio ? 'Entrégale el paquete y el PIN' : 'Dale el PIN y sube',
      ),
      EstadoViaje.enViaje => (
        envio
            ? 'Llevando tu envío a ${p.destino?.nombre ?? ''}'
            : 'En viaje a ${p.destino?.nombre ?? ''}',
        envio ? 'Se entrega en $minutos min' : 'Llegas en $minutos min',
      ),
      _ => ('Tu conductor llega en', '$minutos min · dale el PIN'),
    };
    final enViaje = estado == EstadoViaje.enViaje;

    return PanelAdaptable(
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
                      etiqueta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: VColores.grisTexto,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (!enViaje)
                Semantics(
                  label: 'PIN de seguridad ${p.pin.split('').join(' ')}',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: VColores.noche,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'PIN',
                          style: TextStyle(
                            fontSize: 10,
                            color: VColores.grisSobreNoche,
                          ),
                        ),
                        Text(
                          p.pin,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                            color: VColores.lima,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: VColores.fondo,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                AvatarConductor(c),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '★ ${c.calificacion.toStringAsFixed(1)} · ${c.viajes} viajes · ${c.vehiculo}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: VColores.grisTexto,
                        ),
                      ),
                      const SizedBox(height: 4),
                      PlacaPeru(c.placa, grande: true),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'S/ ${o.precio}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      p.pago.nombre,
                      style: const TextStyle(
                        fontSize: 11,
                        color: VColores.grisTexto,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Accion(
                Icons.call_outlined,
                'Llamar',
                () => abrirEnlace(context, Uri.parse('tel:${c.telefono}')),
              ),
              const SizedBox(width: 8),
              _Accion(
                Icons.chat_outlined,
                'Mensaje',
                () => abrirEnlace(context, Uri.parse('sms:${c.telefono}')),
              ),
              const SizedBox(width: 8),
              _Accion(
                Icons.share_outlined,
                'Compartir',
                () => abrirEnlace(
                  context,
                  Uri.https('wa.me', '/', {'text': textoCompartirViaje(p)}),
                ),
              ),
              const SizedBox(width: 8),
              _Accion(
                Icons.warning_amber_rounded,
                'SOS',
                () => mostrarSeguridad(context, enViaje: true),
                peligro: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!enViaje && !p.abordo)
            BotonPrimario(
              texto: p.esEnvio
                  ? 'Ya entregué el paquete'
                  : 'Ya subí al vehículo',
              onPressed: p.confirmarAbordaje,
            ),
          if (!enViaje && p.abordo)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Listo. El viaje empieza cuando el conductor llegue.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VColores.grisTexto,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (!enViaje && !p.abordo) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                final si = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: const Text('¿Cancelar el viaje?'),
                    content: const Text(
                      'Cancelar seguido puede bajar tu calificación.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(d, false),
                        child: const Text('No'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(d, true),
                        child: const Text('Sí, cancelar'),
                      ),
                    ],
                  ),
                );
                if (si ?? false) await p.cancelar();
              },
              child: const Text(
                'Cancelar viaje',
                style: TextStyle(color: VColores.peligro),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Accion extends StatelessWidget {
  const _Accion(this.icono, this.texto, this.onTap, {this.peligro = false});
  final IconData icono;
  final String texto;
  final VoidCallback onTap;
  final bool peligro;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: peligro ? VColores.peligro : VColores.fondo,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icono,
                size: 22,
                color: peligro ? VColores.blanco : VColores.noche,
              ),
              const SizedBox(height: 4),
              Text(
                texto,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: peligro ? VColores.blanco : VColores.noche,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
