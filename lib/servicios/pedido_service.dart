import 'package:flutter/foundation.dart';
import 'carrito_service.dart';

class Pedido {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double total;
  final DateTime fecha;
  final String estado; // 'Preparando', 'En camino', 'Entregado', 'Cancelado'

  Pedido({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.fecha,
    this.estado = 'Preparando',
  });

  int get cantidadArticulos {
    int c = 0;
    for (final item in items) {
      c += item.cantidad;
    }
    return c;
  }

  String get descripcion =>
      items.take(3).map((i) => i.producto.nombre).join(', ');
}

class PedidoService extends ChangeNotifier {
  PedidoService._();
  static final PedidoService _instancia = PedidoService._();
  factory PedidoService() => _instancia;

  final List<Pedido> _pedidos = [];

  List<Pedido> get pedidos => List.unmodifiable(_pedidos);

  List<Pedido> get enCurso =>
      _pedidos.where((p) => p.estado != 'Entregado' && p.estado != 'Cancelado').toList();

  List<Pedido> get entregados =>
      _pedidos.where((p) => p.estado == 'Entregado').toList();

  List<Pedido> get cancelados =>
      _pedidos.where((p) => p.estado == 'Cancelado').toList();

  void agregarPedido(Pedido pedido) {
    _pedidos.insert(0, pedido);
    notifyListeners();
  }
}
