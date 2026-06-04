import 'package:flutter/material.dart';
import 'modelos/producto.dart';
import 'servicios/carga_productos.dart';

class PantallaCatalogo extends StatefulWidget {
  final String categoriaInicial;

  const PantallaCatalogo({super.key, this.categoriaInicial = 'Frutas y Verduras'});

  @override
  State<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends State<PantallaCatalogo> {
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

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
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final productos = await CargaProductos.cargarProductos();
    if (!mounted) return;
    setState(() {
      _todosLosProductos = productos;
      _cargando = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCategory());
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
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Producto> _filtrarProductos() {
    var productos = _todosLosProductos;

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
        double precioA =
            double.parse(a.precio.replaceAll('\$', ''));
        double precioB =
            double.parse(b.precio.replaceAll('\$', ''));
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
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnas,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final prod = productos[index];
        final colorBase = Color(int.parse(prod.color.replaceFirst('#', '0xFF')));

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: prod.imagen.isNotEmpty
                        ? Image.network(
                            prod.imagen,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: colorBase.withValues(alpha: 0.1),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 40,
                                color: colorBase.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  prod.nombre,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: textColor,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      prod.precio,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: primaryGreen,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ],
            ),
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
