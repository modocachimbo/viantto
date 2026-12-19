import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../config.dart';
import '../modelos.dart';

/// Todo lo que la app del pasajero necesita del servidor para un viaje.
abstract class ServicioViajes {
  /// Publica la solicitud. Devuelve su id y el PIN de seguridad que el
  /// pasajero le dirá al conductor al subir.
  Future<({String id, String pin})> crearSolicitud(SolicitudViaje solicitud);

  /// Ofertas de conductores, en vivo, ordenadas por precio.
  Stream<List<Oferta>> ofertas(String solicitudId);

  /// El pasajero sube su precio mientras espera.
  Future<void> actualizarPrecio(String solicitudId, int precio);

  Future<void> rechazarOferta(String solicitudId, Oferta oferta);

  Future<void> aceptarOferta(String solicitudId, Oferta oferta);

  /// Estado del viaje y posición del conductor, en vivo.
  Stream<SeguimientoViaje> seguimiento(String solicitudId);

  /// El pasajero confirma que ya subió al vehículo.
  Future<void> confirmarAbordaje(String solicitudId);

  Future<void> cancelar(String solicitudId, {String motivo = ''});

  Future<void> calificar(
    String solicitudId, {
    required int estrellas,
    int propina = 0,
    bool favorito = false,
  });

  factory ServicioViajes.crear() =>
      Config.usarFirebase ? ServicioViajesFirebase() : ServicioViajesDemo();
}

// ---------------------------------------------------------------------------
// Modo demo
// ---------------------------------------------------------------------------

/// Simula conductores cercanos que hacen ofertas y un viaje que avanza.
class ServicioViajesDemo implements ServicioViajes {
  final _rnd = math.Random();
  SolicitudViaje? _solicitud;
  int _precio = 0;
  final _ofertas = <Oferta>[];
  final _rechazados = <String>{};
  StreamController<List<Oferta>>? _ofertasCtrl;
  StreamController<SeguimientoViaje>? _segCtrl;
  Timer? _timerOfertas;
  Timer? _timerViaje;
  Oferta? _aceptada;
  bool _abordo = false;

  static const _conductores = <Conductor>[
    Conductor(
      id: 'c1',
      nombre: 'Jorge Ramírez',
      calificacion: 4.9,
      viajes: 1240,
      vehiculo: 'Toyota Yaris blanco',
      placa: 'ABC-123',
      tipo: TipoVehiculo.taxi,
      telefono: '987654321',
      numeroYape: '987654321',
    ),
    Conductor(
      id: 'c2',
      nombre: 'María Castillo',
      calificacion: 5.0,
      viajes: 860,
      vehiculo: 'Kia Rio plata',
      placa: 'BXD-456',
      tipo: TipoVehiculo.taxi,
      mujer: true,
      telefono: '976543210',
      numeroYape: '976543210',
      numeroPlin: '976543210',
    ),
    Conductor(
      id: 'c3',
      nombre: 'Luis Paredes',
      calificacion: 4.7,
      viajes: 430,
      vehiculo: 'Hyundai Accent azul',
      placa: 'CTR-789',
      tipo: TipoVehiculo.taxi,
      telefono: '965432109',
      numeroPlin: '965432109',
    ),
    Conductor(
      id: 'c4',
      nombre: 'Rosa Huamán',
      calificacion: 4.8,
      viajes: 2100,
      vehiculo: 'Bajaj RE rojo',
      placa: '1234-5A',
      tipo: TipoVehiculo.mototaxi,
      mujer: true,
      telefono: '954321098',
      numeroYape: '954321098',
    ),
    Conductor(
      id: 'c5',
      nombre: 'Carlos Flores',
      calificacion: 4.6,
      viajes: 980,
      vehiculo: 'TVS King amarillo',
      placa: '5678-9B',
      tipo: TipoVehiculo.mototaxi,
      telefono: '943210987',
      numeroYape: '943210987',
    ),
    Conductor(
      id: 'c6',
      nombre: 'Pedro Sánchez',
      calificacion: 4.9,
      viajes: 3120,
      vehiculo: 'Honda Wave negra',
      placa: '9012-3C',
      tipo: TipoVehiculo.moto,
      telefono: '932109876',
      numeroYape: '932109876',
    ),
    Conductor(
      id: 'c7',
      nombre: 'Ana Torres',
      calificacion: 4.8,
      viajes: 510,
      vehiculo: 'Yamaha XTZ azul',
      placa: '3456-7D',
      tipo: TipoVehiculo.moto,
      mujer: true,
      telefono: '921098765',
      numeroPlin: '921098765',
    ),
    Conductor(
      id: 'c8',
      nombre: 'Miguel Rojas',
      calificacion: 4.7,
      viajes: 340,
      vehiculo: 'Hyundai H100 blanco',
      placa: 'D4F-321',
      tipo: TipoVehiculo.carga,
      telefono: '910987654',
      numeroYape: '910987654',
    ),
    Conductor(
      id: 'c9',
      nombre: 'Julio Díaz',
      calificacion: 4.5,
      viajes: 150,
      vehiculo: 'Kia K2700 celeste',
      placa: 'F7G-852',
      tipo: TipoVehiculo.carga,
      telefono: '909876543',
      numeroYape: '909876543',
    ),
  ];

