class Producto {
  final String nombre;
  final String precio;
  final String categoria;
  final String imagen;
  final String color;
  final bool destacado;

  const Producto({
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.imagen,
    required this.color,
    required this.destacado,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      nombre: json['nombre'] as String,
      precio: json['precio'] as String,
      categoria: json['categoria'] as String,
      imagen: json['imagen'] as String? ?? '',
      color: json['color'] as String,
      destacado: json['destacado'] as bool? ?? false,
    );
  }
}
