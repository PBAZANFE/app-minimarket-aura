import 'dart:async';
import 'package:flutter/material.dart';
import 'pantalla_catalogo.dart';
import 'perfil/mis_pedidos.dart';
import 'pantalla_perfil.dart';
import 'carrito/carrito.dart';
import 'servicios/carrito_service.dart';
import 'servicios/favoritos_service.dart';
import 'modelos/producto.dart';
import 'servicios/producto_service.dart';
import 'servicios/pedido_service.dart';

class PantallaPrincipal extends StatefulWidget {
  final int initialTab;
  const PantallaPrincipal({super.key, this.initialTab = 0});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  final CarritoService _carritoService = CarritoService();
  final PageController _pageController = PageController();
  int _paginaActual = 0;
  late int _indiceNav;
  String _categoriaSeleccionada = 'Todos';
  List<Producto> _productosDestacados = [];
  Timer? _timer;
  final FavoritosService _favoritosService = FavoritosService();
  final ProductoService _productoService = ProductoService();

  // Paleta de colores minimalista y verde
  static const Color primaryGreen = Color(0xFF059669);
  static const Color bgColor = Color(0xFFF9FAFB);
  static const Color textColor = Color(0xFF111827);

  final List<Widget> _ofertas = const [
    _BannerOferta(
      titulo: 'Descuentos de\nFin de Semana',
      subtitulo: 'Hasta 30% dscto. en orgánicos.',
      colorInicio: Color(0xFF059669),
      colorFin: Color(0xFF10B981),
      icono: Icons.eco,
      etiqueta: '🌱 Oferta Fresca',
    ),
    _BannerOferta(
      titulo: '2x1 en\nBebidas',
      subtitulo: 'Lleva 2 y paga solo 1. ¡Aprovecha!',
      colorInicio: Color(0xFFF43F5E),
      colorFin: Color(0xFFFB7185),
      icono: Icons.local_drink,
      etiqueta: '🥤 Promo Líquida',
    ),
    _BannerOferta(
      titulo: 'Frutas Frescas\nal 50%',
      subtitulo: 'Selección especial de frutas de estación.',
      colorInicio: Color(0xFFF59E0B),
      colorFin: Color(0xFFFBBF24),
      icono: Icons.apple,
      etiqueta: '🍎 Oferta Natural',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _indiceNav = widget.initialTab;
    _iniciarAutoSlide();
    _productoService.addListener(_onProductosActualizados);
    _onProductosActualizados();
    _iniciarPedidoListener();
  }

  void _iniciarPedidoListener() {
    final pedidoService = PedidoService();
    pedidoService.inicializar();
    pedidoService.onPedidoCancelado = (pedido) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(Icons.cancel_rounded, size: 48, color: Colors.red.shade400),
          title: const Text('Pedido cancelado'),
          content: Text(
            'Tu pedido ${pedido.id} ha sido cancelado por el administrador. Tu dinero fue reembolsado',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    };
  }

  void _onProductosActualizados() {
    if (!mounted) return;
    setState(() {
      _productosDestacados = _productoService.destacados;
    });
  }

  void _toggleFavorito(String nombre) {
    final eraFavorito = _favoritosService.isFavorito(nombre);
    _favoritosService.toggle(nombre);
    if (!eraFavorito) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.favorite, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Agregado a favoritos',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 1),
          backgroundColor: const Color(0xFF064E3B),
        ),
      );
    }
    setState(() {});
  }

  void _iniciarAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (_pageController.hasClients) {
        final nextPage = (_paginaActual + 1) % _ofertas.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _productoService.removeListener(_onProductosActualizados);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_productoService.cargando && _productosDestacados.isEmpty) {
      return const Scaffold(
        backgroundColor: bgColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Row(
          children: [
            Icon(Icons.eco_rounded, color: primaryGreen, size: 28),
            SizedBox(width: 10),
            Text(
              'Minimarket Aura',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: _carritoService,
            builder: (context, _) {
              final cantidad = _carritoService.cantidadTotal;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (cantidad > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$cantidad',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined, color: textColor),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PantallaCarrito()),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _indiceNav,
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _construirCarruselOfertas(),
                  const SizedBox(height: 36),
                  const Text(
                    'Categorías',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _construirCategorias(),
                  const SizedBox(height: 36),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Destacados',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          letterSpacing: -0.3,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _categoriaSeleccionada = 'Todos';
                          _indiceNav = 1;
                        }),
                        style: TextButton.styleFrom(
                          foregroundColor: primaryGreen,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Ver todos',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _construirGrillaProductos(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          PantallaCatalogo(categoriaInicial: _categoriaSeleccionada),
          const PantallaMisPedidos(),
          const PantallaPerfil(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFD1FAE5),
          selectedIndex: _indiceNav,
          onDestinationSelected: (index) => setState(() => _indiceNav = index),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_filled, color: primaryGreen),
                label: 'Inicio'),
            NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view_rounded, color: primaryGreen),
                label: 'Catálogo'),
            NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag_rounded, color: primaryGreen),
                label: 'Pedidos'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: primaryGreen),
                label: 'Perfil'),
          ],
        ),
      ),
    );
  }

  Widget _construirCarruselOfertas() {
    return Column(
      children: [
        SizedBox(
          height: 248,
          child: PageView.builder(
            controller: _pageController,
            physics: const PageScrollPhysics(),
            onPageChanged: (index) => setState(() => _paginaActual = index),
            itemCount: _ofertas.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _ofertas[index],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _ofertas.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              height: 8,
              width: _paginaActual == index ? 24 : 8,
              decoration: BoxDecoration(
                color: _paginaActual == index
                    ? primaryGreen
                    : primaryGreen.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirCategorias() {
    final categorias = [
      {
        'icono': Icons.apple_outlined,
        'nombre': 'Frutas y Verduras',
        'color': const Color(0xFF10B981)
      },
      {
        'icono': Icons.restaurant_outlined,
        'nombre': 'Carnes',
        'color': const Color(0xFFF87171)
      },
      {
        'icono': Icons.lunch_dining_outlined,
        'nombre': 'Embutidos',
        'color': const Color(0xFFF472B6)
      },
      {
        'icono': Icons.kitchen_outlined,
        'nombre': 'Lácteos',
        'color': const Color(0xFF0EA5E9)
      },
      {
        'icono': Icons.inventory_2_outlined,
        'nombre': 'Abarrotes',
        'color': const Color(0xFFD1D5DB)
      },
      {
        'icono': Icons.local_drink_outlined,
        'nombre': 'Bebidas',
        'color': const Color(0xFFF43F5E)
      },
      {
        'icono': Icons.wine_bar_outlined,
        'nombre': 'Licores',
        'color': const Color(0xFFA78BFA)
      },
      {
        'icono': Icons.ac_unit_outlined,
        'nombre': 'Congelados',
        'color': const Color(0xFF38BDF8)
      },
      {
        'icono': Icons.cleaning_services_outlined,
        'nombre': 'Limpieza',
        'color': const Color(0xFF818CF8)
      },
      {
        'icono': Icons.health_and_safety_outlined,
        'nombre': 'Higiene y Salud',
        'color': const Color(0xFF60A5FA)
      },
    ];

    void irACatalogo(String categoria) {
      setState(() {
        _categoriaSeleccionada = categoria;
        _indiceNav = 1;
      });
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categorias.length,
        itemBuilder: (context, index) {
          final cat = categorias[index];
          final Color color = cat['color'] as Color;
          return Padding(
            padding: const EdgeInsets.only(right: 20),
            child: GestureDetector(
              onTap: () => irACatalogo(cat['nombre'] as String),
              child: Column(
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withValues(alpha: 0.15)),
                    ),
                    child: Icon(
                      cat['icono'] as IconData,
                      color: color,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cat['nombre'] as String,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _construirGrillaProductos(BuildContext context) {
    final productos = _productosDestacados;

    if (productos.isEmpty) {
      return const SizedBox.shrink();
    }

    int columnas = MediaQuery.of(context).size.width > 600 ? 3 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnas,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final prod = productos[index];
        final catColor = prod.colorObj;
        final agotado = prod.agotado;

        return Container(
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
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Center(
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: prod.imagen.isNotEmpty
                                  ? Image.network(
                                      prod.imagen,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          width: double.infinity,
                                          color: const Color(0xFFF3F4F6),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              value: loadingProgress.expectedTotalBytes != null
                                                  ? loadingProgress.cumulativeBytesLoaded /
                                                      loadingProgress.expectedTotalBytes!
                                                  : null,
                                              color: catColor,
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: double.infinity,
                                          color: const Color(0xFFF3F4F6),
                                          child: Center(
                                            child: Icon(
                                              Icons.image_not_supported_outlined,
                                              size: 32,
                                              color: Colors.grey.shade400,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : Container(
                                      width: double.infinity,
                                      height: double.infinity,
                                      decoration: BoxDecoration(
                                        color: catColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.image_outlined,
                                          size: 50,
                                          color: catColor.withValues(alpha: 0.4),
                                        ),
                                      ),
                                    ),
                            ),
                            if (agotado)
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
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
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        prod.categoria,
                        style: TextStyle(
                          color: catColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prod.nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF111827),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 12, color: Color(0xFF6B7280)),
                        SizedBox(width: 4),
                        Text(
                          '10-15 MIN',
                          style: TextStyle(
                              fontSize: 10, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          prod.precio,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF111827),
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
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _toggleFavorito(prod.nombre),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Icon(
                          _favoritosService.isFavorito(prod.nombre)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          key: ValueKey(_favoritosService.isFavorito(prod.nombre)),
                          color: Colors.pink.shade400,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BannerOferta extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final Color colorInicio;
  final Color colorFin;
  final IconData icono;
  final String etiqueta;

  const _BannerOferta({
    required this.titulo,
    required this.subtitulo,
    required this.colorInicio,
    required this.colorFin,
    required this.icono,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [colorInicio, colorFin],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: colorFin.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Icon(icono,
                  size: 120, color: Colors.white.withValues(alpha: 0.1)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    etiqueta,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colorInicio,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Comprar Ahora',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      );
  }
}