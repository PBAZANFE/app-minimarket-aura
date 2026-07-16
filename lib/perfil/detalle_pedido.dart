import 'package:flutter/material.dart';
import '../servicios/pedido_service.dart';

class PantallaDetallePedido extends StatelessWidget {
  final Pedido pedido;

  const PantallaDetallePedido({super.key, required this.pedido});

  static const Color primaryGreen = Color(0xFF059669);
  static const Color bgColor = Color(0xFFF9FAFB);
  static const Color textColor = Color(0xFF111827);
  static const Color textLightColor = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _construirCabecera(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _construirTracker(),
                  const SizedBox(height: 32),
                  _construirSeccionProductos(),
                  const SizedBox(height: 24),
                  _construirResumen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirCabecera(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.9),
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detalle del Pedido',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor, letterSpacing: -0.5),
                ),
                Text(
                  'Orden ${pedido.id}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primaryGreen),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTracker() {
    if (pedido.estado == 'Cancelado') {
      return _construirTrackerCancelado();
    }

    final pasos = ['Preparando', 'En camino', 'Entregado'];
    final pasoActual = pasos.indexOf(pedido.estado);
    final indice = pasoActual >= 0 ? pasoActual : 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estado del pedido',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textLightColor, letterSpacing: 0.5),
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(pasos.length * 2 - 1, (i) {
              if (i.isOdd) {
                final lineaCompletada = (i ~/ 2) < indice;
                return Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: lineaCompletada ? primaryGreen : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }
              final idx = i ~/ 2;
              final completado = idx < indice;
              final activo = idx == indice;

              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: activo
                          ? primaryGreen
                          : completado
                              ? const Color(0xFFD1FAE5)
                              : Colors.grey.shade100,
                      border: Border.all(
                        color: activo
                            ? primaryGreen
                            : completado
                                ? const Color(0xFF6EE7B7)
                                : Colors.grey.shade200,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      completado ? Icons.check_rounded : _iconoPaso(pasos[idx]),
                      size: completado ? 24 : 20,
                      color: activo
                          ? Colors.white
                          : completado
                              ? primaryGreen
                              : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pasos[idx],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: activo ? FontWeight.bold : FontWeight.w500,
                      color: activo ? primaryGreen : (completado ? primaryGreen : Colors.grey.shade400),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  IconData _iconoPaso(String paso) {
    switch (paso) {
      case 'Preparando':
        return Icons.inventory_2_rounded;
      case 'En camino':
        return Icons.local_shipping_rounded;
      case 'Entregado':
        return Icons.check_circle_rounded;
      default:
        return Icons.circle;
    }
  }

  Widget _construirTrackerCancelado() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.cancel_rounded, color: Colors.red.shade500, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pedido Cancelado', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red.shade600)),
              const SizedBox(height: 4),
              Text('Este pedido fue cancelado', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionProductos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Productos (${pedido.cantidadArticulos})',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
        ),
        const SizedBox(height: 16),
        ...pedido.items.map((item) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade100),
                  image: DecorationImage(
                    image: NetworkImage(item.producto.imagen),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.producto.nombre,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.producto.categoria,
                      style: TextStyle(fontSize: 12, color: textLightColor),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.producto.precio,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: primaryGreen),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'x${item.cantidad}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textLightColor),
                  ),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _construirResumen() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen de compra',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textLightColor, letterSpacing: 0.5),
          ),
          const SizedBox(height: 16),
          _filaResumen('Subtotal', 'S/ ${pedido.subtotal.toStringAsFixed(2)}'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: Colors.grey.shade100, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
              Text(
                'S/ ${pedido.total.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: primaryGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filaResumen(String texto, String valor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(texto, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textLightColor)),
        Text(valor, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      ],
    );
  }
}
