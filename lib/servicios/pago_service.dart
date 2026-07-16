import 'package:flutter/foundation.dart';

class Tarjeta {
  final String id;
  final String ultimosDigitos;
  final String vencimiento;
  final String tipo; // 'visa', 'mastercard', 'discover', 'amex', 'desconocido'
  bool esPredeterminada;

  Tarjeta({
    required this.id,
    required this.ultimosDigitos,
    required this.vencimiento,
    required this.tipo,
    this.esPredeterminada = false,
  });
}

class PagoService extends ChangeNotifier {
  PagoService._() {
    _tarjetas.add(Tarjeta(
      id: 't1',
      ultimosDigitos: '4242',
      vencimiento: '12/25',
      tipo: 'visa',
      esPredeterminada: true,
    ));
    _tarjetas.add(Tarjeta(
      id: 't2',
      ultimosDigitos: '8899',
      vencimiento: '08/26',
      tipo: 'mastercard',
    ));
  }

  static final PagoService _instancia = PagoService._();
  factory PagoService() => _instancia;

  final List<Tarjeta> _tarjetas = [];

  List<Tarjeta> get tarjetas => List.unmodifiable(_tarjetas);

  Tarjeta? get tarjetaPredeterminada {
    try {
      return _tarjetas.firstWhere((t) => t.esPredeterminada);
    } catch (_) {
      return _tarjetas.isNotEmpty ? _tarjetas.first : null;
    }
  }

  int get cantidad => _tarjetas.length;

  void agregar(Tarjeta tarjeta) {
    if (tarjeta.esPredeterminada) {
      for (final t in _tarjetas) {
        t.esPredeterminada = false;
      }
    }
    _tarjetas.add(tarjeta);
    notifyListeners();
  }

  void actualizar(String id, {
    String? ultimosDigitos,
    String? vencimiento,
    String? tipo,
    bool? esPredeterminada,
  }) {
    final index = _tarjetas.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final t = _tarjetas[index];

    if (esPredeterminada == true) {
      for (final tar in _tarjetas) {
        tar.esPredeterminada = false;
      }
      t.esPredeterminada = true;
    } else if (esPredeterminada == false && t.esPredeterminada) {
      t.esPredeterminada = false;
    }

    notifyListeners();
  }

  void eliminar(String id) {
    _tarjetas.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void establecerPredeterminada(String id) {
    for (final t in _tarjetas) {
      t.esPredeterminada = (t.id == id);
    }
    notifyListeners();
  }
}
