import 'package:flutter/foundation.dart';

class Cupon {
  final String codigo;
  final String descuento;
  final String descripcion;
  final String tipo;
  final double multiplicadorDescuento;
  final double montoFijo;
  final bool envioGratis;
  final bool usado;
  final bool expirado;
  bool activado;

  Cupon({
    required this.codigo,
    required this.descuento,
    required this.descripcion,
    required this.tipo,
    this.multiplicadorDescuento = 0.0,
    this.montoFijo = 0.0,
    this.envioGratis = false,
    this.usado = false,
    this.expirado = false,
    this.activado = false,
  });

  bool get disponible => !usado && !expirado;
}

class CuponService extends ChangeNotifier {
  CuponService._() {
    _cupones.addAll([
      Cupon(
        codigo: 'FRESCO25',
        descuento: '25% dscto',
        descripcion: 'En todas las Frutas y Verduras frescas.',
        tipo: 'online y tienda',
        multiplicadorDescuento: 0.25,
      ),
      Cupon(
        codigo: 'ENVIOFREE',
        descuento: 'Envío Gratis',
        descripcion: 'Sin costo de envío en todo tu pedido.',
        tipo: 'solo online',
        envioGratis: true,
      ),
      Cupon(
        codigo: '2X1BEBIDAS',
        descuento: '2x1',
        descripcion: 'Lleva 2 bebidas y paga solo 1.',
        tipo: 'online y tienda',
        multiplicadorDescuento: 0.50,
      ),
      Cupon(
        codigo: '5SOLES',
        descuento: 'S/ 5 menos',
        descripcion: 'S/ 5.00 de descuento en tu compra.',
        tipo: 'solo online',
        montoFijo: 5.0,
      ),
      Cupon(
        codigo: 'LACTEOS15',
        descuento: '15% dscto',
        descripcion: 'En Lácteos y Quesos seleccionados.',
        tipo: 'online y tienda',
        multiplicadorDescuento: 0.15,
        usado: true,
      ),
      Cupon(
        codigo: 'ABARROTES10',
        descuento: '10% dscto',
        descripcion: 'En Abarrotes seleccionados.',
        tipo: 'solo online',
        multiplicadorDescuento: 0.10,
        usado: true,
      ),
      Cupon(
        codigo: 'VERANO30',
        descuento: '30% dscto',
        descripcion: 'Descuento especial de verano.',
        tipo: 'online y tienda',
        multiplicadorDescuento: 0.30,
        expirado: true,
      ),
    ]);
  }

  static final CuponService _instancia = CuponService._();
  factory CuponService() => _instancia;

  final List<Cupon> _cupones = [];
  Cupon? _aplicado;

  List<Cupon> get cupones => List.unmodifiable(_cupones);

  List<Cupon> get activados => _cupones.where((c) => c.activado).toList();

  List<Cupon> get disponibles => _cupones.where((c) => c.disponible).toList();

  List<Cupon> get usados => _cupones.where((c) => c.usado).toList();

  List<Cupon> get expirados => _cupones.where((c) => c.expirado).toList();

  Cupon? get aplicado => _aplicado;

  bool get tieneDescuentoAplicado => _aplicado != null;

  Cupon? obtenerPorCodigo(String codigo) {
    try {
      return _cupones.firstWhere((c) => c.codigo == codigo.toUpperCase());
    } catch (_) {
      return null;
    }
  }

  void activar(String codigo) {
    final cupon = obtenerPorCodigo(codigo);
    if (cupon != null && !cupon.activado) {
      cupon.activado = true;
      notifyListeners();
    }
  }

  void desactivar(String codigo) {
    final cupon = obtenerPorCodigo(codigo);
    if (cupon != null && cupon.activado) {
      cupon.activado = false;
      if (_aplicado?.codigo == codigo) {
        _aplicado = null;
      }
      notifyListeners();
    }
  }

  void aplicarDescuento(String codigo) {
    if (_aplicado?.codigo == codigo) {
      _aplicado = null;
    } else {
      final cupon = obtenerPorCodigo(codigo);
      if (cupon != null) {
        _aplicado = cupon;
      }
    }
    notifyListeners();
  }

  void desaplicarDescuento() {
    _aplicado = null;
    notifyListeners();
  }

  void desactivarTodos() {
    for (final c in _cupones) {
      c.activado = false;
    }
    _aplicado = null;
    notifyListeners();
  }
}
