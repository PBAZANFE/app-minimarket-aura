import 'package:flutter/material.dart';
import 'checkbout.dart';
import '../servicios/carrito_service.dart';
import '../servicios/cupon_service.dart';

class PantallaCarrito extends StatefulWidget {
  const PantallaCarrito({super.key});

  @override
  State<PantallaCarrito> createState() => _PantallaCarritoState();
}

class _PantallaCarritoState extends State<PantallaCarrito> {
  final CarritoService _carritoService = CarritoService();
  final CuponService _cuponService = CuponService();
  // Paleta de colores Aura
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

  // Variables de lógica
  final TextEditingController _cuponController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _carritoService.addListener(_onCarritoChanged);
    _cuponService.addListener(_onCarritoChanged);
  }

  @override
  void dispose() {
    _carritoService.removeListener(_onCarritoChanged);
    _cuponService.removeListener(_onCarritoChanged);
    _cuponController.dispose();
    super.dispose();
  }

  void _onCarritoChanged() {
    if (mounted) setState(() {});
  }

  // --- MÉTODOS DE CÁLCULO ---
  double _calcularSubtotal() => _carritoService.subtotal;

  double _calcularDescuento() {
    final aplicado = _cuponService.aplicado;
    if (aplicado == null) return 0;
    return _calcularSubtotal() * aplicado.multiplicadorDescuento;
  }

  double get _costoEnvio {
    final aplicado = _cuponService.aplicado;
    return (aplicado != null && aplicado.envioGratis) ? 0.0 : 1.50;
  }

  double _calcularTotal() {
    double subtotal = _calcularSubtotal();
    if (subtotal == 0) return 0;
    return subtotal - _calcularDescuento() + _costoEnvio;
  }

  // --- MÉTODOS DE ACCIÓN ---
  void _vaciarCarrito() {
    _carritoService.vaciar();
    _cuponService.desactivarTodos();
    setState(() {
      _cuponController.clear();
    });
  }

  void _aplicarCuponManual() {
    String codigo = _cuponController.text.toUpperCase().trim();
    final cupon = _cuponService.obtenerPorCodigo(codigo);
    if (cupon != null) {
      _cuponService.aplicarDescuento(cupon.codigo);
      if (_cuponService.aplicado?.codigo != cupon.codigo) {
        _cuponController.clear();
      }
    } else {
      _cuponService.desaplicarDescuento();
      setState(() => _cuponController.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cupón no válido', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.red.shade500,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Cabecera Personalizada
                _construirCabecera(),

                // Listado desplazable (Productos, Cupones, Resumen)
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 120), // Espacio para el botón flotante
                    children: [
                      _construirListaProductos(),
                      const SizedBox(height: 24),
                      if (_carritoService.items.isNotEmpty) ...[
                        _construirSeccionCupon(),
                        const SizedBox(height: 24),
                        _construirResumenPago(),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // Botón Flotante Fijo "Ir a Pagar"
            if (_carritoService.items.isNotEmpty)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.white,
                        Colors.white.withValues(alpha: 0.9),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                  child: _construirBotonPagar(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // WIDGETS DE LA INTERFAZ
  // ==========================================

  Widget _construirCabecera() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Botón Atrás
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
            ),
          ),
          
          // Título Central
          Column(
            children: [
              Text(
                'Mi Carrito',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                '${_carritoService.cantidadTotal} artículos',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: primaryGreen,
                ),
              ),
            ],
          ),

          // Botón Vaciar
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: Colors.transparent, shape: BoxShape.circle),
            child: InkWell(
              onTap: _carritoService.items.isEmpty ? null : _vaciarCarrito,
              borderRadius: BorderRadius.circular(20),
              child: Icon(
                Icons.delete_sweep_rounded, 
                color: _carritoService.items.isEmpty ? Colors.grey.shade300 : Colors.red.shade500, 
                size: 26
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirListaProductos() {
    if (_carritoService.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.remove_shopping_cart_rounded, size: 80, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text(
                'Tu carrito está vacío',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textLightColor),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_carritoService.items.length, (index) {
        final item = _carritoService.items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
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
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        item.producto.imagen,
                        width: 80,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 80,
                          height: 90,
                          color: Colors.grey.shade100,
                          child: Icon(Icons.image_outlined, size: 40, color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              item.producto.categoria,
                              style: TextStyle(
                                color: primaryGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.producto.nombre,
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
                              Icon(Icons.shopping_bag_outlined, size: 12, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                'Cant: ${item.cantidad}',
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.producto.precio,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    _construirBotonStepper(Icons.remove_rounded, () => _carritoService.actualizarCantidad(index, -1)),
                                    Container(
                                      width: 28,
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${item.cantidad}',
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor),
                                      ),
                                    ),
                                    _construirBotonStepper(Icons.add_rounded, () => _carritoService.actualizarCantidad(index, 1)),
                                  ],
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
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => _carritoService.quitarProducto(index),
                  child: Icon(Icons.close_rounded, color: Colors.grey.shade400, size: 18),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _construirBotonStepper(IconData icono, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Color(0xFF059669),
          shape: BoxShape.circle,
        ),
        child: Icon(icono, size: 16, color: Colors.white),
      ),
    );
  }

  Widget _construirSeccionCupon() {
    final cuponesActivados = _cuponService.activados;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Input y Botón
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.local_activity_rounded, color: primaryGreen, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _cuponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Cupón de descuento',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
                ),
              ),
              ElevatedButton(
                onPressed: _aplicarCuponManual,
                style: ElevatedButton.styleFrom(
                  backgroundColor: textColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                  minimumSize: const Size(0, 36),
                ),
                child: const Text('Aplicar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),

        // Carrusel Horizontal de Cupones Activados
        if (cuponesActivados.isNotEmpty) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              'MIS CUPONES DISPONIBLES',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade400,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(
            height: 115,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: cuponesActivados.map((cupon) {
                final esAplicado = _cuponService.aplicado?.codigo == cupon.codigo;
                return _construirTarjetaCupon(
                  titulo: cupon.descuento,
                  icono: cupon.envioGratis ? Icons.local_shipping_rounded : Icons.sell_rounded,
                  descripcion: cupon.descripcion,
                  codigo: cupon.codigo,
                  activado: esAplicado,
                  onTap: () {
                    _cuponService.aplicarDescuento(cupon.codigo);
                    if (_cuponService.aplicado?.codigo == cupon.codigo) {
                      _cuponController.text = cupon.codigo;
                    } else {
                      _cuponController.clear();
                    }
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _construirTarjetaCupon({
    required String titulo,
    required IconData icono,
    required String descripcion,
    required String codigo,
    required VoidCallback onTap,
    bool activado = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 175,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: activado ? const Color(0xFF059669) : Colors.grey.shade200,
            width: activado ? 2 : 1,
          ),
          boxShadow: activado
              ? [
                  BoxShadow(
                    color: const Color(0xFF059669).withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: primaryGreen, size: 18),
                const SizedBox(width: 6),
                Text(
                  titulo,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: primaryGreen),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                descripcion,
                style: TextStyle(fontSize: 12, color: textLightColor, height: 1.2),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFD1FAE5)),
              ),
              child: Text(
                codigo,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                  color: Colors.green.shade800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirResumenPago() {
    double subtotal = _calcularSubtotal();
    double descuento = _calcularDescuento();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'RESUMEN DE ORDEN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade400,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _construirFilaResumen('Subtotal', 'S/ ${subtotal.toStringAsFixed(2)}', textColor),
              const SizedBox(height: 12),
              _construirFilaResumen(
                'Costo de Envío',
                _costoEnvio == 0 ? 'Gratis' : 'S/ ${_costoEnvio.toStringAsFixed(2)}',
                _costoEnvio == 0 ? primaryGreen : textColor,
                esNegrita: _costoEnvio == 0
              ),
              if (descuento > 0) ...[
                const SizedBox(height: 12),
                _construirFilaResumen('Descuento', '-S/ ${descuento.toStringAsFixed(2)}', primaryGreen, esNegrita: true),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: Colors.grey.shade100, height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  Text(
                    'S/ ${_calcularTotal().toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: primaryGreen),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirFilaResumen(String texto, String valor, Color colorValor, {bool esNegrita = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          texto,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textLightColor),
        ),
        Text(
          valor,
          style: TextStyle(
            fontSize: 14,
            fontWeight: esNegrita ? FontWeight.bold : FontWeight.w600,
            color: colorValor,
          ),
        ),
      ],
    );
  }

  Widget _construirBotonPagar() {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PantallaCheckout()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: primaryGreen.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Text(
                'Ir a Pagar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade800.withValues(alpha: 0.5), // Fondo oscurecido para el precio
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    'S/ ${_calcularTotal().toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}