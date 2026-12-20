import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/pedido.dart';
import '../../modelos.dart';
import '../../tema.dart';
import '../../widgets/comunes.dart';
import '../../widgets/panel.dart';
import '../buscar_destino.dart';

/// Panel para armar el viaje: ruta, vehículo, precio, pago y preferencias.
class PanelArmar extends StatelessWidget {
  const PanelArmar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Pedido>();
    return PanelAdaptable(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Volver',
                onPressed: () => p.irA(Etapa.inicio),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  p.esEnvio ? 'Arma tu envío' : 'Arma tu viaje',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${p.distanciaKm.toStringAsFixed(1)} km · ${p.minutosEstimados} min',
                style: const TextStyle(
                  fontSize: 12,
                  color: VColores.grisTexto,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Ruta(pedido: p),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final t in TipoVehiculo.values) ...[
                if (t != TipoVehiculo.values.first) const SizedBox(width: 6),
                Expanded(
                  child: TarjetaVehiculo(
                    tipo: t,
                    activa: t == p.tipo,
                    precio: t.precioSugerido(p.distanciaKm),
                    onTap: () => p.elegirTipo(t),
                  ),
                ),
              ],
            ],
          ),
          if (p.esEnvio) ...[
            const SizedBox(height: 12),
            _DetalleEnvio(pedido: p),
          ],
          const SizedBox(height: 12),
          _TarjetaPrecio(pedido: p),
          const SizedBox(height: 12),
          const Text(
            '¿Cómo pagas?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in MetodoPago.values)
                Pastilla(
                  texto: m.nombre,
                  activa: m == p.pago,
                  icono: m == MetodoPago.efectivo
                      ? Icons.payments_outlined
                      : Icons.qr_code_2,
                  onTap: () => p.elegirPago(m),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (!p.esEnvio) _MasOpciones(pedido: p),
          if (p.error != null) ...[
            const SizedBox(height: 8),
            Text(p.error!, style: const TextStyle(color: VColores.peligro)),
          ],
          const SizedBox(height: 14),
          BotonPrimario(
            texto: p.esEnvio
                ? 'Enviar en ${p.tipo.nombre.toLowerCase()} por S/ ${p.precio}'
                : 'Buscar ${p.tipo.nombre.toLowerCase()} por S/ ${p.precio}',
            cargando: p.cargando,
            onPressed: p.buscarConductor,
          ),
        ],
      ),
    );
  }
}

/// Preferencias y nota para el conductor, plegadas para no tapar el mapa.
class _MasOpciones extends StatelessWidget {
  const _MasOpciones({required this.pedido});
  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final p = pedido;
    final elegidas = p.preferencias.length + (p.comentario.isEmpty ? 0 : 1);
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        iconColor: VColores.noche,
        collapsedIconColor: VColores.noche,
        title: Text(
          elegidas == 0
              ? 'Preferencias y nota al conductor'
              : 'Preferencias y nota ($elegidas)',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final pr in p.preferenciasDisponibles)
                Pastilla(
                  texto: pr.nombre,
                  activa: p.preferencias.contains(pr),
                  onTap: () => p.alternarPreferencia(pr),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: p.comentario,
            onChanged: (v) => p.comentario = v,
            maxLength: 120,
            decoration: const InputDecoration(
              hintText: 'Nota (ej.: casa de rejas verdes)',
              prefixIcon: Icon(Icons.chat_bubble_outline, size: 20),
              counterText: '',
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _Ruta extends StatelessWidget {
  const _Ruta({required this.pedido});
  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    Widget fila(
      Widget punto,
      String texto,
      VoidCallback onTap, {
      bool borde = false,
    }) => InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: borde
            ? const BoxDecoration(
                border: Border(bottom: BorderSide(color: VColores.borde)),
              )
            : null,
        child: Row(
          children: [
            punto,
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.edit_outlined,
              size: 16,
              color: VColores.grisTexto,
            ),
          ],
        ),
      ),
    );

