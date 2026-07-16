import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'servicios/auth_service.dart';

class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _confirmarController = TextEditingController();
  bool _passwordVisible = false;
  bool _confirmarVisible = false;
  bool _cargando = false;
  bool _isSuccess = false;
  String _mensajeError = '';

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _cargando = true;
      _mensajeError = '';
    });

    try {
      final partes = _nombreController.text.trim().split(' ');
      final nombre = partes.first;
      final apellido = partes.sublist(1).join(' ');

      await _authService.registrar(
        nombre: nombre,
        apellido: apellido,
        correo: _emailController.text,
        telefono: _telefonoController.text,
        password: _passwordController.text,
      );

      setState(() {
        _cargando = false;
        _isSuccess = true;
      });

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) Navigator.pop(context);
      });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _cargando = false;
        _mensajeError = e.code == 'email-already-in-use'
            ? 'Este correo ya está registrado'
            : e.code == 'weak-password'
                ? 'La contraseña es muy débil'
                : 'Error al registrar: ${e.message}';
      });
    } catch (e) {
      setState(() {
        _cargando = false;
        _mensajeError = 'Error de conexión. Intenta de nuevo.';
      });
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmarController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF059669);
    const Color textColor = Color(0xFF111827);
    const Color textLightColor = Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                        child: const Icon(Icons.person_add_rounded, size: 40, color: primaryGreen),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Crear cuenta',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: textColor, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Completa tus datos para registrarte',
                        style: TextStyle(fontSize: 14, color: textLightColor, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 40),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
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
                                        style: const TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            TextFormField(
                              controller: _nombreController,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: _construirInput(
                                labelText: 'Nombre completo',
                                icono: Icons.person_outline_rounded,
                                primaryGreen: primaryGreen,
                                textLightColor: textLightColor,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'El nombre es obligatorio';
                                if (v.trim().length < 3) return 'Mínimo 3 caracteres';
                                if (!v.trim().contains(' ')) return 'Ingresa nombre y apellido';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: _construirInput(
                                labelText: 'Correo electrónico',
                                icono: Icons.email_outlined,
                                primaryGreen: primaryGreen,
                                textLightColor: textLightColor,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'El correo es obligatorio';
                                if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(v.trim())) {
                                  return 'Ingresa un correo válido (ej: usuario@correo.com)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _telefonoController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: InputDecoration(
                                labelText: 'Número de teléfono',
                                labelStyle: TextStyle(color: textLightColor, fontWeight: FontWeight.w500),
                                prefixIcon: Container(
                                  width: 72,
                                  margin: const EdgeInsets.only(left: 4, right: 4),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '+51',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF9FAFB),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: primaryGreen, width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'El teléfono es obligatorio';
                                if (!RegExp(r'^9\d{8}$').hasMatch(v.trim())) return 'Debe empezar con 9 y tener 9 dígitos';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_passwordVisible,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: _construirInput(
                                labelText: 'Contraseña',
                                icono: Icons.lock_outline_rounded,
                                primaryGreen: primaryGreen,
                                textLightColor: textLightColor,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _passwordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                    color: textLightColor,
                                    size: 22,
                                  ),
                                  onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'La contraseña es obligatoria';
                                if (v.length < 6) return 'Mínimo 6 caracteres';
                                if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Al menos una mayúscula';
                                if (!RegExp(r'[0-9]').hasMatch(v)) return 'Al menos un número';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _confirmarController,
                              obscureText: !_confirmarVisible,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              decoration: _construirInput(
                                labelText: 'Confirmar contraseña',
                                icono: Icons.lock_outline_rounded,
                                primaryGreen: primaryGreen,
                                textLightColor: textLightColor,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _confirmarVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                    color: textLightColor,
                                    size: 22,
                                  ),
                                  onPressed: () => setState(() => _confirmarVisible = !_confirmarVisible),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Confirma tu contraseña';
                                if (v != _passwordController.text) return 'Las contraseñas no coinciden';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                'Al registrarte aceptas nuestros Términos y Condiciones y Política de Privacidad.',
                                style: TextStyle(fontSize: 12, color: textLightColor, height: 1.4),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _cargando ? null : _registrar,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: textColor,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: textColor.withValues(alpha: 0.7),
                                  disabledForegroundColor: Colors.white70,
                                  elevation: 4,
                                  shadowColor: textColor.withValues(alpha: 0.3),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                                          Text('Crear cuenta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('¿Ya tienes una cuenta?', style: TextStyle(fontSize: 14, color: textLightColor, fontWeight: FontWeight.w500)),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Inicia sesión',
                              style: TextStyle(fontSize: 14, color: primaryGreen, fontWeight: FontWeight.bold),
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
                      child: const Icon(Icons.check_rounded, size: 40, color: Color(0xFF059669)),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Cuenta creada con éxito',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Serás redirigido al inicio de sesión',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(color: Color(0xFF059669), strokeWidth: 3),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _construirInput({
    required String labelText,
    required IconData icono,
    required Color primaryGreen,
    required Color textLightColor,
    Widget? suffixIcon,
    bool tieneError = false,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(color: textLightColor, fontWeight: FontWeight.w500),
      prefixIcon: Icon(icono, color: textLightColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: tieneError ? const Color(0xFFFEF2F2) : const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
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
