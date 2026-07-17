import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../servicios/auth_service.dart';

class PantallaSeguridad extends StatefulWidget {
  const PantallaSeguridad({super.key});

  @override
  State<PantallaSeguridad> createState() => _PantallaSeguridadState();
}

class _PantallaSeguridadState extends State<PantallaSeguridad> {
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);

  final AuthService _authService = AuthService();

  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();

  String _email = '';
  bool _correoVerificado = false;
  bool _verificacionEnviada = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargarEstado();
  }

  Future<void> _cargarEstado() async {
    final usuario = _authService.usuarioActual;
    final datos = await _authService.obtenerPerfil();
    if (mounted) {
      setState(() {
        _email = usuario?.email ?? '';
        _correoVerificado = datos?['correoVerificado'] as bool? ?? false;
      });
    }
  }

  Future<void> _enviarVerificacion() async {
    try {
      await _authService.enviarVerificacionCorreo();
      setState(() => _verificacionEnviada = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Correo de verificacion enviado. Revisa tu bandeja de entrada.'),
            backgroundColor: Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar: $e')),
        );
      }
    }
  }

  Future<void> _confirmarVerificacion() async {
    final verificado = await _authService.verificarCorreo();
    if (!mounted) return;

    if (verificado) {
      setState(() {
        _correoVerificado = true;
        _verificacionEnviada = false;
      });
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: primaryGreen, size: 28),
              const SizedBox(width: 12),
              const Text('Cuenta verificada', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text('Tu cuenta ha sido verificada exitosamente. Ahora puedes acceder a todas las funcionalidades.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Continuar', style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Aun no has verificado tu correo. Revisa tu bandeja de entrada.'),
          backgroundColor: Colors.orange.shade600,
        ),
      );
    }
  }

  Future<void> _cambiarContrasena() async {
    final current = _currentPasswordCtrl.text.trim();
    final nueva = _newPasswordCtrl.text.trim();

    if (current.isEmpty || nueva.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes completar todos los campos')),
      );
      return;
    }

    if (nueva.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La nueva contrasena debe tener al menos 6 caracteres')),
      );
      return;
    }

    setState(() => _guardando = true);

    try {
      await _authService.cambiarContrasena(current, nueva);
      _currentPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: primaryGreen, size: 28),
                const SizedBox(width: 12),
                const Text('Cambio exitoso', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            content: const Text('Tu contrasena ha sido cambiada exitosamente.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Continuar', style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final mensaje = e is FirebaseAuthException
            ? _mensajeErrorAuth(e.code)
            : 'Error al cambiar la contrasena';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String _mensajeErrorAuth(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
        return 'La contrasena actual es incorrecta';
      case 'weak-password':
        return 'La nueva contrasena es muy debil. Usa al menos 6 caracteres';
      case 'requires-recent-login':
        return 'Por seguridad, vuelve a iniciar sesion antes de cambiar la contrasena';
      default:
        return 'Error al cambiar la contrasena';
    }
  }

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Seguridad y Contrasena',
          style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Seccion: Correo
            _construirTituloSeccion('CORREO ELECTRONICO'),
            const SizedBox(height: 8),
            _construirCampoBloqueado(
              _email,
              Icons.email_outlined,
            ),
            const SizedBox(height: 24),

            // Seccion: Verificacion
            _construirTituloSeccion('VERIFICACION DE CUENTA'),
            const SizedBox(height: 12),
            if (_correoVerificado)
              _construirChipVerificado()
            else ...[
              _construirBotonVerificacion(),
              if (_verificacionEnviada)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: OutlinedButton.icon(
                    onPressed: _confirmarVerificacion,
                    icon: const Icon(Icons.verified_outlined, size: 20),
                    label: const Text('Ya verifique mi correo'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      side: BorderSide(color: primaryGreen),
                    ),
                  ),
                ),
            ],

            const SizedBox(height: 32),

            // Seccion: Cambiar contrasena
            _construirTituloSeccion('CAMBIAR CONTRASENA'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _construirCampoContrasena(
                    'Contrasena actual',
                    _currentPasswordCtrl,
                    Icons.lock_outline_rounded,
                  ),
                  const SizedBox(height: 16),
                  _construirCampoContrasena(
                    'Nueva contrasena',
                    _newPasswordCtrl,
                    Icons.key_rounded,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _guardando ? null : _cambiarContrasena,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: _guardando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Cambiar contrasena', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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

  Widget _construirTituloSeccion(String titulo) {
    return Text(
      titulo,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade400,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _construirCampoBloqueado(String valor, IconData icono) {
    return TextField(
      controller: TextEditingController(text: valor),
      readOnly: true,
      decoration: InputDecoration(
        prefixIcon: Icon(icono, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }

  Widget _construirCampoContrasena(String label, TextEditingController ctrl, IconData icono) {
    return TextField(
      controller: ctrl,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icono, color: primaryGreen),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryGreen.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryGreen.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryGreen, width: 2),
        ),
      ),
    );
  }

  Widget _construirBotonVerificacion() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _enviarVerificacion,
        icon: const Icon(Icons.mark_email_unread_rounded, size: 22),
        label: const Text('Verificar mi cuenta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber.shade500,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _construirChipVerificado() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: primaryGreen, size: 24),
          const SizedBox(width: 12),
          Text(
            'Cuenta verificada',
            style: TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
