import 'package:flutter/material.dart';
import '../servicios/favoritos_service.dart';
import '../servicios/carrito_service.dart';
import '../servicios/producto_service.dart';
import '../modelos/producto.dart';

class PantallaFavoritos extends StatefulWidget {
  const PantallaFavoritos({super.key});

  @override
  State<PantallaFavoritos> createState() => _PantallaFavoritosState();
}

class _PantallaFavoritosState extends State<PantallaFavoritos> {
  final FavoritosService _favoritosService = FavoritosService();
  final CarritoService _carritoService = CarritoService();
  final ProductoService _productoService = ProductoService();

  static const Color bgColor = Color(0xFFF9FAFB);
  static const Color textColor = Color(0xFF111827);

  @override
  void initState() {
    super.initState();
    _productoService.addListener(_onProductosActualizados);
  }

  void _onProductosActualizados() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _productoService.removeListener(_onProductosActualizados);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _favoritosService,
      builder: (context, _) {
        if (_productoService.cargando) {
          return const Scaffold(
            backgroundColor: bgColor,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final todos = _productoService.productos;
        final favoritosNombres = _favoritosService.favoritos;
        final productos = todos.where((p) => favoritosNombres.contains(p.nombre)).toList();

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: const Text(
              'Mis Favoritos',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                letterSpacing: -0.5,
              ),
            ),
          ),
          body: productos.isEmpty
              ? _construirEstadoVacio()
              : _construirGrilla(productos),
        );
      },
    );
  }

  Widget _construirGrilla(List<Producto> productos) {
    int columnas = MediaQuery.of(context).size.width > 600 ? 3 : 2;

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnas,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.82,
      ),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final prod = productos[index];
        final agotado = prod.agotado;
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: prod.imagen.isNotEmpty
                          ? Image.network(
                              prod.imagen,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: const Color(0xFFF3F4F6),
                                child: Center(
                                  child: Icon(Icons.image_not_supported_outlined,
                                      size: 32, color: Colors.grey.shade400),
                                ),
                              ),
                            )
                          : Container(
                              color: const Color(0xFFF3F4F6),
                              child: Center(
                                child: Icon(Icons.image_outlined,
                                    size: 48, color: Colors.grey.shade300),
                              ),
                            ),
                    ),
                    if (agotado)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.55),
                            child: const Center(
                              child: Text(
                                'AGOTADO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prod.nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          prod.precio,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: textColor,
                          ),
                        ),
                        Material(
                          color: agotado ? Colors.grey.shade300 : const Color(0xFF064E3B),
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: agotado
                                ? null
                                : () {
                                    if (!_carritoService.agregarProducto(prod)) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Row(
                                            children: [
                                              Icon(Icons.inventory_2_outlined, color: Colors.white, size: 18),
                                              SizedBox(width: 8),
                                              Text('Producto agotado', style: TextStyle(fontWeight: FontWeight.w600)),
                                            ],
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          duration: const Duration(seconds: 2),
                                          backgroundColor: const Color(0xFFDC2626),
                                        ),
                                      );
                                    }
                                  },
                            child: SizedBox(
                              height: 32,
                              width: 32,
                              child: Icon(Icons.add,
                                  color: agotado ? Colors.grey.shade500 : Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (agotado)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Agotado',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
      },
    );
  }

  Widget _construirEstadoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.favorite_border_rounded,
                size: 64, color: Colors.red.shade300),
          ),
          const SizedBox(height: 24),
          const Text(
            'No tienes favoritos aún',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el corazón en cualquier producto\npara guardarlo aquí.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
