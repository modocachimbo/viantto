import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../estado/pedido.dart';
import '../tema.dart';

Future<void> abrirEnlace(BuildContext context, Uri uri) async {
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir en este dispositivo.')),
    );
  }
}

/// Texto para compartir el viaje por WhatsApp.
String textoCompartirViaje(Pedido p) {
  final c = p.aceptada?.conductor;
  final destino = p.destino?.nombre ?? '';
  return 'Estoy viajando con Viantto a $destino. '
      '${c == null ? '' : 'Conductor: ${c.nombre}, ${c.vehiculo}, placa ${c.placa}. '}'
      'Te aviso al llegar.';
}

/// Centro de seguridad: emergencias y compartir el viaje.
Future<void> mostrarSeguridad(BuildContext context, {required bool enViaje}) {
  final p = context.read<Pedido>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: VColores.blanco,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Tu seguridad',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Todos los conductores pasan verificación de DNI, licencia y SOAT.',
              style: TextStyle(color: VColores.grisTexto),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: VColores.peligro,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                onPressed: () =>
                    abrirEnlace(c, Uri.parse('tel:${Config.policia}')),
                icon: const Icon(Icons.sos),
                label: const Text('Llamar a la Policía (${Config.policia})'),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () =>
                        abrirEnlace(c, Uri.parse('tel:${Config.samu}')),
                    child: const Text('SAMU ${Config.samu}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () =>
                        abrirEnlace(c, Uri.parse('tel:${Config.bomberos}')),
                    child: const Text('Bomberos ${Config.bomberos}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.share_location, color: VColores.noche),
              title: const Text(
                'Compartir mi viaje por WhatsApp',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                enViaje
                    ? 'Envía los datos del conductor y tu destino'
                    : 'Disponible cuando estés en un viaje',
              ),
              enabled: enViaje,
              onTap: () => abrirEnlace(
                c,
                Uri.https('wa.me', '/', {'text': textoCompartirViaje(p)}),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
