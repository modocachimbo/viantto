import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/pedido.dart';
import '../servicios/servicio_auth.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import '../widgets/mapa.dart';
import '../widgets/panel.dart';
import 'bienvenida.dart';
import 'paneles/panel_armar.dart';
import 'paneles/panel_buscando.dart';
import 'paneles/panel_fin.dart';
import 'paneles/panel_inicio.dart';
import 'paneles/panel_viaje.dart';
import 'seguridad.dart';

/// Pantalla principal: el mapa de fondo y un panel que cambia según el paso.
class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    final relleno = PanelAdaptable.rellenoMapa(
      context,
      fraccion: switch (p.etapa) {
        Etapa.armar => 0.74,
        Etapa.buscando => 0.62,
        Etapa.enCamino || Etapa.enViaje => 0.5,
        _ => 0.5,
      },
    );

    final Widget panel = switch (p.etapa) {
      Etapa.inicio => const PanelInicio(),
      Etapa.armar => const PanelArmar(),
      Etapa.buscando => const PanelBuscando(),
      Etapa.enCamino || Etapa.enViaje => const PanelViaje(),
      Etapa.fin => const SizedBox.shrink(),
    };

    return PopScope(
      canPop: p.etapa == Etapa.inicio,
      onPopInvokedWithResult: (hecho, _) {
        if (hecho) return;
        if (p.etapa == Etapa.armar) p.irA(Etapa.inicio);
      },
      child: Scaffold(
        drawer: const _Menu(),
        // expand: el Stack siempre ocupa toda la pantalla, aunque el panel
        // del momento no tenga tamaño (al final del viaje).
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: MapaViantto(
                origen: p.origen.punto,
                destino: p.destino?.punto,
                vehiculo: p.seguimiento?.posicionConductor,
                relleno: relleno,
              ),
            ),
            const _BarraSuperior(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (child, a) =>
                  FadeTransition(opacity: a, child: child),
              layoutBuilder: (actual, previos) =>
                  Stack(children: [...previos, ?actual]),
              child: KeyedSubtree(
                key: ValueKey(
                  p.etapa == Etapa.enViaje ? Etapa.enCamino : p.etapa,
                ),
                child: panel,
              ),
            ),
            if (p.etapa == Etapa.fin) const Positioned.fill(child: PanelFin()),
          ],
        ),
      ),
    );
  }
}

class _BarraSuperior extends StatelessWidget {
  const _BarraSuperior();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    final enViaje = p.etapa == Etapa.enCamino || p.etapa == Etapa.enViaje;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Builder(
                builder: (c) => BotonMapa(
                  icono: Icons.menu,
                  etiqueta: 'Menú',
                  onPressed: () => Scaffold.of(c).openDrawer(),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: VColores.blanco,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: VColores.noche.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const LogoViantto.horizontal(alto: 22),
              ),
              const Spacer(),
              BotonMapa(
                icono: Icons.shield_outlined,
                etiqueta: 'Seguridad',
                oscuro: true,
                onPressed: () => mostrarSeguridad(context, enViaje: enViaje),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    final u = context.watch<Sesion>().usuario;
    void pronto(String que) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$que: lo preparamos en la siguiente etapa.')),
      );
    }

    return Drawer(
      backgroundColor: VColores.blanco,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: VColores.noche,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  AvatarIniciales(
                    (u?.nombre.isNotEmpty ?? false)
                        ? u!.nombre
                              .trim()
                              .split(' ')
                              .map((s) => s.isEmpty ? '' : s[0])
                              .take(2)
                              .join()
                              .toUpperCase()
                        : 'V',
                    tamano: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u?.nombre ?? 'Pasajero',
                          style: const TextStyle(
                            color: VColores.blanco,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          u == null ? '' : '+51 ${u.telefono}',
                          style: const TextStyle(
                            color: VColores.grisSobreNoche,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _ItemMenu(Icons.history, 'Mis viajes', () => pronto('Mis viajes')),
            _ItemMenu(
              Icons.bookmark_border,
              'Lugares guardados',
              () => pronto('Lugares guardados'),
            ),
            _ItemMenu(
              Icons.favorite_border,
              'Conductores favoritos',
              () => pronto('Conductores favoritos'),
            ),
            _ItemMenu(Icons.shield_outlined, 'Seguridad', () {
              Navigator.pop(context);
              mostrarSeguridad(context, enViaje: false);
            }),
            _ItemMenu(Icons.help_outline, 'Ayuda', () => pronto('Ayuda')),
            const Divider(indent: 16, endIndent: 16),
            _ItemMenu(
              Icons.local_taxi_outlined,
              'Quiero ser conductor',
              () => pronto('Registro de conductores'),
            ),
            const Spacer(),
            _ItemMenu(Icons.logout, 'Cerrar sesión', () async {
              await context.read<ServicioAuth>().cerrarSesion();
              if (!context.mounted) return;
              context.read<Sesion>().cerrar();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const PantallaBienvenida(),
                ),
                (_) => false,
              );
            }),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Viantto · versión 0.1',
                style: TextStyle(color: VColores.grisTexto, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu(this.icono, this.texto, this.onTap);
  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icono, color: VColores.noche),
    title: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
    onTap: onTap,
    minTileHeight: 52,
  );
}
