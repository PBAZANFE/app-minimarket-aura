import 'package:flutter/material.dart';
import 'servicios/cupon_service.dart';

class PantallaCupones extends StatefulWidget {
  const PantallaCupones({super.key});

  @override
  State<PantallaCupones> createState() => _PantallaCuponesState();
}

class _PantallaCuponesState extends State<PantallaCupones> {
  final CuponService _cuponService = CuponService();
  final Color primaryGreen = const Color(0xFF059669);
  final Color lightGreen = const Color(0xFF10B981);
  final Color accentColor = const Color(0xFF047857);
  final Color bgColor = const Color(0xFFF9FAFB);

  String _filtroSeleccionado = 'Disponibles';
  final List<String> _filtros = ['Disponibles', 'Usados', 'Expirados'];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cuponService.addListener(_onChanged);
    _inicializar();
  }

  Future<void> _inicializar() async {
    await _cuponService.cargarCupones();
    if (mounted) setState(() => _cargando = false);
  }

  @override
  void dispose() {
    _cuponService.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  String _tipoDisplay(String tipo) {
    switch (tipo) {
      case 'porcentaje':
        return 'Online y Tienda';
      case 'monto_fijo':
        return 'Online y Tienda';
      case 'envio_gratis':
        return 'Solo Online';
      case 'dos_por_uno':
        return 'Online y Tienda';
      case 'producto_gratis':
        return 'Solo Online';
      case 'regalo':
        return 'Regalo Especial';
      default:
        return 'Online y Tienda';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _construirCabecera(),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF059669)))
                : SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 16, bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _construirSeccionDescuentos(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _construirCabecera() {
    return ClipPath(
      clipper: _CabeceraClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF10B981), Color(0xFF059669)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 40),
        child: Column(
          children: [
            const Row(
              children: [
                _BotonVolver(),
                Expanded(
                  child: Text(
                    '¡Canjéalos en tienda y online!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filtros.length,
                itemBuilder: (context, index) {
                  final filtro = _filtros[index];
                  final isSelected = _filtroSeleccionado == filtro;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => setState(() => _filtroSeleccionado = filtro),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? accentColor : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? accentColor : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          filtro,
                          style: TextStyle(
                            color: isSelected ? Colors.white : primaryGreen,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirSeccionDescuentos() {
    List<CuponCliente> cupones;
    String titulo;
    IconData icono;

    switch (_filtroSeleccionado) {
      case 'Usados':
        cupones = _cuponService.usados;
        titulo = 'Cupones usados';
        icono = Icons.check_circle_outline_rounded;
        break;
      case 'Expirados':
        cupones = _cuponService.expirados;
        titulo = 'Cupones expirados';
        icono = Icons.timer_off_rounded;
        break;
      default:
        cupones = _cuponService.disponibles;
        titulo = 'Cupones disponibles';
        icono = Icons.local_offer_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                titulo,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
              ),
              const SizedBox(width: 6),
              Icon(icono, color: primaryGreen, size: 18),
            ],
          ),
          const SizedBox(height: 16),
          if (cupones.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No hay cupones aquí',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
                ),
              ),
            )
          else
            ...cupones.map((cc) {
              final g = _cuponService.getGlobal(cc.cuponId);
              if (g == null) return const SizedBox.shrink();
              return _construirTarjetaCupon(cc, g);
            }),
        ],
      ),
    );
  }

  Widget _construirTarjetaCupon(CuponCliente cc, CuponGlobal g) {
    final bool esAplicado = _cuponService.aplicado?.id == g.id;
    final bool esDisponible = cc.estado == 'disponible';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: esAplicado ? primaryGreen : Colors.grey.shade200,
          width: esAplicado ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (esAplicado ? primaryGreen : Colors.black).withValues(alpha: esAplicado ? 0.1 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipPath(
        clipper: _TicketVerticalClipper(),
        child: Stack(
          children: [
            Positioned(
              top: 15,
              left: -35,
              child: Transform.rotate(
                angle: -0.785398,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 4),
                  color: esAplicado ? primaryGreen.withValues(alpha: 0.15) : lightGreen.withValues(alpha: 0.15),
                  child: Text(
                    _tipoDisplay(g.tipo),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: primaryGreen),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                          image: g.imagen.isNotEmpty
                              ? DecorationImage(image: NetworkImage(g.imagen), fit: BoxFit.cover)
                              : null,
                        ),
                        child: g.imagen.isEmpty
                            ? Icon(Icons.shopping_basket_outlined, color: Colors.grey.shade400, size: 32)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: esAplicado ? accentColor : primaryGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                g.descuento,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              g.descripcion,
                              style: const TextStyle(
                                color: Color(0xFF374151),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (esDisponible)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _cuponService.aplicarCupon(g.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: esAplicado ? const Color(0xFFECFDF5) : Colors.white,
                          foregroundColor: primaryGreen,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: primaryGreen, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (esAplicado) ...[
                              const Icon(Icons.check_circle_rounded, size: 18),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              esAplicado ? 'Cupón aplicado' : 'Aplicar cupón',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- CLIPPERS ---

class _BotonVolver extends StatelessWidget {
  const _BotonVolver();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
      ),
    );
  }
}

class _CabeceraClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 30);
    var controlPoint = Offset(size.width / 2, size.height + 10);
    var endPoint = Offset(size.width, size.height - 30);
    path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, endPoint.dx, endPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _TicketVerticalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.addArc(
      Rect.fromCircle(center: const Offset(0, 80), radius: 8),
      -1.57,
      3.14,
    );
    path.addArc(
      Rect.fromCircle(center: Offset(size.width, 80), radius: 8),
      1.57,
      3.14,
    );
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
