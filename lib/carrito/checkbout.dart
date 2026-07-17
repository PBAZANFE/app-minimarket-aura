import 'package:flutter/material.dart';
import '../servicios/carrito_service.dart';
import '../servicios/pago_service.dart';
import '../servicios/pedido_service.dart';
import '../servicios/cupon_service.dart';
import '../servicios/direccion_service.dart';

import '../pantalla_principal.dart';
import '../perfil/direcciones_envio.dart';
import '../perfil/metodos_pago.dart';

class PantallaCheckout extends StatefulWidget {
  const PantallaCheckout({super.key});

  @override
  State<PantallaCheckout> createState() => _PantallaCheckoutState();
}

class _PantallaCheckoutState extends State<PantallaCheckout> {
  final CarritoService _carritoService = CarritoService();
  final PagoService _pagoService = PagoService();
  final CuponService _cuponService = CuponService();
  final DireccionService _direccionService = DireccionService();
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

  // Estados de la pantalla
  String _metodoPagoSeleccionado = '';
  bool _isProcessing = false;
  bool _isSuccess = false;
  String _ultimoPedidoId = '#AURA-0000';
  final TextEditingController _efectivoController = TextEditingController();

  double get _subtotalReal => _carritoService.subtotal;

  double get _descuentoReal {
    final aplicado = _cuponService.aplicado;
    if (aplicado == null) return 0;
    return aplicado.calcularDescuento(_subtotalReal);
  }

  double get _costoEnvio {
    final aplicado = _cuponService.aplicado;
    return (aplicado != null && aplicado.esEnvioGratis) ? 0.0 : 1.50;
  }

  double get _totalReal => _subtotalReal - _descuentoReal + _costoEnvio;
  int get _cantidadItems => _carritoService.cantidadTotal;

  @override
  void initState() {
    super.initState();
    _carritoService.addListener(_onChanged);
    _pagoService.addListener(_onChanged);
    _cuponService.addListener(_onChanged);
    _direccionService.addListener(_onChanged);
    _direccionService.cargarDirecciones();
  }

