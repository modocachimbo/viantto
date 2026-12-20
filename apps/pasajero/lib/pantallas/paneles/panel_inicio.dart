import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../servicios/lugares.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';
import '../../widgets/ilustraciones.dart';
import '../../widgets/panel.dart';
import '../buscar_destino.dart';

/// Primer panel: saludo, buscador, tipo de vehículo y lugares frecuentes.
class PanelInicio extends StatelessWidget {
  const PanelInicio({super.key});

  Future<void> _buscar(BuildContext context) async {
    final pedido = context.read<Pedido>();
    final lugar = await abrirBuscador(
      context,
      titulo: pedido.esEnvio ? '¿A dónde lo llevamos?' : '¿A dónde vamos?',
    );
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
          _SelectorServicio(pedido: p),
          const SizedBox(height: 14),
          Text(
            nombre.isEmpty ? saludo : '$saludo, $nombre',
            style: const TextStyle(
              fontSize: 13,
              color: VColores.grisTexto,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            p.esEnvio ? '¿Qué enviamos hoy?' : '¿A dónde vamos hoy?',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, fontSize: 24),
          ),
          const SizedBox(height: 14),
          _Buscador(
            texto: p.esEnvio ? '¿A dónde lo llevamos?' : 'Buscar destino',
            onTap: () => _buscar(context),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Atajo(
                icono: Icons.home_rounded,
                texto: 'Casa',
                onTap: () => _guardado(context, '¿Dónde queda tu casa?'),
              ),
              const SizedBox(width: 8),
              _Atajo(
                icono: Icons.work_rounded,
                texto: 'Trabajo',
                onTap: () => _guardado(context, '¿Dónde queda tu trabajo?'),
              ),
              const SizedBox(width: 8),
              _Atajo(
                icono: Icons.school_rounded,
                texto: 'Estudios',
                onTap: () => _guardado(context, '¿Dónde estudias?'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            p.esEnvio ? 'Elige cómo enviar' : 'Elige cómo viajar',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 14),
          _TarjetaPromo(envio: p.esEnvio),
          const SizedBox(height: 10),
          for (final l in sugeridos.take(2))
            _FilaLugar(
              lugar: l,
              reciente: p.recientes.contains(l),
              onTap: () => p.elegirDestino(l),
            ),
        ],
      ),
    );
  }

  Future<void> _guardado(BuildContext context, String titulo) async {
    final pedido = context.read<Pedido>();
    final lugar = await abrirBuscador(context, titulo: titulo);
    if (lugar != null) pedido.elegirDestino(lugar);
  }
}

/// Buscador grande, como en las apps más usadas.
class _Buscador extends StatelessWidget {
  const _Buscador({required this.texto, required this.onTap});
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: texto,
    excludeSemantics: true,
    child: Material(
      color: VColores.fondo,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: VColores.noche,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.search, color: VColores.lima, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  texto,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: VColores.grisTexto,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: VColores.blanco,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule, size: 14, color: VColores.noche),
                    SizedBox(width: 4),
                    Text(
                      'Ahora',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Acceso rápido a un lugar frecuente.
class _Atajo extends StatelessWidget {
  const _Atajo({required this.icono, required this.texto, required this.onTap});
  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: VColores.blanco,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: VColores.borde),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, size: 18, color: VColores.noche),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  texto,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Tarjeta oscura que explica la idea de Viantto.
class _TarjetaPromo extends StatelessWidget {
  const _TarjetaPromo({required this.envio});
  final bool envio;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [VColores.noche, VColores.nocheClaro],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                envio ? 'Envíos al toque' : 'Tú pones el precio',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: VColores.lima,
                ),
              ),
              SizedBox(height: 4),
              Text(
                envio
                    ? 'Documentos, paquetes o tu compra de la tienda. Tú pones el precio.'
                    : 'Ofrece cuánto quieres pagar y elige a tu conductor.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: VColores.grisSobreNoche,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: VColores.blanco.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: IlustracionVehiculo(
            envio ? TipoVehiculo.moto : TipoVehiculo.mototaxi,
            ancho: 84,
          ),
        ),
      ],
    ),
  );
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

/// Pestañas de servicio arriba del panel: Viajes, Envíos y Comida.
class _SelectorServicio extends StatelessWidget {
  const _SelectorServicio({required this.pedido});
  final Pedido pedido;

  static const _iconos = {
    Servicio.viaje: Icons.local_taxi_rounded,
    Servicio.envio: Icons.inventory_2_rounded,
    Servicio.comida: Icons.restaurant_rounded,
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: VColores.fondo,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        for (final s in Servicio.values)
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Semantics(
                  selected: s == pedido.servicio,
                  button: true,
                  child: Material(
                    color: s == pedido.servicio
                        ? VColores.noche
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (s == Servicio.comida) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Pronto: pide comida de los restaurantes de Huacho.',
                              ),
                            ),
                          );
                          return;
                        }
                        pedido.elegirServicio(s);
                      },
                      child: SizedBox(
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _iconos[s],
                              size: 17,
                              color: s == pedido.servicio
                                  ? VColores.lima
                                  : VColores.noche,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                s.nombre,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: s == pedido.servicio
                                      ? VColores.blanco
                                      : VColores.noche,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (s == Servicio.comida)
                  Positioned(
                    top: -8,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: VColores.lima,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Pronto',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: VColores.noche,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}
