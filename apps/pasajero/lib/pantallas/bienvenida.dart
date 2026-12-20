import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../estado/pedido.dart';
import '../modelos.dart';
import '../servicios/servicio_auth.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import '../widgets/ilustraciones.dart';
import 'principal.dart';

/// Contenido centrado y con ancho máximo, para que en tablet no se estire.
class _Centrado extends StatelessWidget {
  const _Centrado({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: child,
    ),
  );
}

/// Tres pantallas de presentación y el botón para empezar.
class PantallaBienvenida extends StatefulWidget {
  const PantallaBienvenida({super.key});

  @override
  State<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends State<PantallaBienvenida> {
  final _paginas = PageController();
  int _actual = 0;

  static const _diapositivas = [
    (
      Icons.handshake_outlined,
      'Tú pones el precio',
      'Ofrece lo que te parece justo. Los conductores aceptan o te hacen una contraoferta.',
    ),
    (
      Icons.two_wheeler_outlined,
      'Taxi, mototaxi, moto o carga',
      'Elige el vehículo que necesitas en Huacho, Huaura y alrededores.',
    ),
    (
      Icons.qr_code_2_outlined,
      'Paga como quieras',
      'En efectivo, con Yape o con Plin, directo al conductor. Sin comisiones escondidas.',
    ),
  ];

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _empezar() => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const PantallaTelefono()));

  @override
  Widget build(BuildContext context) {
    final ultima = _actual == _diapositivas.length - 1;
    return Scaffold(
      backgroundColor: VColores.noche,
      body: SafeArea(
        child: _Centrado(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    const LogoViantto.horizontal(alto: 26, claro: true),
                    const Spacer(),
                    if (!ultima)
                      TextButton(
                        onPressed: _empezar,
                        child: const Text(
                          'Saltar',
                          style: TextStyle(color: VColores.grisSobreNoche),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _paginas,
                    itemCount: _diapositivas.length,
                    onPageChanged: (i) => setState(() => _actual = i),
                    itemBuilder: (_, i) {
                      final (icono, titulo, texto) = _diapositivas[i];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (i == 1)
                            const _Vehiculos()
                          else
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                color: VColores.nocheClaro,
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: Icon(
                                icono,
                                size: 72,
                                color: VColores.lima,
                              ),
                            ),
                          const SizedBox(height: 36),
                          Text(
                            titulo,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: VColores.blanco,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            texto,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: VColores.grisSobreNoche,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _diapositivas.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _actual ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _actual
                              ? VColores.lima
                              : VColores.nocheBorde,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                BotonPrimario(
                  texto: ultima ? 'Empezar' : 'Siguiente',
                  onPressed: ultima
                      ? _empezar
                      : () => _paginas.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Paso 1 del ingreso: número de celular.
class PantallaTelefono extends StatefulWidget {
  const PantallaTelefono({super.key});

  @override
  State<PantallaTelefono> createState() => _PantallaTelefonoState();
}

class _PantallaTelefonoState extends State<PantallaTelefono> {
  final _ctrl = TextEditingController();
  bool _enviando = false;
  String? _error;

  bool get _valido => RegExp(r'^9\d{8}$').hasMatch(_ctrl.text);

  Future<void> _enviar() async {
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await context.read<ServicioAuth>().enviarCodigo(_ctrl.text);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PantallaCodigo(celular: _ctrl.text),
        ),
      );
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'No pudimos enviar el código. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: _Centrado(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                '¿Cuál es tu número?',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Te enviaremos un código por SMS para confirmar que es tuyo.',
                style: TextStyle(color: VColores.grisTexto, height: 1.4),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _ctrl,
                autofocus: true,
                keyboardType: TextInputType.phone,
                maxLength: 9,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
                decoration: InputDecoration(
                  labelText: 'Celular',
                  counterText: '',
                  errorText: _error,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 16, right: 8),
                    child: Text(
                      '🇵🇪 +51',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 0),
                  hintText: '987 654 321',
                ),
              ),
              const SizedBox(height: 24),
              BotonPrimario(
                texto: 'Enviar código',
                cargando: _enviando,
                onPressed: _valido ? _enviar : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Al continuar aceptas los Términos y la Política de privacidad de Viantto.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: VColores.grisTexto),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paso 2: código de 6 dígitos.
class PantallaCodigo extends StatefulWidget {
  const PantallaCodigo({super.key, required this.celular});
  final String celular;

  @override
  State<PantallaCodigo> createState() => _PantallaCodigoState();
}

class _PantallaCodigoState extends State<PantallaCodigo> {
  final _ctrl = TextEditingController();
  bool _verificando = false;
  String? _error;

  Future<void> _verificar() async {
    setState(() {
      _verificando = true;
      _error = null;
    });
    try {
      final u = await context.read<ServicioAuth>().verificarCodigo(_ctrl.text);
      if (!mounted) return;
      if (u.nombre.isEmpty) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const PantallaNombre()));
      } else {
        _entrar(context, u);
      }
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'El código no es correcto o ya venció.');
    } finally {
      if (mounted) setState(() => _verificando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: _Centrado(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Escribe el código',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Lo enviamos al +51 ${widget.celular}.'
                '${Config.usarFirebase ? '' : '\nModo demo: usa ${Config.codigoDemo}.'}',
                style: const TextStyle(color: VColores.grisTexto, height: 1.4),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _ctrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) {
                  setState(() {});
                  if (v.length == 6) _verificar();
                },
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 12,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  errorText: _error,
                  hintText: '······',
                  labelText: 'Código',
                ),
              ),
              const SizedBox(height: 24),
              BotonPrimario(
                texto: 'Confirmar',
                cargando: _verificando,
                onPressed: _ctrl.text.length == 6 ? _verificar : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paso 3 (solo la primera vez): nombre.
class PantallaNombre extends StatefulWidget {
  const PantallaNombre({super.key});

  @override
  State<PantallaNombre> createState() => _PantallaNombreState();
}

class _PantallaNombreState extends State<PantallaNombre> {
  final _ctrl = TextEditingController();
  bool _guardando = false;

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final u = await context.read<ServicioAuth>().guardarNombre(
      _ctrl.text.trim(),
    );
    if (!mounted) return;
    _entrar(context, u);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: _Centrado(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                '¿Cómo te llamas?',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Así te verá el conductor.',
                style: TextStyle(color: VColores.grisTexto),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _ctrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nombre y apellido',
                ),
              ),
              const SizedBox(height: 24),
              BotonPrimario(
                texto: 'Listo',
                cargando: _guardando,
                onPressed: _ctrl.text.trim().length >= 2 ? _guardar : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _entrar(BuildContext context, Usuario u) {
  context.read<Sesion>().abrir(u);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const PantallaPrincipal()),
    (_) => false,
  );
}

/// Los cuatro vehículos de Viantto, dibujados.
class _Vehiculos extends StatelessWidget {
  const _Vehiculos();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: VColores.nocheClaro,
      borderRadius: BorderRadius.circular(36),
    ),
    child: Column(
      children: [
        for (final fila in const [
          [TipoVehiculo.taxi, TipoVehiculo.mototaxi],
          [TipoVehiculo.moto, TipoVehiculo.carga],
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final t in fila)
                Container(
                  margin: const EdgeInsets.all(5),
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                  decoration: BoxDecoration(
                    color: VColores.blanco,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      IlustracionVehiculo(t, ancho: 92),
                      const SizedBox(height: 4),
                      Text(
                        t.nombre,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: VColores.noche,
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
