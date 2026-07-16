import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'pantalla_principal.dart';
import 'pantalla_recuperar_password.dart';
import 'pantalla_registro.dart';
import 'servicios/auth_service.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _mensajeError = '';
  bool _passwordVisible = false;
  bool _isSuccess = false;
  bool _cargando = false;

  Future<void> _iniciarSesion() async {
    setState(() => _mensajeError = '');

    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    try {
      await _authService.iniciarSesion(
        correo: _correoController.text,
        password: _passwordController.text,
      );
      _mostrarExitoYNavegar();
    } on FirebaseAuthException catch (e) {
      setState(() {
        _cargando = false;
        _mensajeError = e.code == 'invalid-credential'
            ? 'Correo o contraseña incorrectos'
            : e.code == 'user-not-found'
                ? 'No existe una cuenta con este correo'
                : e.code == 'wrong-password'
                    ? 'Contraseña incorrecta'
                    : 'Error al iniciar sesión: ${e.message}';
      });
    } catch (e) {
      setState(() {
        _cargando = false;
        _mensajeError = 'Error de conexión. Intenta de nuevo.';
      });
    }
  }

  void _mostrarExitoYNavegar() async {
    setState(() {
      _cargando = false;
      _isSuccess = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const PantallaPrincipal(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Paleta de colores Aura Minimalista
    const Color primaryGreen = Color(0xFF059669);
    const Color textColor = Color(0xFF111827);
    const Color textLightColor = Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ==========================================
          // CONTENIDO PRINCIPAL DEL LOGIN
          // ==========================================
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo y Saludo
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFD1FAE5)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          size: 48,
                          color: primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Bienvenido a Aura',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Inicia sesión o regístrate para continuar',
                        style: TextStyle(
                          fontSize: 14,
                          color: textLightColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Formulario de Credenciales
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Mensaje de Error
                            if (_mensajeError.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFFECACA)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _mensajeError,
                                        style: const TextStyle(
                                          color: Color(0xFFB91C1C),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Input Correo
                            TextFormField(
                              controller: _correoController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: _construirDecoracionInput(
                                labelText: 'Correo electrónico',
                                icono: Icons.email_outlined,
                                primaryGreen: primaryGreen,
                                textLightColor: textLightColor,
                                tieneError: _mensajeError.isNotEmpty,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'El correo es obligatorio';
                                if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value.trim())) {
                                  return 'Ingresa un correo válido';
                                }
                                return null;
                              },
                              onChanged: (_) => setState(() => _mensajeError = ''), // Limpiar error al escribir
                            ),
                            const SizedBox(height: 16),

                            // Input Contraseña
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_passwordVisible,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: _construirDecoracionInput(
                                labelText: 'Contraseña',
                                icono: Icons.lock_outline_rounded,
                                primaryGreen: primaryGreen,
                                textLightColor: textLightColor,
                                tieneError: _mensajeError.isNotEmpty,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _passwordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                    color: textLightColor,
                                    size: 22,
                                  ),
                                  onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'La contraseña es obligatoria';
                                return null;
                              },
                              onChanged: (_) => setState(() => _mensajeError = ''), // Limpiar error al escribir
                            ),
                            
                            // Olvidaste contraseña
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const PantallaRecuperarPassword()),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '¿Olvidaste tu contraseña?',
                                  style: TextStyle(
                                    color: primaryGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Botón Ingresar
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _cargando ? null : _iniciarSesion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryGreen,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: primaryGreen.withValues(alpha: 0.7),
                                  disabledForegroundColor: Colors.white70,
                                  elevation: 4,
                                  shadowColor: primaryGreen.withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _cargando
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                      )
                                    : const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Ingresar',
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                          SizedBox(width: 8),
                                          Icon(Icons.arrow_forward_rounded, size: 20),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Enlace de Registro
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '¿No tienes una cuenta?',
                            style: TextStyle(fontSize: 14, color: textLightColor, fontWeight: FontWeight.w500),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const PantallaRegistro()),
                              );
                            },
                            child: Text(
                              'Regístrate aquí',
                              style: TextStyle(
                                fontSize: 14,
                                color: primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ==========================================
          // OVERLAY DE ÉXITO (Oculto por defecto)
          // ==========================================
          if (_isSuccess)
            Container(
              color: Colors.white,
              width: double.infinity,
              height: double.infinity,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Color(0xFFECFDF5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.eco_rounded, size: 40, color: Color(0xFF059669)),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Iniciando sesión...',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        color: Color(0xFF059669),
                        strokeWidth: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Helper para generar el estilo de los inputs (Floating Label simulado)
  InputDecoration _construirDecoracionInput({
    required String labelText,
    required IconData icono,
    required Color primaryGreen,
    required Color textLightColor,
    required bool tieneError,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(color: textLightColor, fontWeight: FontWeight.w500),
      prefixIcon: Icon(icono, color: textLightColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: tieneError ? const Color(0xFFFEF2F2) : const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      
      // Bordes
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: tieneError ? const Color(0xFFFECACA) : Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: tieneError ? const Color(0xFFEF4444) : primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
      ),
    );
  }
}