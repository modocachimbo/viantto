import 'dart:math' as math;

/// Un punto en el mapa.
class Coordenada {
  final double lat;
  final double lng;
  const Coordenada(this.lat, this.lng);

  Map<String, dynamic> aMapa() => {'lat': lat, 'lng': lng};
  factory Coordenada.deMapa(Map<String, dynamic> m) =>
      Coordenada((m['lat'] as num).toDouble(), (m['lng'] as num).toDouble());

  /// Distancia en línea recta, en km.
  double distanciaKm(Coordenada otra) {
    const r = 6371.0;
    final dLat = _rad(otra.lat - lat);
    final dLng = _rad(otra.lng - lng);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat)) *
            math.cos(_rad(otra.lat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _rad(double g) => g * math.pi / 180;

  static Coordenada interpolar(Coordenada a, Coordenada b, double t) =>
      Coordenada(a.lat + (b.lat - a.lat) * t, a.lng + (b.lng - a.lng) * t);
}

/// Un lugar con nombre (origen, destino o lugar guardado).
class Lugar {
  final String nombre;
  final String detalle;
  final Coordenada punto;
  final String? etiqueta; // casa, trabajo, etc.
  const Lugar(this.nombre, this.detalle, this.punto, {this.etiqueta});

  Map<String, dynamic> aMapa() => {
    'nombre': nombre,
    'detalle': detalle,
    ...punto.aMapa(),
  };
  factory Lugar.deMapa(Map<String, dynamic> m) => Lugar(
    m['nombre'] as String? ?? '',
    m['detalle'] as String? ?? '',
    Coordenada.deMapa(m),
  );
}

/// Tipos de vehículo. La tarifa sugerida = base + porKm × km, con un mínimo.
/// Son valores iniciales para Huacho y Huaura: se ajustan desde el panel.
enum TipoVehiculo {
  taxi(
    'Taxi',
    'Auto, hasta 4 personas',
    3.0,
    1.25,
    6,
    'M3 16v-4l2-5h14l2 5v4H3zM6 16v2M18 16v2M3 12h18M7 13.5h1M16 13.5h1',
  ),
  mototaxi(
    'Mototaxi',
    'Hasta 3 personas',
    2.0,
    0.75,
    3,
    'M4 17a2 2 0 104 0 2 2 0 10-4 0M16 17a2 2 0 104 0 2 2 0 10-4 0M6 15V8h9l3 5v4M6 8l2-3h6',
  ),
  moto(
    'Moto',
    '1 persona, más rápido',
    1.5,
    0.6,
    3,
    'M3 17a3 3 0 106 0 3 3 0 10-6 0M15 17a3 3 0 106 0 3 3 0 10-6 0M6 17l4-7h5l3 7M13 10l-1-3h3',
  ),
  carga(
    'Carga',
    'Mudanzas y bultos',
    8.0,
    1.75,
    12,
    'M2 7h11v9H2zM13 10h5l3 3v3h-8M5 18a1.5 1.5 0 103 0 1.5 1.5 0 10-3 0M16 18a1.5 1.5 0 103 0 1.5 1.5 0 10-3 0',
  );

  final String nombre;
  final String descripcion;
  final double base;
  final double porKm;
  final int minimo;
  final String iconoSvg;
  const TipoVehiculo(
    this.nombre,
    this.descripcion,
    this.base,
    this.porKm,
    this.minimo,
    this.iconoSvg,
  );

  /// Precio sugerido en soles enteros.
  int precioSugerido(double km) =>
      math.max(minimo, (base + porKm * km).round());
}

/// Servicios de Viantto: llevar personas, llevar cosas y, más adelante,
/// pedidos de restaurantes.
enum Servicio {
  viaje('Viajes'),
  envio('Envíos'),
  comida('Comida');

  final String nombre;
  const Servicio(this.nombre);
}

/// Qué se manda en un envío.
enum TipoPaquete {
  documentos('Documentos', 'Sobres y papeles'),
  pequeno('Paquete pequeño', 'Cabe en una mochila'),
  compra('Compra de tienda', 'El conductor recoge tu pedido'),
  grande('Bulto grande', 'Mejor en carga o mototaxi');

  final String nombre;
  final String descripcion;
  const TipoPaquete(this.nombre, this.descripcion);
}

enum MetodoPago {
  efectivo('Efectivo'),
  yape('Yape'),
  plin('Plin');

  final String nombre;
  const MetodoPago(this.nombre);
}

/// Preferencias que el pasajero puede pedir.
enum Preferencia {
  conductora('Conductora mujer'),
  mascota('Llevo mascota'),
  equipaje('Equipaje'),
  aire('Aire acondicionado'),
  silencio('Viaje en silencio');

  final String nombre;
  const Preferencia(this.nombre);
}

class Conductor {
  final String id;
  final String nombre;
  final double calificacion;
  final int viajes;
  final String vehiculo; // "Toyota Yaris blanco"
  final String placa;
  final TipoVehiculo tipo;
  final bool verificado;
  final bool mujer;
  final String telefono;
  final String? numeroYape;
  final String? numeroPlin;
  final String? qrYapeUrl;
  final String? qrPlinUrl;

  const Conductor({
    required this.id,
    required this.nombre,
    required this.calificacion,
    required this.viajes,
    required this.vehiculo,
    required this.placa,
    required this.tipo,
    this.verificado = true,
    this.mujer = false,
    this.telefono = '',
    this.numeroYape,
    this.numeroPlin,
    this.qrYapeUrl,
    this.qrPlinUrl,
  });

  String get iniciales {
    final p = nombre.split(' ').where((s) => s.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }

  factory Conductor.deMapa(String id, Map<String, dynamic> m) => Conductor(
    id: id,
    nombre: m['nombre'] as String? ?? 'Conductor',
    calificacion: (m['calificacion'] as num?)?.toDouble() ?? 5,
    viajes: (m['viajes'] as num?)?.toInt() ?? 0,
    vehiculo: m['vehiculo'] as String? ?? '',
    placa: m['placa'] as String? ?? '',
    tipo: TipoVehiculo.values.firstWhere(
      (t) => t.name == m['tipo'],
      orElse: () => TipoVehiculo.taxi,
    ),
    verificado: m['verificado'] as bool? ?? false,
    mujer: m['mujer'] as bool? ?? false,
    telefono: m['telefono'] as String? ?? '',
    numeroYape: m['numeroYape'] as String?,
    numeroPlin: m['numeroPlin'] as String?,
    qrYapeUrl: m['qrYapeUrl'] as String?,
    qrPlinUrl: m['qrPlinUrl'] as String?,
  );
}

/// Oferta de un conductor a una solicitud.
class Oferta {
  final String id;
  final Conductor conductor;
  final int precio;
  final int minutosLlegada;
  final DateTime vence;
  final bool esContraoferta;

  const Oferta({
    required this.id,
    required this.conductor,
    required this.precio,
    required this.minutosLlegada,
    required this.vence,
    required this.esContraoferta,
  });
}

enum EstadoViaje {
  buscando,
  conductorEnCamino,
  conductorLlego,
  enViaje,
  finalizado,
  cancelado,
}

/// Lo que la app sabe del viaje en cada momento.
class SeguimientoViaje {
  final EstadoViaje estado;
  final Coordenada? posicionConductor;
  final int minutos;
  const SeguimientoViaje(this.estado, this.posicionConductor, this.minutos);
}

class SolicitudViaje {
  final Lugar origen;
  final Lugar destino;
  final TipoVehiculo tipo;
  final int precio;
  final MetodoPago pago;
  final Set<Preferencia> preferencias;
  final String comentario;

  const SolicitudViaje({
    required this.origen,
    required this.destino,
    required this.tipo,
    required this.precio,
    required this.pago,
    required this.preferencias,
    this.comentario = '',
    this.servicio = Servicio.viaje,
    this.paquete,
    this.recibeNombre = '',
    this.recibeTelefono = '',
  });

  final Servicio servicio;
  final TipoPaquete? paquete;
  final String recibeNombre;
  final String recibeTelefono;

  Map<String, dynamic> aMapa() => {
    'servicio': servicio.name,
    if (servicio == Servicio.envio)
      'envio': {
        'paquete': paquete?.name,
        'recibeNombre': recibeNombre,
        'recibeTelefono': recibeTelefono,
      },
    'origen': origen.aMapa(),
    'destino': destino.aMapa(),
    'tipoVehiculo': tipo.name,
    'precioOfrecido': precio,
    'metodoPago': pago.name,
    'preferencias': preferencias.map((p) => p.name).toList(),
    'comentario': comentario,
  };
}

class Usuario {
  final String id;
  final String nombre;
  final String telefono;
  const Usuario(this.id, this.nombre, this.telefono);

  String get primerNombre => nombre.split(' ').first;
}
