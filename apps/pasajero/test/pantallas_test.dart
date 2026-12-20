import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:viantto_pasajero/estado/pedido.dart';
import 'package:viantto_pasajero/modelos.dart';
import 'package:viantto_pasajero/pantallas/principal.dart';
import 'package:viantto_pasajero/servicios/lugares.dart';
import 'package:viantto_pasajero/servicios/servicio_auth.dart';
import 'package:viantto_pasajero/servicios/servicio_viajes.dart';

const _conductor = Conductor(
  id: 'c1',
  nombre: 'Jorge Ramírez',
  calificacion: 4.9,
  viajes: 10,
  vehiculo: 'Toyota Yaris blanco',
  placa: 'ABC-123',
  tipo: TipoVehiculo.taxi,
  numeroYape: '987654321',
);

Widget _app(Pedido p, Size tamano) => MediaQuery(
  data: MediaQueryData(size: tamano),
  child: MultiProvider(
    providers: [
      Provider<ServicioAuth>(create: (_) => ServicioAuthDemo()),
      ChangeNotifierProvider(create: (_) => Sesion()),
      ChangeNotifierProvider.value(value: p),
    ],
    child: const MaterialApp(home: PantallaPrincipal()),
  ),
);

Pedido _pedidoEn(Etapa etapa) {
  final p = Pedido(ServicioViajesDemo());
  p.destino = LugaresConocidos.todos[1];
  p.pago = MetodoPago.yape;
  p.aceptada = Oferta(
    id: 'o1',
    conductor: _conductor,
    precio: 7,
    minutosLlegada: 3,
    vence: DateTime.now().add(const Duration(seconds: 20)),
    esContraoferta: false,
  );
  p.pin = '1234';
  p.seguimiento = SeguimientoViaje(EstadoViaje.finalizado, p.destino!.punto, 0);
  p.etapa = etapa;
  return p;
}

void main() {
  for (final tamano in const [Size(390, 844), Size(1024, 768)]) {
    for (final etapa in Etapa.values) {
      testWidgets('Pantalla principal en $etapa a $tamano', (t) async {
        t.view.physicalSize = tamano;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(_app(_pedidoEn(etapa), tamano));
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull);
      });
    }
  }

  for (final tamano in const [Size(390, 844), Size(1024, 768)]) {
    for (final etapa in const [Etapa.inicio, Etapa.armar, Etapa.enCamino]) {
      testWidgets('Envío en $etapa a $tamano', (t) async {
        t.view.physicalSize = tamano;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final p = _pedidoEn(etapa)..servicio = Servicio.envio;
        await t.pumpWidget(_app(p, tamano));
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull);
      });
    }
  }

  test('Un envío pide el celular de quien recibe', () async {
    final p = Pedido(ServicioViajesDemo())
      ..elegirServicio(Servicio.envio)
      ..destino = LugaresConocidos.todos[1];
    expect(p.tipo, TipoVehiculo.moto);
    p.recibeTelefono = '12345';
    await p.buscarConductor();
    expect(p.error, isNotNull);
    expect(p.etapa, isNot(Etapa.buscando));
  });

  testWidgets('Pestañas Viajes, Pagos y Perfil', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(_pedidoEn(Etapa.inicio), const Size(390, 844)));
    for (final (pestana, texto) in const [
      ('Actividad', 'Mi actividad'),
      ('Pagos', 'Tu forma de pago preferida'),
      ('Perfil', 'Cerrar sesión'),
    ]) {
      await t.tap(find.text(pestana));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text(texto), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });

  test('Precio sugerido respeta el mínimo', () {
    expect(TipoVehiculo.taxi.precioSugerido(0), TipoVehiculo.taxi.minimo);
    expect(TipoVehiculo.taxi.precioSugerido(4), 8);
  });
}
