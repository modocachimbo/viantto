import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../servicios/lugares.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';
import '../../widgets/panel.dart';
import '../buscar_destino.dart';

/// Primer panel: saludo, buscador, tipo de vehículo y lugares frecuentes.
class PanelInicio extends StatelessWidget {
  const PanelInicio({super.key});

  Future<void> _buscar(BuildContext context) async {
    final pedido = context.read<Pedido>();
    final lugar = await abrirBuscador(context, titulo: '¿A dónde vamos?');
    if (lugar != null) pedido.elegirDestino(lugar);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    final nombre = context.watch<Sesion>().usuario?.primerNombre ?? '';
    final hora = DateTime.now().hour;
    final saludo = hora < 12
        ? 'Buenos días'
        : hora < 19
        ? 'Buenas tardes'
        : 'Buenas noches';
    final sugeridos = [
      ...p.recientes,
      ...LugaresConocidos.todos
          .take(3)
          .where((l) => !p.recientes.any((r) => r.nombre == l.nombre)),
    ].take(4);

    return PanelAdaptable(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            nombre.isEmpty ? saludo : '$saludo, $nombre',
            style: const TextStyle(fontSize: 13, color: VColores.grisTexto),
          ),
          const SizedBox(height: 2),
          Text(
            '¿A dónde vamos hoy?',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, fontSize: 24),
          ),
          const SizedBox(height: 16),
          Material(
            color: VColores.fondo,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _buscar(context),
              child: const SizedBox(
                height: 56,
                child: Row(
                  children: [
                    SizedBox(width: 16),
                    Icon(Icons.search, color: VColores.noche),
                    SizedBox(width: 12),
                    Text(
                      'Buscar destino',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: VColores.grisTexto,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final t in TipoVehiculo.values) ...[
                if (t != TipoVehiculo.values.first) const SizedBox(width: 8),
                Expanded(
                  child: TarjetaVehiculo(
                    tipo: t,
                    activa: t == p.tipo,
                    onTap: () {
                      p.elegirTipo(t);
                      _buscar(context);
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          for (final l in sugeridos)
            _FilaLugar(
              lugar: l,
              reciente: p.recientes.contains(l),
              onTap: () => p.elegirDestino(l),
            ),
        ],
      ),
    );
  }
}

class _FilaLugar extends StatelessWidget {
  const _FilaLugar({
    required this.lugar,
    required this.reciente,
    required this.onTap,
  });
  final Lugar lugar;
  final bool reciente;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final km =
        LugaresConocidos.miUbicacion.punto.distanciaKm(lugar.punto) * 1.3;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: VColores.fondo,
                shape: BoxShape.circle,
              ),
              child: Icon(
                reciente ? Icons.history : Icons.place_outlined,
                size: 18,
                color: VColores.noche,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lugar.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${reciente ? 'Reciente' : lugar.detalle} · ${km.toStringAsFixed(1)} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
      ),
    );
  }
}
