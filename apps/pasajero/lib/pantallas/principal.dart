import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/pedido.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import '../widgets/mapa.dart';
import '../widgets/panel.dart';
import 'paneles/panel_armar.dart';
import 'paneles/panel_buscando.dart';
import 'paneles/panel_fin.dart';
import 'paneles/panel_inicio.dart';
import 'paneles/panel_viaje.dart';
import 'pestanas.dart';
import 'seguridad.dart';

/// Pantalla principal: el mapa de fondo y un panel que cambia según el paso.
/// Abajo, la barra con Inicio, Viajes, Pagos y Perfil.
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    // La barra de abajo solo se ve antes de pedir; durante un viaje
    // la pantalla es solo para el viaje.
    final conBarra = p.etapa == Etapa.inicio;
    // Al pedir un viaje desde otra pestaña, se vuelve a Inicio.
    if (!conBarra) _pestana = 0;
    final pestana = _pestana;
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

    final mapa = Stack(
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
            key: ValueKey(p.etapa == Etapa.enViaje ? Etapa.enCamino : p.etapa),
            child: panel,
          ),
        ),
        if (p.etapa == Etapa.fin) const Positioned.fill(child: PanelFin()),
      ],
    );

    return PopScope(
      canPop: p.etapa == Etapa.inicio && pestana == 0,
      onPopInvokedWithResult: (hecho, _) {
        if (hecho) return;
        if (pestana != 0) setState(() => _pestana = 0);
        if (p.etapa == Etapa.armar) p.irA(Etapa.inicio);
      },
      child: Scaffold(
        // expand: el Stack siempre ocupa toda la pantalla, aunque el panel
        // del momento no tenga tamaño (al final del viaje).
        body: switch (pestana) {
          1 => const PestanaViajes(),
          2 => const PestanaPagos(),
          3 => const PestanaPerfil(),
          _ => mapa,
        },
        bottomNavigationBar: conBarra
            ? NavigationBarTheme(
                data: NavigationBarThemeData(
                  backgroundColor: VColores.noche,
                  indicatorColor: VColores.lima,
                  height: 68,
                  labelTextStyle: WidgetStateProperty.resolveWith(
                    (e) => TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: e.contains(WidgetState.selected)
                          ? VColores.lima
                          : VColores.grisSobreNoche,
                    ),
                  ),
                  iconTheme: WidgetStateProperty.resolveWith(
                    (e) => IconThemeData(
                      color: e.contains(WidgetState.selected)
                          ? VColores.noche
                          : VColores.grisSobreNoche,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: pestana,
                  onDestinationSelected: (i) => setState(() => _pestana = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Inicio',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: 'Actividad',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      selectedIcon: Icon(Icons.account_balance_wallet),
                      label: 'Pagos',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: 'Perfil',
                    ),
                  ],
                ),
              )
            : null,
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: VColores.noche,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: VColores.noche.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const LogoViantto.horizontal(alto: 22, claro: true),
              ),
              const Spacer(),
              BotonMapa(
                icono: Icons.shield_outlined,
                etiqueta: 'Seguridad',
                onPressed: () => mostrarSeguridad(context, enViaje: enViaje),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
