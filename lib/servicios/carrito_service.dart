import 'package:flutter/foundation.dart';
import '../modelos/producto.dart';

class CartItem {
  final Producto producto;
  int cantidad;

  CartItem({required this.producto, this.cantidad = 1});

  double get precioNumerico {
    final limpio = producto.precio.replaceAll('S/', '').replaceAll('\$', '').trim();
    return double.tryParse(limpio) ?? 0.0;
  }

  double get subtotal => precioNumerico * cantidad;
}

class CarritoService extends ChangeNotifier {
  CarritoService._();
  static final CarritoService _instancia = CarritoService._();
  factory CarritoService() => _instancia;

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get cantidadTotal {
    int total = 0;
    for (final item in _items) {
      total += item.cantidad;
    }
    return total;
  }

  double get subtotal {
    double total = 0;
    for (final item in _items) {
      total += item.subtotal;
    }
    return total;
  }

  bool agregarProducto(Producto producto) {
    if (producto.stock == 0) return false;
    final index = _items.indexWhere((item) => item.producto.nombre == producto.nombre);
    if (index != -1) {
      _items[index].cantidad++;
    } else {
      _items.add(CartItem(producto: producto));
    }
    notifyListeners();
    return true;
  }

  void quitarProducto(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void actualizarCantidad(int index, int cambio) {
    if (index >= 0 && index < _items.length) {
      final nueva = _items[index].cantidad + cambio;
      if (nueva > 0) {
        _items[index].cantidad = nueva;
      }
      notifyListeners();
    }
  }

  void vaciar() {
    _items.clear();
    notifyListeners();
  }
}