  @override
  void dispose() {
    _carritoService.removeListener(_onChanged);
    _pagoService.removeListener(_onChanged);
    _cuponService.removeListener(_onChanged);
    _direccionService.removeListener(_onChanged);
    _efectivoController.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _validarYConfirmar() {
    if (_direccionService.predeterminada == null) {
      _mostrarAlerta('Dirección requerida', 'Agrega una dirección de envío antes de confirmar el pedido.');
      return;
    }

    if (_metodoPagoSeleccionado.isEmpty) {
      _mostrarAlerta('Método de pago requerido', 'Selecciona un método de pago para continuar.');
      return;
    }

    if (_metodoPagoSeleccionado == 'efectivo') {
      final montoTexto = _efectivoController.text.trim();
      if (montoTexto.isEmpty) {
        _mostrarAlerta('Monto requerido', 'Ingresa el monto con el que vas a pagar en efectivo.');
        return;
      }
      final monto = double.tryParse(montoTexto);
      if (monto == null || monto < _totalReal) {
        _mostrarAlerta('Monto insuficiente', 'El monto ingresado debe ser igual o mayor al total a pagar (S/ ${_totalReal.toStringAsFixed(2)}).');
        return;
      }
    }

    _confirmarPedido();
  }

  void _mostrarAlerta(String titulo, String mensaje) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700, size: 24),
            const SizedBox(width: 12),
            Expanded(child: Text(titulo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor))),
          ],
        ),
        content: Text(mensaje, style: TextStyle(fontSize: 14, color: textLightColor, height: 1.4)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: primaryGreen),
            child: const Text('Entendido', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmarPedido() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 1500));

    final dir = _direccionService.predeterminada;
    final cupon = _cuponService.aplicado;

    final items = _carritoService.items.map((item) {
      return PedidoItem(
        productoId: item.producto.id,
        titulo: item.producto.nombre,
        imagen: item.producto.imagen,
        precio: item.producto.precio,
        cantidad: item.cantidad,
      );
    }).toList();

    final pedido = await PedidoService().registrarPedido(
      direccion: dir?.direccion ?? '',
      referencia: dir?.referencia ?? '',
      receptor: dir?.receptor ?? '',
      telefono: dir?.telefonoReceptor ?? '',
      subtotal: _subtotalReal,
      descuento: _descuentoReal,
      envio: _costoEnvio,
      total: _totalReal,
      metodoPago: _metodoPagoSeleccionado,
      items: items,
      cuponId: cupon?.id,
      cuponDescuento: _descuentoReal,
    );

    if (pedido != null) {
      _carritoService.vaciar();
      if (cupon != null) {
        await _cuponService.marcarComoUsado(cupon.id);
      }
      CuponService().desactivarTodos();

      if (mounted) {
        setState(() {
          _ultimoPedidoId = pedido.id;
          _isProcessing = false;
          _isSuccess = true;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Error al registrar el pedido. Intenta de nuevo.'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  void _irAPedidos() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const PantallaPrincipal(initialTab: 2)),
      (route) => route.isFirst,
    );
  }

  void _volverAlInicio() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isSuccess ? Colors.white : bgColor,
      body: SafeArea(
        // AnimatedSwitcher maneja la transición suave (fade) entre el checkout y el éxito
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _isSuccess
              ? _construirPantallaExito(key: const ValueKey('exito'))
              : _construirPantallaCheckout(key: const ValueKey('checkout')),
        ),
      ),
    );
  }

  // ==========================================
  // PANTALLA PRINCIPAL: CHECKOUT
  // ==========================================
  Widget _construirPantallaCheckout({required Key key}) {
    return Stack(
      key: key,
      children: [
        Column(
          children: [
            // Cabecera Personalizada
            _construirCabecera(),

            // Contenido Deslizable
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                children: [
                  // 1. SECCIÓN: DIRECCIÓN
                  _construirTituloSeccion('Entregar en', accionTexto: 'Cambiar', onAccion: _irADirecciones),
                  const SizedBox(height: 12),
                  _construirTarjetaDireccion(),
                  const SizedBox(height: 24),

                  // 2. SECCIÓN: MÉTODO DE PAGO
                  _construirTituloSeccion('Método de pago', accionTexto: 'Cambiar', onAccion: _irAMetodosPago),
                  const SizedBox(height: 12),
                  
                  _construirOpcionPago(
                    valor: 'tarjeta',
                    titulo: _pagoService.tarjetaPredeterminada != null
                        ? '•••• ${_pagoService.tarjetaPredeterminada!.ultimosDigitos}'
                        : '•••• 4242',
                    subtitulo: _pagoService.tarjetaPredeterminada != null
                        ? _formatearTipoTarjeta(_pagoService.tarjetaPredeterminada!.tipo)
                        : 'Débito/Crédito',
                    icono: _pagoService.tarjetaPredeterminada != null
                        ? _construirIconoTarjeta(_pagoService.tarjetaPredeterminada!.tipo)
                        : _construirIconoTarjeta('visa'),
                  ),
                  const SizedBox(height: 12),
                  
                  _construirOpcionPago(
                    valor: 'yape',
                    titulo: 'Billetera Digital',
                    subtitulo: 'Yape, Plin. Te mostraremos el QR.',
                    icono: _construirIconoContenedor(Icons.qr_code_scanner_rounded, Colors.purple),
                  ),
                  const SizedBox(height: 12),
                  
                  _construirOpcionPago(
                    valor: 'efectivo',
                    titulo: 'Efectivo',
                    subtitulo: 'Paga al recibir el pedido.',
                    icono: _construirIconoContenedor(Icons.payments_rounded, Colors.green),
                    esEfectivo: true,
                    efectivoController: _efectivoController,
                  ),
                  const SizedBox(height: 24),

                  // 3. SECCIÓN: RESUMEN FINAL
                  _construirTituloSeccion('Resumen'),
                  const SizedBox(height: 12),
                  _construirResumen(),
                ],
              ),
            ),
          ],
        ),

        // Botón Flotante de Confirmar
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
                  bgColor,
                  bgColor.withValues(alpha: 0.9),
                  bgColor.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _validarYConfirmar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: primaryGreen.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        'Confirmar Pedido - S/ ${_totalReal.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // PANTALLA: ÉXITO (POST-COMPRA)
  // ==========================================
  Widget _construirPantallaExito({required Key key}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animación simple de rebote para el check usando TweenAnimationBuilder
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: child,
              );
            },
            child: Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: Color(0xFFECFDF5), // emerald-50
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle_rounded, color: primaryGreen, size: 64),
            ),
          ),
          const SizedBox(height: 24),
          
          Text(
            '¡Pedido Confirmado!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          
          Text(
            'Tu orden $_ultimoPedidoId ha sido recibida y ya la estamos preparando.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textLightColor,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          
          // Tarjeta de Tiempo Estimado
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIEMPO ESTIMADO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade400,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '30 - 45 minutos',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.timer_rounded, color: primaryGreen, size: 36),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Botones de acción
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _irAPedidos,
              style: ElevatedButton.styleFrom(
                backgroundColor: textColor,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Ir a pedidos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _volverAlInicio,
            style: TextButton.styleFrom(foregroundColor: textLightColor),
            child: const Text(
              'Volver al inicio',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGETS DE ESTRUCTURA Y COMPONENTES
  // ==========================================

  Widget _construirCabecera() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.9),
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Text(
            'Finalizar Compra',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor, letterSpacing: -0.5),
          ),
          const SizedBox(width: 40), // Espaciador
        ],
      ),
    );
  }

  Widget _construirTituloSeccion(String titulo, {String? accionTexto, VoidCallback? onAccion}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade400,
              letterSpacing: 1,
            ),
          ),
          if (accionTexto != null)
            InkWell(
              onTap: onAccion,
              child: Text(
                accionTexto,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _iconoParaTipo(String tipo) {
    switch (tipo) {
      case 'casa':
        return Icons.home_rounded;
      case 'trabajo':
        return Icons.work_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  void _irADirecciones() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (ctx) => const PantallaDirecciones()),
    );
  }

  void _irAMetodosPago() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (ctx) => const PantallaMetodosPago()),
    );
  }

  Widget _construirTarjetaDireccion() {
    final dir = _direccionService.predeterminada;
    final icono = dir != null ? _iconoParaTipo(dir.tipo) : Icons.home_rounded;
    final titulo = dir?.titulo ?? 'Sin dirección';
    final linea1 = dir?.direccion.split('\n').first ?? 'Agrega una dirección de envío';
    final persona = dir?.receptor ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFECFDF5),
              shape: BoxShape.circle,
            ),
            child: Icon(icono, color: primaryGreen),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  linea1,
                  style: TextStyle(fontSize: 12, color: textLightColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      persona.isNotEmpty ? '$persona • ' : '',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade400),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Llega hoy, 30-45 min',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirOpcionPago({
    required String valor,
    required String titulo,
    required String subtitulo,
    required Widget icono,
    bool esEfectivo = false,
    TextEditingController? efectivoController,
  }) {
    final bool isSelected = _metodoPagoSeleccionado == valor;

    return Column(
      children: [
        InkWell(
          onTap: () {
            if (valor != 'efectivo') _efectivoController.clear();
            setState(() => _metodoPagoSeleccionado = valor);
          },
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFECFDF5).withValues(alpha: 0.5) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? primaryGreen : Colors.grey.shade200,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                icono,
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                      const SizedBox(height: 2),
                      Text(subtitulo, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textLightColor)),
                    ],
                  ),
                ),
                // Custom Radio Check
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isSelected ? primaryGreen : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: isSelected ? primaryGreen : Colors.grey.shade300, width: 2),
                  ),
                  child: isSelected ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                ),
              ],
            ),
          ),
        ),
        
        // Desplegable condicional para el Efectivo
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: (esEfectivo && isSelected)
              ? Padding(
                  padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.attach_money_rounded, color: Colors.grey.shade400, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: efectivoController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            decoration: InputDecoration(
                              hintText: '¿Con cuánto vas a pagar?',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _construirResumen() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          _construirFilaResumen('Subtotal ($_cantidadItems artículo${_cantidadItems != 1 ? 's' : ''})', 'S/ ${_subtotalReal.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          _construirFilaResumen(
            'Costo de Envío',
            _costoEnvio == 0 ? 'Gratis' : 'S/ ${_costoEnvio.toStringAsFixed(2)}',
          ),
          if (_descuentoReal > 0) ...[
            const SizedBox(height: 12),
            _construirFilaResumen('Descuento', '-S/ ${_descuentoReal.toStringAsFixed(2)}'),
          ],
          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade100, height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total a Pagar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
              Text('S/ ${_totalReal.toStringAsFixed(2)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: primaryGreen)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirFilaResumen(String titulo, String valor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textLightColor)),
        Text(valor, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
      ],
    );
  }

  // ==========================================
  // HELPERS DE DISEÑO (Iconos)
  // ==========================================

  static const Map<String, String> _urlsTarjetas = {
    'visa': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191883/visa_payment_method_card_icon_142729_vxkdhy.png',
    'mastercard': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191854/mastercard_payment_method_card_icon_142734_bicvxr.png',
    'amex': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191851/1490135020-american-express_82257_natbll.png',
    'discover': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191851/discover_payment_method_icon_142757_hxmadv.png',
  };

  Widget _construirIconoTarjeta(String tipo) {
    final url = _urlsTarjetas[tipo];
    if (url == null) {
      return Container(
        width: 48, height: 32,
        decoration: BoxDecoration(color: Colors.grey.shade700, borderRadius: BorderRadius.circular(6)),
        alignment: Alignment.center,
        child: const Icon(Icons.credit_card, size: 20, color: Colors.white),
      );
    }
    return Container(
      width: 48, height: 32,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6)),
      clipBehavior: Clip.antiAlias,
      child: Image.network(url, fit: BoxFit.cover),
    );
  }

  String _formatearTipoTarjeta(String tipo) {
    switch (tipo) {
      case 'visa': return 'Visa';
      case 'mastercard': return 'Mastercard';
      case 'amex': return 'American Express';
      case 'discover': return 'Discover';
      default: return 'Débito/Crédito';
    }
  }

  Widget _construirIconoContenedor(IconData icono, MaterialColor colorBase) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colorBase.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorBase.shade100),
      ),
      child: Icon(icono, color: colorBase.shade600, size: 24),
    );
  }
}