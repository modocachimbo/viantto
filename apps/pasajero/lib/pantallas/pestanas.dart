import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/pedido.dart';
import '../modelos.dart';
import '../servicios/servicio_auth.dart';
import '../tema.dart';
import '../widgets/ilustraciones.dart';
import 'bienvenida.dart';
import 'seguridad.dart';

/// Cabecera oscura que comparten las pestañas Viajes, Pagos y Perfil.
class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.titulo, required this.subtitulo, this.extra});
  final String titulo;
  final String subtitulo;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      color: VColores.noche,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: VColores.blanco,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitulo,
              style: const TextStyle(
                fontSize: 13,
                color: VColores.grisSobreNoche,
              ),
            ),
            if (extra != null) ...[const SizedBox(height: 16), extra!],
          ],
        ),
      ),
    ),
  );
}

/// Contenido centrado con ancho máximo, para que en tablet no se estire.
class _Cuerpo extends StatelessWidget {
  const _Cuerpo({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

void _pronto(BuildContext context, String que) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$que: lo preparamos en la siguiente etapa.')),
  );
}

class PestanaViajes extends StatelessWidget {
  const PestanaViajes({super.key});

  @override
  Widget build(BuildContext context) {
    final recientes = context.watch<Pedido>().recientes;
    return ColoredBox(
      color: VColores.fondo,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _Cabecera(
            titulo: 'Mis viajes',
            subtitulo: 'Tus viajes y los lugares a los que fuiste.',
          ),
          _Cuerpo(
            children: [
              if (recientes.isEmpty)
                const _Vacio(
                  tipo: TipoVehiculo.taxi,
                  titulo: 'Aún no tienes viajes',
                  texto:
                      'Cuando hagas tu primer viaje, lo verás aquí con su '
                      'precio, conductor y recibo.',
                )
              else ...[
                const Text(
                  'Destinos recientes',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (final l in recientes)
                  _Tarjeta(
                    icono: Icons.history,
                    titulo: l.nombre,
                    texto: l.detalle,
                    onTap: () => context.read<Pedido>().elegirDestino(l),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class PestanaPagos extends StatelessWidget {
  const PestanaPagos({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    Widget metodo(MetodoPago m, Color color, String letra, String texto) =>
        _Tarjeta(
          marca: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              letra,
              style: const TextStyle(
                color: VColores.blanco,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          titulo: m.nombre,
          texto: texto,
          activo: p.pago == m,
          onTap: () => p.elegirPago(m),
        );

    return ColoredBox(
      color: VColores.fondo,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _Cabecera(
            titulo: 'Pagos',
            subtitulo: 'Pagas directo al conductor: efectivo, Yape o Plin.',
          ),
          _Cuerpo(
            children: [
              const Text(
                'Tu forma de pago preferida',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              metodo(
                MetodoPago.efectivo,
                VColores.exito,
                'S/',
                'Paga al bajar. Lleva sencillo.',
              ),
              metodo(
                MetodoPago.yape,
                const Color(0xFF742284),
                'Y',
                'Escaneas el QR del conductor al final.',
              ),
              metodo(
                MetodoPago.plin,
                const Color(0xFF00A6B8),
                'P',
                'Escaneas el QR del conductor al final.',
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VColores.limaSuave,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: VColores.exito, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Yape y Plin se pueden pagar entre sí: usa la app '
                        'que tengas, aunque el conductor tenga la otra.',
                        style: TextStyle(fontSize: 12.5, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PestanaPerfil extends StatelessWidget {
  const PestanaPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    final u = context.watch<Sesion>().usuario;
    final iniciales = (u?.nombre.trim().isNotEmpty ?? false)
        ? u!.nombre
              .trim()
              .split(' ')
              .where((s) => s.isNotEmpty)
              .map((s) => s[0])
              .take(2)
              .join()
              .toUpperCase()
        : 'V';

    return ColoredBox(
      color: VColores.fondo,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Cabecera(
            titulo: u?.nombre ?? 'Pasajero',
            subtitulo: u == null ? '' : '+51 ${u.telefono}',
            extra: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: VColores.lima,
                    shape: BoxShape.circle,
                    border: Border.all(color: VColores.blanco, width: 3),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    iniciales,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: VColores.noche,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const _Dato('5.0', 'Calificación'),
                const SizedBox(width: 8),
                const _Dato('Nuevo', 'Pasajero'),
              ],
            ),
          ),
          _Cuerpo(
            children: [
              _Tarjeta(
                icono: Icons.bookmark_border,
                titulo: 'Lugares guardados',
                texto: 'Casa, trabajo y tus favoritos',
                onTap: () => _pronto(context, 'Lugares guardados'),
              ),
              _Tarjeta(
                icono: Icons.favorite_border,
                titulo: 'Conductores favoritos',
                texto: 'Vuelve a viajar con quien te gustó',
                onTap: () => _pronto(context, 'Conductores favoritos'),
              ),
              _Tarjeta(
                icono: Icons.shield_outlined,
                titulo: 'Seguridad',
                texto: 'Botón SOS, contactos y compartir viaje',
                onTap: () => mostrarSeguridad(context, enViaje: false),
              ),
              _Tarjeta(
                icono: Icons.help_outline,
                titulo: 'Ayuda',
                texto: 'Preguntas frecuentes y soporte',
                onTap: () => _pronto(context, 'Ayuda'),
              ),
              const SizedBox(height: 8),
              _TarjetaConductor(
                onTap: () => _pronto(context, 'Registro de conductores'),
              ),
              const SizedBox(height: 8),
              _Tarjeta(
                icono: Icons.logout,
                titulo: 'Cerrar sesión',
                onTap: () async {
                  await context.read<ServicioAuth>().cerrarSesion();
                  if (!context.mounted) return;
                  context.read<Sesion>().cerrar();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const PantallaBienvenida(),
                    ),
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Viantto · versión 0.2',
                textAlign: TextAlign.center,
                style: TextStyle(color: VColores.grisTexto, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.valor, this.etiqueta);
  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: VColores.blanco.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valor,
          style: const TextStyle(
            color: VColores.lima,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        Text(
          etiqueta,
          style: const TextStyle(color: VColores.grisSobreNoche, fontSize: 11),
        ),
      ],
    ),
  );
}

/// Fila blanca con ícono, título y texto.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.titulo,
    required this.onTap,
    this.icono,
    this.marca,
    this.texto,
    this.activo = false,
  });
  final IconData? icono;
  final Widget? marca;
  final String titulo;
  final String? texto;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: VColores.blanco,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: activo ? VColores.noche : VColores.blanco,
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              marca ??
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: VColores.fondo,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icono, color: VColores.noche, size: 22),
                  ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (texto != null && texto!.isNotEmpty)
                      Text(
                        texto!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: VColores.grisTexto,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                activo ? Icons.check_circle : Icons.chevron_right,
                color: activo ? VColores.exito : VColores.gris,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Invitación a manejar con Viantto.
class _TarjetaConductor extends StatelessWidget {
  const _TarjetaConductor({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: VColores.noche,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Maneja con Viantto',
                    style: TextStyle(
                      color: VColores.lima,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Taxi, mototaxi, moto o carga. Los primeros 3 meses '
                    'son gratis.',
                    style: TextStyle(
                      color: VColores.grisSobreNoche,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            IlustracionVehiculo(TipoVehiculo.taxi, ancho: 80),
          ],
        ),
      ),
    ),
  );
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.tipo, required this.titulo, required this.texto});
  final TipoVehiculo tipo;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: VColores.limaSuave,
            shape: BoxShape.circle,
          ),
          child: IlustracionVehiculo(tipo, ancho: 96),
        ),
        const SizedBox(height: 16),
        Text(
          titulo,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(color: VColores.grisTexto, height: 1.4),
        ),
      ],
    ),
  );
}
