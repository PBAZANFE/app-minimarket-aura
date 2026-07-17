import 'package:flutter/material.dart';
import '../servicios/pedido_service.dart';
import 'detalle_pedido.dart';

class PantallaMisPedidos extends StatefulWidget {
  const PantallaMisPedidos({super.key});

  @override
  State<PantallaMisPedidos> createState() => _PantallaMisPedidosState();
}

class _PantallaMisPedidosState extends State<PantallaMisPedidos> {
  final PedidoService _pedidoService = PedidoService();
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

  int _tabSeleccionado = 0;

  @override
  void initState() {
    super.initState();
    _pedidoService.inicializar();
    _pedidoService.addListener(_onChanged);
  }

  @override
  void dispose() {
    _pedidoService.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  List<String> get _tabs {
    final enCurso = _pedidoService.enCurso.length;
    final entregados = _pedidoService.entregados.length;
    final cancelados = _pedidoService.cancelados.length;
    return [
      'En curso${enCurso > 0 ? ' ($enCurso)' : ''}',
      'Entregados${entregados > 0 ? ' ($entregados)' : ''}',
      'Cancelados${cancelados > 0 ? ' ($cancelados)' : ''}',
    ];
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diff = ahora.difference(fecha);
    if (diff.inDays == 0) {
      final h = fecha.hour > 12 ? fecha.hour - 12 : (fecha.hour == 0 ? 12 : fecha.hour);
      final amPm = fecha.hour >= 12 ? 'PM' : 'AM';
      return 'Hoy, $h:${fecha.minute.toString().padLeft(2, '0')} $amPm';
    } else if (diff.inDays == 1) {
      return 'Ayer';
    } else {
      final meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
      return '${fecha.day} ${meses[fecha.month - 1]} ${fecha.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: _pedidoService.cargando
            ? const Center(child: CircularProgressIndicator())
            : _pedidoService.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 64, color: Colors.red.shade300),
                        const SizedBox(height: 16),
                        Text(
                          _pedidoService.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.red.shade400),
                        ),
                      ],
                    ),
                  )
                : Column(
                children: [
                  _construirCabecera(),
                  _construirTabs(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.05),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _construirContenidoTab(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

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
          const SizedBox(width: 40),
          Text(
            'Mis Pedidos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          _construirBotonIcono(Icons.tune_rounded, transparente: true),
        ],
      ),
    );
  }

  Widget _construirBotonIcono(IconData icono, {bool transparente = false, VoidCallback? onTap}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: transparente ? Colors.transparent : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
            color: transparente ? Colors.transparent : Colors.grey.shade200),
        boxShadow: transparente
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(20),
        child: Icon(icono, color: textColor, size: 20),
      ),
    );
  }

  Widget _construirTabs() {
    return Container(
      height: 60,
      padding: const EdgeInsets.only(top: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _tabs.length,
        itemBuilder: (context, index) {
          final isSelected = _tabSeleccionado == index;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => setState(() => _tabSeleccionado = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? primaryGreen : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected ? primaryGreen : Colors.grey.shade300,
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: primaryGreen.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Text(
                    _tabs[index],
                    style: TextStyle(
                      color: isSelected ? Colors.white : textLightColor,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _construirContenidoTab() {
    switch (_tabSeleccionado) {
      case 0:
        return _construirListaPedidos(
          pedidos: _pedidoService.enCurso,
          key: const ValueKey('encurso'),
          vacioMensaje: 'No hay pedidos en curso',
        );
      case 1:
        return _construirListaPedidos(
          pedidos: _pedidoService.entregados,
          key: const ValueKey('entregados'),
          vacioMensaje: 'No hay pedidos entregados',
        );
      case 2:
      default:
        return _construirListaPedidos(
          pedidos: _pedidoService.cancelados,
          key: const ValueKey('cancelados'),
          vacioMensaje: 'No hay pedidos cancelados',
        );
    }
  }

  Widget _construirListaPedidos({
    required List<Pedido> pedidos,
    required Key key,
    required String vacioMensaje,
  }) {
    if (pedidos.isEmpty) {
      return Center(
        key: key,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              vacioMensaje,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textLightColor),
            ),
          ],
        ),
      );
    }

    return ListView(
      key: key,
      padding: const EdgeInsets.all(24),
      children: [
        for (final pedido in pedidos) ...[
          _construirTarjetaPedidoDesdeModelo(pedido),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  String _estadoLegible(String estado) {
    switch (estado) {
      case 'entregado':
        return 'Entregado';
      case 'en camino':
        return 'En camino';
      case 'cancelado':
        return 'Cancelado';
      default:
        return 'Preparando';
    }
  }

  Widget _construirTarjetaPedidoDesdeModelo(Pedido pedido) {
    final esEntregado = pedido.estado == 'entregado';
    final esCancelado = pedido.estado == 'cancelado';
    final esEnCamino = pedido.estado == 'en camino';

    Color estadoColor;
    Color estadoFondo;
    IconData estadoIcono;

    switch (pedido.estado) {
      case 'entregado':
        estadoColor = primaryGreen;
        estadoFondo = const Color(0xFFECFDF5);
        estadoIcono = Icons.check_circle_rounded;
        break;
      case 'en camino':
        estadoColor = Colors.blue.shade600;
        estadoFondo = Colors.blue.shade50;
        estadoIcono = Icons.local_shipping_rounded;
        break;
      case 'cancelado':
        estadoColor = Colors.red.shade600;
        estadoFondo = Colors.red.shade50;
        estadoIcono = Icons.cancel_rounded;
        break;
      default: // preparando
        estadoColor = Colors.amber.shade700;
        estadoFondo = Colors.amber.shade50;
        estadoIcono = Icons.inventory_2_rounded;
    }

    return _construirTarjetaPedido(
      orden: pedido.id,
      estadoTexto: _estadoLegible(pedido.estado),
      estadoIcono: estadoIcono,
      estadoColor: estadoColor,
      estadoFondo: estadoFondo,
      articulos: '${pedido.cantidadArticulos} artículo${pedido.cantidadArticulos != 1 ? 's' : ''}',
      fecha: _formatearFecha(pedido.fechaPedido),
      descripcion: pedido.descripcion,
      totalTitulo: esEntregado ? 'Total pagado' : 'Total a pagar',
      total: 'S/ ${pedido.total.toStringAsFixed(2)}',
      botonPrimarioTexto: esEntregado ? 'Repetir' : (esCancelado ? 'Ver detalle' : (esEnCamino ? 'Rastrear' : 'Ver detalle')),
      esBotonSolido: !esEntregado && !esCancelado,
      esBotonRepetir: esEntregado,
      onTapBoton: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => PantallaDetallePedido(pedido: pedido)),
        );
      },
    );
  }

  Widget _construirTarjetaPedido({
    required String orden,
    required String estadoTexto,
    required IconData estadoIcono,
    required Color estadoColor,
    required Color estadoFondo,
    required String articulos,
    required String fecha,
    String? descripcion,
    String totalTitulo = 'Total a pagar',
    required String total,
    required String botonPrimarioTexto,
    bool esBotonSolido = false,
    bool esBotonRepetir = false,
    VoidCallback? onTapBoton,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Orden $orden',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: estadoFondo,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: estadoColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(estadoIcono, size: 14, color: estadoColor),
                    const SizedBox(width: 6),
                    Text(
                      estadoTexto,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: estadoColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Icon(Icons.shopping_bag_rounded, size: 28, color: Colors.grey.shade400),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      articulos,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fecha,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textLightColor),
                    ),
                    if (descripcion != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        descripcion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade100, height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalTitulo,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textLightColor),
                  ),
                  Text(
                    total,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: esBotonSolido ? primaryGreen : textColor,
                    ),
                  ),
                ],
              ),
              if (esBotonRepetir)
                OutlinedButton.icon(
                  onPressed: onTapBoton,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(botonPrimarioTexto),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryGreen,
                    backgroundColor: const Color(0xFFECFDF5),
                    side: const BorderSide(color: Color(0xFFD1FAE5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                )
              else if (esBotonSolido)
                ElevatedButton(
                  onPressed: onTapBoton,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: primaryGreen.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text(botonPrimarioTexto, style: const TextStyle(fontWeight: FontWeight.bold)),
                )
              else
                OutlinedButton(
                  onPressed: onTapBoton,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text(botonPrimarioTexto, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
