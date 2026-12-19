import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';

/// Fin del viaje: cómo pagar, calificar, propina y conductor favorito.
class PanelFin extends StatefulWidget {
  const PanelFin({super.key});

  @override
  State<PanelFin> createState() => _PanelFinState();
}

class _PanelFinState extends State<PanelFin> {
  int _estrellas = 5;
  int _propina = 0;
  bool _favorito = true;
  bool _pagado = false;
  bool _enviando = false;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    final o = p.aceptada;
    if (o == null) return const SizedBox.shrink();
    final c = o.conductor;
    final total = o.precio + _propina;
    final digital = p.pago != MetodoPago.efectivo;
    final numero = p.pago == MetodoPago.yape ? c.numeroYape : c.numeroPlin;

    return Material(
      color: VColores.noche,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              children: [
                const Center(child: LogoViantto.isotipo(alto: 64, claro: true)),
                const SizedBox(height: 16),
                const Text(
                  '¡Llegaste!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: VColores.blanco,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Paga S/ $total con ${p.pago.nombre} a ${c.nombre.split(' ').first}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: VColores.grisSobreNoche,
                  ),
                ),
                if (digital) ...[
                  const SizedBox(height: 16),
                  _TarjetaPagoDigital(
                    metodo: p.pago,
                    numero: numero,
                    nombre: c.nombre,
                    pagado: _pagado,
                    onPagado: () => setState(() => _pagado = true),
                  ),
                ],
                const SizedBox(height: 24),
                const Text(
                  '¿Cómo estuvo tu viaje?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: VColores.blanco,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var n = 1; n <= 5; n++)
                      IconButton(
                        tooltip: '$n estrellas',
                        iconSize: 38,
                        onPressed: () => setState(() => _estrellas = n),
                        icon: Icon(
                          n <= _estrellas
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: n <= _estrellas
                              ? VColores.lima
                              : VColores.nocheBorde,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Deja una propina',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: VColores.grisSobreNoche,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    for (final v in const [0, 1, 2, 5])
                      ChoiceChip(
                        label: Text(v == 0 ? 'No' : 'S/ $v'),
                        selected: _propina == v,
                        onSelected: (_) => setState(() => _propina = v),
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _propina == v
                              ? VColores.noche
                              : VColores.blanco,
                        ),
                        selectedColor: VColores.lima,
                        backgroundColor: VColores.noche,
                        side: const BorderSide(color: VColores.nocheBorde),
                        shape: const StadiumBorder(),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  value: _favorito,
                  onChanged: (v) => setState(() => _favorito = v ?? false),
                  activeColor: VColores.lima,
                  checkColor: VColores.noche,
                  side: const BorderSide(
                    color: VColores.grisSobreNoche,
                    width: 2,
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'Guardar a ${c.nombre.split(' ').first} como conductor favorito',
                    style: const TextStyle(
                      color: VColores.blanco,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: const Text(
                    'Le llegarán primero tus próximos pedidos',
                    style: TextStyle(
                      color: VColores.grisSobreNoche,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                BotonPrimario(
                  texto: 'Listo',
                  cargando: _enviando,
                  onPressed: () async {
                    setState(() => _enviando = true);
                    await p.calificar(
                      estrellas: _estrellas,
                      propina: _propina,
                      favorito: _favorito,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Datos para pagar con Yape o Plin directo al conductor.
class _TarjetaPagoDigital extends StatelessWidget {
  const _TarjetaPagoDigital({
    required this.metodo,
    required this.numero,
    required this.nombre,
    required this.pagado,
    required this.onPagado,
  });

  final MetodoPago metodo;
  final String? numero;
  final String nombre;
  final bool pagado;
  final VoidCallback onPagado;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VColores.blanco,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: VColores.fondo,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.qr_code_2,
                  size: 56,
                  color: VColores.noche,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${metodo.nombre} de $nombre',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      numero ?? 'Pídele su QR al conductor',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const Text(
                      'Escanea el QR o paga al número',
                      style: TextStyle(fontSize: 12, color: VColores.grisTexto),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (numero != null)
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: VColores.noche,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: numero!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Número copiado')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copiar'),
                  ),
                ),
              if (numero != null) const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: pagado ? VColores.exito : VColores.noche,
                  ),
                  onPressed: pagado ? null : onPagado,
                  icon: Icon(pagado ? Icons.check : Icons.done_all, size: 18),
                  label: Text(pagado ? 'Avisado' : 'Ya pagué'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
