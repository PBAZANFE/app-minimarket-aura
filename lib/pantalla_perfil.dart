import 'dart:math';
import 'package:flutter/material.dart';
import 'perfil/direcciones_envio.dart';
import 'perfil/metodos_pago.dart';
import 'perfil/configuracion.dart';
import 'perfil/favoritos.dart';
import 'perfil/qr_usuario.dart';
import 'pantalla_cupones.dart';
import 'pantalla_login.dart';
import 'servicios/auth_service.dart';
import 'servicios/cupon_service.dart';

class PantallaPerfil extends StatefulWidget {
  const PantallaPerfil({super.key});

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> {
  // Paleta de colores minimalista y verde
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

  final CuponService _cuponService = CuponService();
  final AuthService _authService = AuthService();
  int _puntosAura = 0;

  String _nombre = '';
  String _correo = '';
  String _photoUrl = '';
  bool _correoVerificado = false;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    final datos = await _authService.obtenerPerfil();
    if (datos != null && mounted) {
      setState(() {
        _nombre = datos['nombre'] as String? ?? '';
        _correo = datos['correo'] as String? ?? _authService.usuarioActual?.email ?? '';
        _photoUrl = datos['photoUrl'] as String? ?? '';
        _correoVerificado = datos['correoVerificado'] as bool? ?? false;
        _puntosAura = datos['puntosAura'] as int? ?? 0;
      });
    }
  }

