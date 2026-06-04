import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../modelos/producto.dart';

class CargaProductos {
  static List<Producto>? _cache;

  static Future<List<Producto>> cargarProductos() async {
    if (_cache != null) return _cache!;

    final String jsonStr =
        await rootBundle.loadString('assets/data/productos.json');
    final List<dynamic> lista = json.decode(jsonStr);
    _cache = lista.map((e) => Producto.fromJson(e as Map<String, dynamic>)).toList();
    return _cache!;
  }

  static List<Producto>? get cache => _cache;
}