  @override
  Future<({String id, String pin})> crearSolicitud(
    SolicitudViaje solicitud,
  ) async {
    _limpiar();
    _solicitud = solicitud;
    _precio = solicitud.precio;
    _ofertasCtrl = StreamController<List<Oferta>>.broadcast(onListen: _emitir);
    _programarOferta(const Duration(seconds: 2));
    return (
      id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
      pin: (1000 + _rnd.nextInt(9000)).toString(),
    );
  }

  void _programarOferta(Duration espera) {
    _timerOfertas?.cancel();
    _timerOfertas = Timer(espera, () {
      _agregarOferta();
      _ofertas.removeWhere((o) => o.vence.isBefore(DateTime.now()));
      _emitir();
      _programarOferta(Duration(seconds: 3 + _rnd.nextInt(4)));
    });
  }

  void _agregarOferta() {
    final s = _solicitud;
    if (s == null) return;
    final soloMujeres = s.preferencias.contains(Preferencia.conductora);
    final libres = _conductores
        .where((c) => c.tipo == s.tipo)
        .where((c) => !soloMujeres || c.mujer)
        .where((c) => !_rechazados.contains(c.id))
        .where((c) => !_ofertas.any((o) => o.conductor.id == c.id))
        .toList();
    if (libres.isEmpty) return;
    final c = libres[_rnd.nextInt(libres.length)];
    // Si el precio es bajo respecto al sugerido, llegan más contraofertas.
    final km = s.origen.punto.distanciaKm(s.destino.punto) * 1.3;
    final sugerido = s.tipo.precioSugerido(km);
    final contra = _precio < sugerido
        ? _rnd.nextDouble() < 0.75
        : _rnd.nextDouble() < 0.35;
    final precio = contra ? _precio + 1 + _rnd.nextInt(3) : _precio;
    _ofertas.add(
      Oferta(
        id: '${c.id}-${DateTime.now().millisecondsSinceEpoch}',
        conductor: c,
        precio: precio,
        minutosLlegada: 2 + _rnd.nextInt(6),
        vence: DateTime.now().add(const Duration(seconds: 25)),
        esContraoferta: contra,
      ),
    );
  }

  void _emitir() {
    final lista = [..._ofertas]..sort((a, b) => a.precio.compareTo(b.precio));
    _ofertasCtrl?.add(lista);
  }

  @override
  Stream<List<Oferta>> ofertas(String solicitudId) =>
      _ofertasCtrl?.stream ?? const Stream.empty();

  @override
  Future<void> actualizarPrecio(String solicitudId, int precio) async {
    _precio = precio;
    // Las ofertas que igualaban el precio anterior se actualizan.
    for (var i = 0; i < _ofertas.length; i++) {
      final o = _ofertas[i];
      if (!o.esContraoferta || o.precio <= precio) {
        _ofertas[i] = Oferta(
          id: o.id,
          conductor: o.conductor,
          precio: math.max(o.precio, precio),
          minutosLlegada: o.minutosLlegada,
          vence: o.vence,
          esContraoferta: o.precio > precio,
        );
      }
    }
    _emitir();
    _programarOferta(const Duration(seconds: 1));
  }

