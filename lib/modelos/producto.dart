import 'dart:ui';

class Producto {
  final String id;
  final String nombre;
  final String precio;
  final String categoria;
  final String imagen;
  final String color;
  final int stock;
  final bool destacado;

  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.imagen,
    required this.color,
    required this.stock,
    required this.destacado,
  });

  bool get agotado => stock == 0;

  Color get colorObj {
    final hex = color.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as String? ?? '',
      nombre: json['nombre'] as String,
      precio: json['precio'] as String,
      categoria: json['categoria'] as String,
      imagen: json['imagen'] as String? ?? '',
      color: json['color'] as String,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      destacado: json['destacado'] as bool? ?? false,
    );
  }

  factory Producto.fromFirestore(
    String docId,
    Map<String, dynamic> data,
    String categoriaNombre,
    String categoriaColor,
  ) {
    final precioNum = (data['precio'] as num).toDouble();
    return Producto(
      id: docId,
      nombre: data['titulo'] as String? ?? '',
      precio: 'S/ ${precioNum.toStringAsFixed(2)}',
      categoria: categoriaNombre,
      imagen: data['imagen'] as String? ?? '',
      color: categoriaColor,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      destacado: data['destacado'] as bool? ?? false,
    );
  }
}
