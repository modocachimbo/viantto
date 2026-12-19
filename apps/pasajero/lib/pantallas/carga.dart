import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/pedido.dart';
import '../servicios/servicio_auth.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import 'bienvenida.dart';
import 'principal.dart';

/// Pantalla de carga: logo, slogan y barra de progreso.
/// Mientras se ve, revisa si hay sesión abierta.
class PantallaCarga extends StatefulWidget {
  const PantallaCarga({super.key});

  @override
  State<PantallaCarga> createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  late final Animation<double> _logo = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0, 0.45, curve: Curves.easeOutBack),
  );
  late final Animation<double> _barra = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.2, 1, curve: Curves.easeInOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_anim.isAnimating || _anim.isCompleted) return;
    if (MediaQuery.of(context).disableAnimations) {
      _anim.value = 1;
    } else {
      _anim.forward();
    }
    _continuar();
  }

  Future<void> _continuar() async {
    final auth = context.read<ServicioAuth>();
    final sesion = context.read<Sesion>();
    final espera = Future<void>.delayed(const Duration(milliseconds: 2400));
    final usuario = await auth.usuarioActual();
    await espera;
    if (!mounted) return;
    final destino = (usuario != null && usuario.nombre.isNotEmpty)
        ? const PantallaPrincipal()
        : const PantallaBienvenida();
    if (usuario != null && usuario.nombre.isNotEmpty) sesion.abrir(usuario);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => destino,
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return Scaffold(
      backgroundColor: VColores.noche,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween(begin: 0.7, end: 1.0).animate(_logo),
                    child: FadeTransition(
                      opacity: _logo,
                      child: LogoViantto.vertical(
                        alto: tablet ? 200 : 150,
                        claro: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 48,
              child: Column(
                children: [
                  SizedBox(
                    width: 160,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: AnimatedBuilder(
                        animation: _barra,
                        builder: (_, _) => LinearProgressIndicator(
                          value: _barra.value,
                          minHeight: 6,
                          backgroundColor: VColores.nocheBorde,
                          color: VColores.lima,
                          semanticsLabel: 'Cargando',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Huacho · Huaura',
                    style: TextStyle(
                      color: VColores.gris,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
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