  void _mostrarModalCanjearPuntos() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ConstruirModalCanjearPuntos(
        puntosActuales: _puntosAura,
        onCanjear: () async {
          if (_puntosAura < 1000) {
            Navigator.pop(ctx);
            _mostrarAlertaPuntosInsuficientes();
            return;
          }
          _puntosAura -= 1000;
          await _authService.actualizarPuntos(_puntosAura);
          final cupones = _cuponService.cupones;
          final aleatorio = cupones[Random().nextInt(cupones.length)];
          _cuponService.activar(aleatorio.codigo);
          setState(() {});
          if (ctx.mounted) Navigator.pop(ctx);
          _mostrarExitoCanje(aleatorio.descuento, aleatorio.codigo);
        },
      ),
    );
  }

  void _mostrarAlertaPuntosInsuficientes() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade500, size: 28),
            const SizedBox(width: 12),
            const Text('Puntos insuficientes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Necesitas 1,000 Puntos Aura para canjear un cupón. Actualmente tienes $_puntosAura puntos.',
          style: TextStyle(color: Colors.grey.shade700, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _mostrarExitoCanje(String descuento, String codigo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.celebration_rounded, color: primaryGreen, size: 28),
            const SizedBox(width: 12),
            const Text('¡Cupón canjeado!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Has canjeado 1,000 Puntos Aura por:', style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD1FAE5)),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_activity_rounded, color: primaryGreen, size: 24),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(descuento, style: TextStyle(fontWeight: FontWeight.bold, color: primaryGreen, fontSize: 16)),
                      Text(codigo, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green.shade800, fontFamily: 'monospace')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Ve a la pantalla de cupones para activarlo en tu carrito.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Genial', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _mostrarModalQr() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar QR',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim, secondaryAnim, child) {
        return ScaleTransition(
          scale: Tween(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.elasticOut),
          ),
          child: FadeTransition(
            opacity: Tween(begin: 0.0, end: 1.0).animate(anim),
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const PantallaQRUsuario(),
              ),
            ),
          ),
        );
      },
    );
  }

  void _mostrarAlertaVerificacion() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.lock_rounded, color: Colors.amber.shade600, size: 28),
            const SizedBox(width: 12),
            const Text('Verificación requerida', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Debes verificar tu cuenta de correo electrónico para acceder a esta funcionalidad. '
          'Ve a Configuracion > Seguridad > Y verifica tu perfil.',
          style: TextStyle(color: Colors.grey.shade700, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _cerrarSesion() async {
    await _authService.cerrarSesion();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PantallaLogin()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Mi Perfil',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: textColor),
              onPressed: () {},
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera Usuario
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFECFDF5),
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        image: _photoUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(_photoUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _photoUrl.isEmpty
                          ? const Icon(Icons.person_rounded, size: 44, color: Color(0xFF059669))
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: primaryGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, $_nombre',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _correo,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textLightColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _correoVerificado ? const Color(0xFFECFDF5) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _correoVerificado ? const Color(0xFFD1FAE5) : const Color(0xFFFDE68A),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _correoVerificado ? Icons.verified : Icons.warning_amber_rounded,
                              size: 14,
                              color: _correoVerificado ? primaryGreen : Colors.amber.shade700,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _correoVerificado ? 'Cuenta verificada' : 'Cuenta no verificada',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _correoVerificado ? primaryGreen : Colors.amber.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD1FAE5)),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.qr_code_2_rounded, color: primaryGreen, size: 24),
                    onPressed: _mostrarModalQr,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),

          // Tarjetas Resumen (Puntos y Billetera)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Row(
              children: [
                Expanded(
                  child: _construirTarjetaResumen(
                    icono: Icons.toll_rounded,
                    colorIcono: Colors.orange.shade500,
                    fondoIcono: Colors.orange.shade50,
                    titulo: 'Puntos Aura',
                    valor: '$_puntosAura',
                    onTap: _mostrarModalCanjearPuntos,
                    bloqueado: !_correoVerificado,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _cuponService,
                    builder: (context, _) {
                      final activos = _cuponService.activados.length;
                      return _construirTarjetaResumen(
                        icono: Icons.local_activity_rounded,
                        colorIcono: primaryGreen,
                        fondoIcono: const Color(0xFFECFDF5),
                        titulo: 'Mis Cupones',
                        valor: '$activos ${activos == 1 ? 'activo' : 'activos'}',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PantallaCupones()),
                          );
                        },
                        bloqueado: !_correoVerificado,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Menú "Mi Cuenta"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Mi Cuenta',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _construirOpcionMenu(Icons.location_on_rounded, 'Direcciones de Envío',
                    bloqueado: !_correoVerificado,
                    onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PantallaDirecciones()),
                  );
                }),
                _construirOpcionMenu(Icons.credit_card_rounded, 'Métodos de Pago',
                    bloqueado: !_correoVerificado,
                    onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PantallaMetodosPago()),
                  );
                }),
                _construirOpcionMenu(Icons.settings_rounded, 'Configuración',
                    onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PantallaConfiguracion()),
                  );
                }),
                _construirOpcionMenu(Icons.favorite_rounded, 'Favoritos',
                    onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PantallaFavoritos()),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Botón Cerrar Sesión
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _cerrarSesion,
                icon: const Icon(Icons.logout_rounded, size: 22),
                label: const Text(
                  'Cerrar Sesión',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red.shade600,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.red.shade100),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  // Componente Reutilizable: Tarjeta de Resumen (Puntos/Billetera)
  Widget _construirTarjetaResumen({
    required IconData icono,
    required Color colorIcono,
    required Color fondoIcono,
    required String titulo,
    required String valor,
    VoidCallback? onTap,
    bool bloqueado = false,
  }) {
    return GestureDetector(
      onTap: bloqueado ? _mostrarAlertaVerificacion : onTap,
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bloqueado ? Colors.grey.shade100 : fondoIcono,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              bloqueado ? Icons.lock_rounded : icono,
              color: bloqueado ? Colors.grey.shade400 : colorIcono,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: bloqueado ? Colors.grey.shade400 : textLightColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            bloqueado ? 'Bloqueado' : valor,
            style: TextStyle(
              fontSize: bloqueado ? 15 : 20,
              fontWeight: FontWeight.w800,
              color: bloqueado ? Colors.grey.shade400 : textColor,
            ),
          ),
        ],
      ),
      ),
    );
  }

  // Componente Reutilizable: Botón de Menú
  Widget _construirOpcionMenu(IconData icon, String title, {VoidCallback? onTap, bool bloqueado = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: bloqueado ? _mostrarAlertaVerificacion : (onTap ?? () {}),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade100),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bloqueado ? Colors.grey.shade100 : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    bloqueado ? Icons.lock_rounded : icon,
                    color: bloqueado ? Colors.grey.shade400 : Colors.grey.shade600,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: bloqueado ? Colors.grey.shade400 : textColor,
                    ),
                  ),
                ),
                Icon(
                  bloqueado ? Icons.lock_rounded : Icons.chevron_right_rounded,
                  color: bloqueado ? Colors.grey.shade300 : Colors.grey.shade300,
                  size: bloqueado ? 16 : 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

class _ConstruirModalCanjearPuntos extends StatelessWidget {
  final int puntosActuales;
  final VoidCallback onCanjear;

  const _ConstruirModalCanjearPuntos({
    required this.puntosActuales,
    required this.onCanjear,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryGreen = const Color(0xFF059669);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.toll_rounded, color: Colors.orange.shade500, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            'Canjea tus Puntos Aura',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
          ),
          const SizedBox(height: 8),
          Text(
            'Tienes $puntosActuales Puntos Aura',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.orange.shade600),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.card_giftcard_rounded, color: primaryGreen, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1,000 pts = 1 cupón aleatorio',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Recibirás un cupón sorpresa de nuestra colección.',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: puntosActuales >= 1000 ? onCanjear : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade500,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.redeem_rounded, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    puntosActuales >= 1000 ? 'Canjear 1,000 pts' : 'Puntos insuficientes',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}