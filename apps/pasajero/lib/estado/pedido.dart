import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../modelos.dart';
import '../servicios/lugares.dart';
import '../servicios/servicio_viajes.dart';

/// En qué paso está el pasajero.
enum Etapa { inicio, armar, buscando, enCamino, enViaje, fin }

/// Estado del viaje que el pasajero está armando o haciendo.
class Pedido extends ChangeNotifier {
  Pedido(this._servicio);

  final ServicioViajes _servicio;

  Etapa etapa = Etapa.inicio;
  Lugar origen = LugaresConocidos.miUbicacion;
  Lugar? destino;
  TipoVehiculo tipo = TipoVehiculo.taxi;
  int precio = 6;
  MetodoPago pago = MetodoPago.efectivo;
  final Set<Preferencia> preferencias = {};
  String comentario = '';

  /// Viaje de personas o envío de cosas.
  Servicio servicio = Servicio.viaje;
  TipoPaquete paquete = TipoPaquete.pequeno;
  String recibeNombre = '';
  String recibeTelefono = '';

  bool get esEnvio => servicio == Servicio.envio;

  String? solicitudId;
  List<Oferta> ofertas = const [];
  Oferta? aceptada;
  SeguimientoViaje? seguimiento;
  String pin = '';
  bool abordo = false;
  bool cargando = false;
  String? error;

  /// Lugares usados hace poco (los guarda en memoria por ahora).
  final List<Lugar> recientes = [];

  StreamSubscription<List<Oferta>>? _subOfertas;
  StreamSubscription<SeguimientoViaje>? _subSeg;

  double get distanciaKm =>
      destino == null ? 0 : origen.punto.distanciaKm(destino!.punto) * 1.3;

  int get minutosEstimados => math.max(3, (distanciaKm * 2.5).round());

  int get sugerido => tipo.precioSugerido(distanciaKm);

  /// Bajo, justo o alto, comparado con el precio sugerido.
  String get consejoPrecio {
    if (destino == null) return 'Elige tu destino para ver el precio sugerido';
    if (precio < sugerido - 1) {
      return 'Precio bajo: puede que tarden en aceptar';
    }
    if (precio > sugerido + 2) return 'Precio alto: te aceptarán al toque';
    return 'Precio justo: los conductores aceptan rápido';
  }

  void irA(Etapa e) {
    etapa = e;
    notifyListeners();
  }

  void elegirServicio(Servicio s) {
    if (s == Servicio.comida) return; // Llega en una siguiente etapa.
    servicio = s;
    // Para envíos la moto es lo más rápido y barato.
    if (s == Servicio.envio && tipo == TipoVehiculo.taxi) {
      tipo = TipoVehiculo.moto;
    } else if (s == Servicio.viaje && tipo == TipoVehiculo.moto) {
      tipo = TipoVehiculo.taxi;
    }
    precio = sugerido;
    notifyListeners();
  }

  void elegirPaquete(TipoPaquete p) {
    paquete = p;
    if (p == TipoPaquete.grande &&
        (tipo == TipoVehiculo.moto || tipo == TipoVehiculo.taxi)) {
      tipo = TipoVehiculo.carga;
      precio = sugerido;
    }
    notifyListeners();
  }

  /// Celular peruano de 9 dígitos que empieza con 9.
  static bool celularValido(String t) => RegExp(r'^9\d{8}$').hasMatch(t);

  void elegirTipo(TipoVehiculo t) {
    tipo = t;
    precio = sugerido;
    preferencias.removeWhere((p) => !preferenciasDisponibles.contains(p));
    notifyListeners();
  }

  List<Preferencia> get preferenciasDisponibles => switch (tipo) {
    TipoVehiculo.taxi => Preferencia.values,
    TipoVehiculo.mototaxi => const [
      Preferencia.conductora,
      Preferencia.mascota,
      Preferencia.equipaje,
      Preferencia.silencio,
    ],
    TipoVehiculo.moto => const [Preferencia.conductora, Preferencia.silencio],
    TipoVehiculo.carga => const [Preferencia.equipaje],
  };

  void elegirOrigen(Lugar l) {
    origen = l;
    precio = sugerido;
    notifyListeners();
  }

  void elegirDestino(Lugar l) {
    destino = l;
    recientes.removeWhere((r) => r.nombre == l.nombre);
    recientes.insert(0, l);
    if (recientes.length > 5) recientes.removeLast();
    precio = sugerido;
    etapa = Etapa.armar;
    notifyListeners();
  }