    return Container(
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: VColores.borde),
        borderRadius: BorderRadius.circular(14),
      ),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: VColores.blanco,
        child: Column(
          children: [
            fila(
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: VColores.noche,
                  shape: BoxShape.circle,
                ),
              ),
              pedido.esEnvio
                  ? 'Recoger en: ${pedido.origen.nombre}'
                  : pedido.origen.nombre,
              () async {
                final l = await abrirBuscador(
                  context,
                  titulo: '¿Dónde te recogemos?',
                );
                if (l != null) pedido.elegirOrigen(l);
              },
              borde: true,
            ),
            fila(
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: VColores.lima,
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: VColores.noche, width: 2),
                ),
              ),
              pedido.esEnvio
                  ? 'Entregar en: ${pedido.destino?.nombre ?? '…'}'
                  : pedido.destino?.nombre ?? 'Elige destino',
              () async {
                final l = await abrirBuscador(
                  context,
                  titulo: '¿A dónde vamos?',
                );
                if (l != null) pedido.elegirDestino(l);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta oscura con el precio que ofrece el pasajero.
class _TarjetaPrecio extends StatelessWidget {
  const _TarjetaPrecio({required this.pedido});
  final Pedido pedido;

  Future<void> _editar(BuildContext context) async {
    final ctrl = TextEditingController(text: '${pedido.precio}');
    final nuevo = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Cuánto ofreces?'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(prefixText: 'S/ '),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, int.tryParse(ctrl.text)),
            child: const Text('Listo'),
          ),
        ],
      ),
    );
    if (nuevo != null && nuevo > 0) pedido.fijarPrecio(nuevo);
  }

  @override
  Widget build(BuildContext context) {
    final p = pedido;
    final bajo = p.precio < p.sugerido - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: VColores.noche,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Tú pones el precio',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: VColores.grisSobreNoche,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Sugerido S/ ${p.sugerido}–${p.sugerido + 2}',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    color: VColores.grisSobreNoche,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BotonRedondo(
                etiqueta: 'Bajar precio',
                texto: '−',
                onPressed: () => p.cambiarPrecio(-1),
              ),
              Semantics(
                button: true,
                label: 'Precio ofrecido S/ ${p.precio}. Toca para escribirlo.',
                child: InkWell(
                  onTap: () => _editar(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 2,
                    ),
                    child: Text(
                      'S/ ${p.precio}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: VColores.blanco,
                      ),
                    ),
                  ),
                ),
              ),
              _BotonRedondo(
                etiqueta: 'Subir precio',
                texto: '+',
                lleno: true,
                onPressed: () => p.cambiarPrecio(1),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                bajo ? Icons.schedule : Icons.bolt,
                size: 14,
                color: bajo ? const Color(0xFFFFC56B) : VColores.lima,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  p.consejoPrecio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: VColores.grisSobreNoche,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BotonRedondo extends StatelessWidget {
  const _BotonRedondo({
    required this.etiqueta,
    required this.texto,
    required this.onPressed,
    this.lleno = false,
  });
  final String etiqueta;
  final String texto;
  final VoidCallback onPressed;
  final bool lleno;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: etiqueta,
    excludeSemantics: true,
    child: Material(
      color: lleno ? VColores.lima : Colors.transparent,
      shape: CircleBorder(
        side: lleno
            ? BorderSide.none
            : const BorderSide(color: VColores.nocheBorde),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: lleno ? VColores.noche : VColores.blanco,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Qué se envía y quién lo recibe.
class _DetalleEnvio extends StatelessWidget {
  const _DetalleEnvio({required this.pedido});
  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final p = pedido;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: VColores.fondo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '¿Qué envías?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in TipoPaquete.values)
                Pastilla(
                  texto: t.nombre,
                  activa: t == p.paquete,
                  onTap: () => p.elegirPaquete(t),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            p.paquete.descripcion,
            style: const TextStyle(fontSize: 11.5, color: VColores.grisTexto),
          ),
          const SizedBox(height: 10),
          const Text(
            '¿Quién recibe?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: p.recibeNombre,
                  onChanged: (v) => p.recibeNombre = v,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Nombre',
                    prefixIcon: Icon(Icons.person_outline, size: 20),
                    counterText: '',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: p.recibeTelefono,
                  onChanged: (v) => p.recibeTelefono = v,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: const InputDecoration(
                    hintText: 'Celular',
                    prefixIcon: Icon(Icons.phone_outlined, size: 20),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'El conductor lo llamará al llegar para entregarlo.',
            style: TextStyle(fontSize: 11.5, color: VColores.grisTexto),
          ),
        ],
      ),
    );
  }
}
