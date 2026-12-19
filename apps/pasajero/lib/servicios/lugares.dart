import '../modelos.dart';

/// Lugares conocidos de Huacho y Huaura para el buscador.
///
/// Coordenadas aproximadas. Cuando se active Google Maps, el buscador usará
/// Google Places y esta lista queda como sugerencias rápidas.
class LugaresConocidos {
  static const centroHuacho = Coordenada(-11.1067, -77.6050);

  static const miUbicacion = Lugar(
    'Mi ubicación actual',
    'Huacho',
    Coordenada(-11.1088, -77.6083),
  );

  static const todos = <Lugar>[
    Lugar(
      'Plaza de Armas de Huacho',
      'Centro de Huacho',
      Coordenada(-11.1067, -77.6050),
    ),
    Lugar(
      'Universidad Nacional José Faustino Sánchez Carrión',
      'Ciudad Universitaria, Huacho',
      Coordenada(-11.1229, -77.6112),
    ),
    Lugar(
      'Hospital Regional de Huacho',
      'Av. José Arámbulo La Rosa',
      Coordenada(-11.1125, -77.6047),
    ),
    Lugar(
      'Mercado Centenario',
      'Centro de Huacho',
      Coordenada(-11.1052, -77.6031),
    ),
    Lugar('Plaza de Armas de Huaura', 'Huaura', Coordenada(-11.0697, -77.5997)),
    Lugar(
      'Balcón de Huaura',
      'Huaura, frente a la plaza',
      Coordenada(-11.0700, -77.6000),
    ),
    Lugar('Playa Hornillos', 'Huacho', Coordenada(-11.1231, -77.6215)),
    Lugar('Malecón Roca', 'Huacho', Coordenada(-11.1112, -77.6141)),
    Lugar('Hualmay', 'Distrito de Hualmay', Coordenada(-11.0960, -77.6130)),
    Lugar(
      'Santa María',
      'Distrito de Santa María',
      Coordenada(-11.0900, -77.5900),
    ),
    Lugar('Carquín', 'Distrito de Carquín', Coordenada(-11.0920, -77.6270)),
    Lugar('Végueta', 'Distrito de Végueta', Coordenada(-11.0210, -77.6420)),
  ];

  static List<Lugar> buscar(String texto) {
    final t = _normalizar(texto);
    if (t.isEmpty) return todos;
    return todos
        .where(
          (l) =>
              _normalizar(l.nombre).contains(t) ||
              _normalizar(l.detalle).contains(t),
        )
        .toList();
  }

  static String _normalizar(String s) => s
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .trim();
}