  void cambiarPrecio(int delta) {
    precio = math.max(tipo.minimo ~/ 2 + 1, precio + delta);
    notifyListeners();
    if (etapa == Etapa.buscando && solicitudId != null) {
      _servicio.actualizarPrecio(solicitudId!, precio);
    }
  }

  void fijarPrecio(int p) {
    precio = math.max(1, p);
    notifyListeners();
  }

  void elegirPago(MetodoPago p) {
    pago = p;
    notifyListeners();
  }

  void alternarPreferencia(Preferencia p) {
    preferencias.contains(p) ? preferencias.remove(p) : preferencias.add(p);
    notifyListeners();
  }

  Future<void> buscarConductor() async {
    final d = destino;
    if (d == null) return;
    if (esEnvio && !celularValido(recibeTelefono)) {
      error = 'Escribe el celular de quien recibe (9 dígitos).';
      notifyListeners();
      return;
    }
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final creada = await _servicio.crearSolicitud(
        SolicitudViaje(
          origen: origen,
          destino: d,
          tipo: tipo,
          precio: precio,
          pago: pago,
          preferencias: esEnvio ? const {} : {...preferencias},
          comentario: comentario,
          servicio: servicio,
          paquete: esEnvio ? paquete : null,
          recibeNombre: esEnvio ? recibeNombre.trim() : '',
          recibeTelefono: esEnvio ? recibeTelefono : '',
        ),
      );
      solicitudId = creada.id;
      pin = creada.pin;
      ofertas = const [];
      etapa = Etapa.buscando;
      await _subOfertas?.cancel();
      _subOfertas = _servicio.ofertas(solicitudId!).listen((lista) {
        ofertas = lista;
        notifyListeners();
      });
    } catch (e) {
      error = esEnvio
          ? 'No pudimos publicar tu envío. Revisa tu conexión.'
          : 'No pudimos publicar tu viaje. Revisa tu conexión.';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> rechazar(Oferta o) async {
    ofertas = ofertas.where((x) => x.id != o.id).toList();
    notifyListeners();
    await _servicio.rechazarOferta(solicitudId!, o);
  }

  Future<void> aceptar(Oferta o) async {
    await _subOfertas?.cancel();
    aceptada = o;
    precio = o.precio;
    abordo = false;
    seguimiento = SeguimientoViaje(
      EstadoViaje.conductorEnCamino,
      null,
      o.minutosLlegada,
    );
    etapa = Etapa.enCamino;
    notifyListeners();
    await _servicio.aceptarOferta(solicitudId!, o);
    await _subSeg?.cancel();
    _subSeg = _servicio.seguimiento(solicitudId!).listen((s) {
      seguimiento = s;
      if (s.estado == EstadoViaje.enViaje) etapa = Etapa.enViaje;
      if (s.estado == EstadoViaje.finalizado) etapa = Etapa.fin;
      if (s.estado == EstadoViaje.cancelado) _reiniciar();
      notifyListeners();
    });
  }

  Future<void> confirmarAbordaje() async {
    abordo = true;
    notifyListeners();
    await _servicio.confirmarAbordaje(solicitudId!);
  }

  Future<void> cancelar() async {
    final id = solicitudId;
    await _subOfertas?.cancel();
    await _subSeg?.cancel();
    if (id != null) await _servicio.cancelar(id);
    _reiniciar(etapaFinal: destino == null ? Etapa.inicio : Etapa.armar);
  }

  Future<void> calificar({
    required int estrellas,
    int propina = 0,
    bool favorito = false,
  }) async {
    final id = solicitudId;
    if (id != null) {
      await _servicio.calificar(
        id,
        estrellas: estrellas,
        propina: propina,
        favorito: favorito,
      );
    }
    destino = null;
    _reiniciar();
  }

  void _reiniciar({Etapa etapaFinal = Etapa.inicio}) {
    _subOfertas?.cancel();
    _subSeg?.cancel();
    solicitudId = null;
    ofertas = const [];
    aceptada = null;
    seguimiento = null;
    abordo = false;
    etapa = etapaFinal;
    notifyListeners();
  }

  @override
  void dispose() {
    _subOfertas?.cancel();
    _subSeg?.cancel();
    super.dispose();
  }
}

/// Sesión del pasajero.
class Sesion extends ChangeNotifier {
  Usuario? usuario;
  void abrir(Usuario u) {
    usuario = u;
    notifyListeners();
  }

  void cerrar() {
    usuario = null;
    notifyListeners();
  }
}
