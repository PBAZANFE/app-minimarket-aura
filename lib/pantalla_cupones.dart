import 'package:flutter/material.dart';

class PantallaCupones extends StatefulWidget {
  const PantallaCupones({super.key});

  @override
  State<PantallaCupones> createState() => _PantallaCuponesState();
}

class _PantallaCuponesState extends State<PantallaCupones> {
  // Paleta de colores Aura (Verdes)
  final Color primaryGreen = const Color(0xFF059669); // Verde esmeralda oscuro
  final Color lightGreen = const Color(0xFF10B981); // Verde esmeralda claro
  final Color accentColor = const Color(0xFF047857); // Verde más oscuro para acentos
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);

  String _filtroSeleccionado = 'Mis cupones';
  final List<String> _filtros = [
    'Mis cupones',
    'Cupón Exclusivo',
    'Mes cumpleañero'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // Cabecera curva verde
          _construirCabecera(),
          
          // Contenido desplazable (Lista de Cupones)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 16, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _construirSeccionRegalo(),
                  const SizedBox(height: 24),
                  _construirSeccionDescuentos(),
                  const SizedBox(height: 16),
                  _construirBotonMostrarMas(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. CABECERA CON CURVA ---
  Widget _construirCabecera() {
    return ClipPath(
      clipper: _CabeceraClipper(),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [lightGreen, primaryGreen],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 40),
        child: Column(
          children: [
            // Fila Superior (Título)
            const Row(
              children: [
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
            
            // Barra de Búsqueda
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Busca tus cupones',
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                  prefixIcon: const SizedBox(width: 20), // Espacio en lugar de ícono a la izquierda
                  suffixIcon: Icon(Icons.search_rounded, color: primaryGreen),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Chips de Filtro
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

  // --- 2. SECCIÓN: CUPÓN DE REGALO ---
  Widget _construirSeccionRegalo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Cupón Exclusivo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.star_rounded, color: Colors.amber.shade500, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          
          // Tarjeta de Regalo tipo Ticket
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipPath(
              clipper: _TicketClipper(),
              child: Container(
                color: Colors.white,
                child: Row(
                  children: [
                    // Parte Izquierda (Diseño gráfico)
                    Container(
                      width: 120,
                      height: 160,
                      decoration: BoxDecoration(
                        color: lightGreen.withValues(alpha: 0.1),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -20,
                            left: -20,
                            child: Icon(Icons.eco_rounded, size: 80, color: primaryGreen.withValues(alpha: 0.1)),
                          ),
                          Positioned(
                            bottom: -10,
                            right: -10,
                            child: Icon(Icons.local_offer_rounded, size: 60, color: accentColor.withValues(alpha: 0.1)),
                          ),
                          Center(
                            child: Icon(Icons.card_giftcard_rounded, size: 48, color: primaryGreen),
                          )
                        ],
                      ),
                    ),
                    
                    // Parte Derecha (Info)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'De: Aura',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                            Text(
                              'Para: Ti',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              '¡Tienes\nun regalo!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                                height: 1.1,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text(
                                  'Descúbrelo',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. SECCIÓN: DESCUENTOS INIGUALABLES ---
  Widget _construirSeccionDescuentos() {
    final List<Map<String, dynamic>> cupones = [
      {
        'descuento': '25% dscto',
        'descripcion': 'En Frutas y Verduras Orgánicas (Válido para Manzanas, Plátanos, Tomates, Lechuga)',
        'tipo': 'online y tienda'
      },
      {
        'descuento': '15% dscto',
        'descripcion': 'En Lácteos y Quesos (Válido para Leche Entera, Queso Edam, Yogurt Natural, Mantequilla)',
        'tipo': 'solo online'
      },
      {
        'descuento': '30% dscto',
        'descripcion': 'En Abarrotes seleccionados (Arroz, Fideos, Aceite, Menestras)',
        'tipo': 'online y tienda'
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Descuentos inigualables',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.diamond_rounded, color: Colors.blue.shade400, size: 18),
            ],
          ),
          const SizedBox(height: 16),
          
          // Lista de cupones
          ...cupones.map((cupon) => _construirTarjetaCupon(cupon)),
        ],
      ),
    );
  }

  // Tarjeta individual de Cupón
  Widget _construirTarjetaCupon(Map<String, dynamic> cupon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipPath(
        clipper: _TicketVerticalClipper(),
        child: Stack(
          children: [
            // Etiqueta esquinera (Cinta)
            Positioned(
              top: 15,
              left: -35,
              child: Transform.rotate(
                angle: -0.785398, // -45 grados en radianes
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 4),
                  color: lightGreen.withValues(alpha: 0.15),
                  child: Text(
                    cupon['tipo'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: primaryGreen,
                    ),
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
                      // Placeholder para la imagen del producto
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.shopping_basket_outlined, color: Colors.grey.shade400, size: 32),
                      ),
                      const SizedBox(width: 16),
                      
                      // Textos del Cupón
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: primaryGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                cupon['descuento'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cupon['descripcion'] as String,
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
                  
                  // Botón Activar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryGreen,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: primaryGreen, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Activar cupón',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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

  // --- 4. BOTÓN MOSTRAR MÁS ---
  Widget _construirBotonMostrarMas() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.grey.shade300, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          minimumSize: const Size(double.infinity, 50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Mostrar más cupones',
              style: TextStyle(
                color: Color(0xFF4B5563),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade600),
          ],
        ),
      ),
    );
  }
}

// --- CLIPPERS (Formas personalizadas) ---

// 1. Curva de la cabecera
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

// 2. Muescas horizontales (Ticket de regalo)
class _TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    
    // Muesca Izquierda
    path.addArc(
      Rect.fromCircle(center: Offset(0, size.height / 2), radius: 10),
      -1.57,
      3.14,
    );
    
    // Muesca Derecha
    path.addArc(
      Rect.fromCircle(center: Offset(size.width, size.height / 2), radius: 10),
      1.57,
      3.14,
    );

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// 3. Muescas verticales (Tickets de lista)
class _TicketVerticalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    
    // Muesca Izquierda (un poco más arriba)
    path.addArc(
      Rect.fromCircle(center: const Offset(0, 80), radius: 8),
      -1.57,
      3.14,
    );
    
    // Muesca Derecha (alineada)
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