import 'package:material_ui/material_ui.dart';

import '../modelos.dart';
import '../servicios/lugares.dart';
import '../tema.dart';

/// Abre el buscador de lugares y devuelve el elegido.
Future<Lugar?> abrirBuscador(BuildContext context, {required String titulo}) =>
    Navigator.of(context).push<Lugar>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PantallaBuscarDestino(titulo: titulo),
      ),
    );

class PantallaBuscarDestino extends StatefulWidget {
  const PantallaBuscarDestino({super.key, required this.titulo});
  final String titulo;

  @override
  State<PantallaBuscarDestino> createState() => _PantallaBuscarDestinoState();
}

class _PantallaBuscarDestinoState extends State<PantallaBuscarDestino> {
  String _texto = '';

  @override
  Widget build(BuildContext context) {
    final resultados = LugaresConocidos.buscar(_texto);
    return Scaffold(
      backgroundColor: VColores.blanco,
      appBar: AppBar(
        backgroundColor: VColores.blanco,
        title: Text(
          widget.titulo,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  autofocus: true,
                  onChanged: (v) => setState(() => _texto = v),
                  decoration: const InputDecoration(
                    hintText: 'Calle, lugar o referencia',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: VColores.limaSuave,
                  child: Icon(Icons.my_location, color: VColores.noche),
                ),
                title: const Text(
                  'Elegir en el mapa',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Disponible al activar Google Maps'),
                enabled: false,
                onTap: () {},
              ),
              const Divider(height: 1),
              Expanded(
                child: resultados.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'No encontramos ese lugar. Prueba con otra referencia.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: VColores.grisTexto),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: resultados.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 72),
                        itemBuilder: (_, i) {
                          final l = resultados[i];
                          return ListTile(
                            minTileHeight: 60,
                            leading: const CircleAvatar(
                              backgroundColor: VColores.fondo,
                              child: Icon(
                                Icons.place_outlined,
                                color: VColores.noche,
                              ),
                            ),
                            title: Text(
                              l.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(l.detalle),
                            onTap: () => Navigator.pop(context, l),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