  @override
  Future<void> rechazarOferta(String solicitudId, Oferta oferta) async {
    _rechazados.add(oferta.conductor.id);
    _ofertas.removeWhere((o) => o.id == oferta.id);
    _emitir();
  }

  @override
  Future<void> aceptarOferta(String solicitudId, Oferta oferta) async {
    _timerOfertas?.cancel();
    _aceptada = oferta;
    _abordo = false;
    _segCtrl = StreamController<SeguimientoViaje>.broadcast();
    _iniciarLlegada();
  }

  void _iniciarLlegada() {
    final s = _solicitud!;
    final o = _aceptada!;
    // El conductor parte a ~1 km del pasajero.
    final inicio = Coordenada(
      s.origen.punto.lat + 0.006,
      s.origen.punto.lng + 0.005,
    );
    const pasos = 20;
    var paso = 0;
    _timerViaje?.cancel();
    _timerViaje = Timer.periodic(const Duration(seconds: 1), (t) {
      paso++;
      final avance = math.min(1.0, paso / pasos);
      final pos = Coordenada.interpolar(inicio, s.origen.punto, avance);
      final min = math.max(0, (o.minutosLlegada * (1 - avance)).ceil());
      if (avance >= 1) {
        t.cancel();
        _segCtrl?.add(SeguimientoViaje(EstadoViaje.conductorLlego, pos, 0));
        if (_abordo) _iniciarViaje();
      } else {
        _segCtrl?.add(
          SeguimientoViaje(EstadoViaje.conductorEnCamino, pos, min),
        );
      }
    });
  }

  void _iniciarViaje() {
    final s = _solicitud!;
    final km = s.origen.punto.distanciaKm(s.destino.punto) * 1.3;
    final minutosTotal = math.max(3, (km * 2.5).round());
    const pasos = 25;
    var paso = 0;
    _timerViaje?.cancel();
    _segCtrl?.add(
      SeguimientoViaje(EstadoViaje.enViaje, s.origen.punto, minutosTotal),
    );
    _timerViaje = Timer.periodic(const Duration(seconds: 1), (t) {
      paso++;
      final avance = math.min(1.0, paso / pasos);
      final pos = Coordenada.interpolar(
        s.origen.punto,
        s.destino.punto,
        avance,
      );
      if (avance >= 1) {
        t.cancel();
        _segCtrl?.add(SeguimientoViaje(EstadoViaje.finalizado, pos, 0));
      } else {
        _segCtrl?.add(
          SeguimientoViaje(
            EstadoViaje.enViaje,
            pos,
            (minutosTotal * (1 - avance)).ceil(),
          ),
        );
      }
    });
  }

  @override
  Stream<SeguimientoViaje> seguimiento(String solicitudId) =>
      _segCtrl?.stream ?? const Stream.empty();

  @override
  Future<void> confirmarAbordaje(String solicitudId) async {
    _abordo = true;
    // Si el conductor ya llegó, arranca el viaje; si no, arranca al llegar.
    if (!(_timerViaje?.isActive ?? false)) _iniciarViaje();
  }

  @override
  Future<void> cancelar(String solicitudId, {String motivo = ''}) async {
    _segCtrl?.add(const SeguimientoViaje(EstadoViaje.cancelado, null, 0));
    _limpiar();
  }

  @override
  Future<void> calificar(
    String solicitudId, {
    required int estrellas,
    int propina = 0,
    bool favorito = false,
  }) async {
    _limpiar();
  }

  void _limpiar() {
    _timerOfertas?.cancel();
    _timerViaje?.cancel();
    _ofertas.clear();
    _rechazados.clear();
    _ofertasCtrl?.close();
    _segCtrl?.close();
    _ofertasCtrl = null;
    _segCtrl = null;
    _aceptada = null;
  }
}

// ---------------------------------------------------------------------------
// Firebase
// ---------------------------------------------------------------------------

