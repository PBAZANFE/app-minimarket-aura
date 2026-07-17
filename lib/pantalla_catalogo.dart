import 'package:flutter/material.dart';
import 'modelos/producto.dart';
import 'servicios/producto_service.dart';
import 'servicios/carrito_service.dart';
import 'servicios/favoritos_service.dart';

class PantallaCatalogo extends StatefulWidget {
  final String categoriaInicial;

  const PantallaCatalogo({super.key, this.categoriaInicial = 'Todos'});

  @override
  State<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends State<PantallaCatalogo> {
  final CarritoService _carritoService = CarritoService();
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);
  final FavoritosService _favoritosService = FavoritosService();
  final ProductoService _productoService = ProductoService();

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

  late String _categoriaSeleccionada;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _mostrandoBusqueda = false;

  final ScrollController _scrollController = ScrollController();
  String _ordenSeleccionado = 'A - Z';
  final List<String> _opcionesOrden = [
    'A - Z',
    'Z - A',
    'Menor Precio',
    'Mayor Precio'
  ];

  List<Producto> _todosLosProductos = [];
  bool _cargando = true;

  List<String> get _categorias {
    final cats = <String>{'Todos'};
    for (final p in _todosLosProductos) {
      cats.add(p.categoria);
    }
    return cats.toList();
  }

  @override
  void initState() {
    super.initState();
    _categoriaSeleccionada = widget.categoriaInicial;
    _productoService.addListener(_onProductosActualizados);
    _onProductosActualizados();
  }

  void _onProductosActualizados() {
    if (!mounted) return;
    setState(() {
      _todosLosProductos = _productoService.productos;
      _cargando = _productoService.cargando;
    });
    if (!_cargando) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCategory());
    }
  }

  @override
  void didUpdateWidget(covariant PantallaCatalogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.categoriaInicial != oldWidget.categoriaInicial) {
      setState(() => _categoriaSeleccionada = widget.categoriaInicial);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCategory());
    }
  }

  void _scrollToCategory() {
    final index = _categorias.indexOf(_categoriaSeleccionada);
    if (index == -1 || !_scrollController.hasClients) return;
    const chipWidth = 118.0;
    final targetOffset = (index * chipWidth) - 16;
    final maxScroll = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      targetOffset.clamp(0.0, maxScroll),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _productoService.removeListener(_onProductosActualizados);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  double _parsePrecio(String precio) {
    return double.tryParse(
          precio.replaceAll('S/', '').replaceAll('\$', '').trim(),
        ) ??
        0.0;
  }

  List<Producto> _filtrarProductos() {
    var productos = _todosLosProductos.toList();

    if (_categoriaSeleccionada != 'Todos') {
      productos = productos
          .where((p) => p.categoria == _categoriaSeleccionada)
          .toList();
    }

    if (_query.isNotEmpty) {
      productos = productos
          .where((p) =>
              p.nombre.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }

    productos.sort((a, b) {
      if (_ordenSeleccionado == 'A - Z') {
        return a.nombre.compareTo(b.nombre);
      } else if (_ordenSeleccionado == 'Z - A') {
        return b.nombre.compareTo(a.nombre);
      } else {
        double precioA = _parsePrecio(a.precio);
        double precioB = _parsePrecio(b.precio);
        if (_ordenSeleccionado == 'Menor Precio') {
          return precioA.compareTo(precioB);
        } else {
          return precioB.compareTo(precioA);
        }
      }
    });

    return productos;
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final productosFiltrados = _filtrarProductos();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: _mostrandoBusqueda
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: textColor, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Buscar productos...',
                  hintStyle: TextStyle(color: textLightColor, fontSize: 16),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: const Color(0xFFF3F4F6),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: Color(0xFF111827), size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              )
            : Text(
                'Catálogo',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _mostrandoBusqueda ? Icons.close_rounded : Icons.search_rounded,
              color: const Color(0xFF111827),
            ),
            onPressed: () => setState(() {
              _mostrandoBusqueda = !_mostrandoBusqueda;
              if (_mostrandoBusqueda) {
                _searchController.clear();
                _query = '';
              }
            }),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _construirSelectorCategorias(),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${productosFiltrados.length} productos',
                  style: TextStyle(
                    color: textLightColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (String valor) {
                    setState(() => _ordenSeleccionado = valor);
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  offset: const Offset(0, 40),
                  itemBuilder: (BuildContext context) {
                    return _opcionesOrden.map((String opcion) {
                      return PopupMenuItem<String>(
                        value: opcion,
                        child: Text(
                          opcion,
                          style: TextStyle(
                            color: _ordenSeleccionado == opcion
                                ? primaryGreen
                                : textColor,
                            fontWeight: _ordenSeleccionado == opcion
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sort_rounded, size: 18, color: primaryGreen),
                        const SizedBox(width: 6),
                        Text(
                          _ordenSeleccionado,
                          style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: productosFiltrados.isEmpty
                ? _construirMensajeVacio()
                : _construirGrillaProductos(productosFiltrados),
          ),
        ],
      ),
    );
  }

  Widget _construirSelectorCategorias() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            color: textLightColor,
            onPressed: () {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.offset - 200,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemCount: _categorias.length,
              itemBuilder: (context, index) {
                final categoria = _categorias[index];
                final bool isSelected = categoria == _categoriaSeleccionada;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        setState(() => _categoriaSeleccionada = categoria);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? primaryGreen : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected ? primaryGreen : Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          categoria,
                          style: TextStyle(
                            color: isSelected ? Colors.white : textLightColor,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            color: textLightColor,
            onPressed: () {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.offset + 200,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _construirGrillaProductos(List<Producto> productos) {
    int columnas = MediaQuery.of(context).size.width > 600 ? 4 : 2;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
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
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 12, color: textLightColor),
                        const SizedBox(width: 4),
                        Text(
                          '10-15 MIN',
                          style: TextStyle(
                              fontSize: 10, color: textLightColor),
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


  Widget _construirMensajeVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Próximamente',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textLightColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aún no hay productos en esta categoría.',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