/// Usa Firestore y las Cloud Functions de la carpeta /functions.
///
/// Colecciones:
///   solicitudes/{id}                 la solicitud y su estado
///   solicitudes/{id}/ofertas/{cid}   ofertas de cada conductor
///   conductores/{cid}                datos públicos del conductor
class ServicioViajesFirebase implements ServicioViajes {
  final _db = FirebaseFirestore.instance;
  final _fn = FirebaseFunctions.instanceFor(region: 'southamerica-west1');

  @override
  Future<({String id, String pin})> crearSolicitud(
    SolicitudViaje solicitud,
  ) async {
    final r = await _fn
        .httpsCallable('crearSolicitud')
        .call<Map<String, dynamic>>(solicitud.aMapa());
    return (id: r.data['id'] as String, pin: r.data['pin'] as String);
  }

  @override
  Stream<List<Oferta>> ofertas(String solicitudId) => _db
      .collection('solicitudes/$solicitudId/ofertas')
      .where('estado', isEqualTo: 'activa')
      .snapshots()
      .map((snap) {
        final ahora = DateTime.now();
        final lista =
            snap.docs
                .map((d) {
                  final m = d.data();
                  return Oferta(
                    id: d.id,
                    conductor: Conductor.deMapa(
                      m['conductorId'] as String? ?? d.id,
                      Map<String, dynamic>.from(m['conductor'] as Map? ?? {}),
                    ),
                    precio: (m['precio'] as num).toInt(),
                    minutosLlegada: (m['minutosLlegada'] as num?)?.toInt() ?? 5,
                    vence:
                        (m['vence'] as Timestamp?)?.toDate() ??
                        ahora.add(const Duration(seconds: 30)),
                    esContraoferta: m['esContraoferta'] as bool? ?? false,
                  );
                })
                .where((o) => o.vence.isAfter(ahora))
                .toList()
              ..sort((a, b) => a.precio.compareTo(b.precio));
        return lista;
      });

  @override
  Future<void> actualizarPrecio(String solicitudId, int precio) => _fn
      .httpsCallable('actualizarPrecio')
      .call({'solicitudId': solicitudId, 'precio': precio});

  @override
  Future<void> rechazarOferta(String solicitudId, Oferta oferta) => _db
      .doc('solicitudes/$solicitudId/ofertas/${oferta.id}')
      .update({'estado': 'rechazada'});

  @override
  Future<void> aceptarOferta(String solicitudId, Oferta oferta) => _fn
      .httpsCallable('aceptarOferta')
      .call({'solicitudId': solicitudId, 'ofertaId': oferta.id});

  @override
  Stream<SeguimientoViaje> seguimiento(String solicitudId) =>
      _db.doc('solicitudes/$solicitudId').snapshots().map((d) {
        final m = d.data() ?? const <String, dynamic>{};
        final estado = switch (m['estado']) {
          'aceptada' || 'en_camino' => EstadoViaje.conductorEnCamino,
          'llego' => EstadoViaje.conductorLlego,
          'en_viaje' => EstadoViaje.enViaje,
          'finalizada' => EstadoViaje.finalizado,
          'cancelada' => EstadoViaje.cancelado,
          _ => EstadoViaje.buscando,
        };
        final pos = m['posicionConductor'] is Map
            ? Coordenada.deMapa(
                Map<String, dynamic>.from(m['posicionConductor'] as Map),
              )
            : null;
        return SeguimientoViaje(
          estado,
          pos,
          (m['minutos'] as num?)?.toInt() ?? 0,
        );
      });

  @override
  Future<void> confirmarAbordaje(String solicitudId) =>
      _db.doc('solicitudes/$solicitudId').update({'pasajeroAbordo': true});

  @override
  Future<void> cancelar(String solicitudId, {String motivo = ''}) => _fn
      .httpsCallable('cancelarSolicitud')
      .call({'solicitudId': solicitudId, 'motivo': motivo});

  @override
  Future<void> calificar(
    String solicitudId, {
    required int estrellas,
    int propina = 0,
    bool favorito = false,
  }) => _fn.httpsCallable('calificarViaje').call({
    'solicitudId': solicitudId,
    'estrellas': estrellas,
    'propina': propina,
    'favorito': favorito,
  });
}
