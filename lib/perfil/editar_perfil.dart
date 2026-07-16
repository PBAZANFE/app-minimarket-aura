import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../servicios/auth_service.dart';
import '../pantalla_login.dart';

class PantallaEditarPerfil extends StatefulWidget {
  const PantallaEditarPerfil({super.key});

  @override
  State<PantallaEditarPerfil> createState() => _PantallaEditarPerfilState();
}

class _PantallaEditarPerfilState extends State<PantallaEditarPerfil> {
  static const _cloudName = 'dt48jxzvc';
  static const _uploadPreset = 'fotos-perfil';

  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);

  final AuthService _authService = AuthService();

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _fechaNacCtrl = TextEditingController();

  String _photoUrl = '';
  String _customerId = '';
  bool _editando = false;
  bool _guardando = false;
  bool _subiendoFoto = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final datos = await _authService.obtenerPerfil();
    if (datos == null) return;
    setState(() {
      _nombreCtrl.text = datos['nombre'] as String? ?? '';
      _apellidoCtrl.text = datos['apellido'] as String? ?? '';
      _telefonoCtrl.text = datos['telefono'] as String? ?? '';
      _fechaNacCtrl.text = datos['fechaNacimiento'] as String? ?? '';
      _photoUrl = datos['photoUrl'] as String? ?? '';
      _customerId = datos['customerId'] as String? ?? '';
    });
  }

  Future<void> _seleccionarFoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _subiendoFoto = true);

    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', picked.path));

      final response = await request.send();
      final body = jsonDecode(await response.stream.bytesToString());

      if (response.statusCode == 200) {
        setState(() => _photoUrl = body['secure_url'] as String);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al subir: ${body['error']?['message'] ?? 'Desconocido'}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al subir imagen: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _subiendoFoto = false);
    }
  }

  Future<void> _guardarCambios() async {
    setState(() => _guardando = true);
    try {
      await _authService.actualizarPerfil(
        nombre: _nombreCtrl.text.trim(),
        apellido: _apellidoCtrl.text.trim(),
        telefono: _telefonoCtrl.text.trim(),
        fechaNacimiento: _fechaNacCtrl.text.trim(),
        photoUrl: _photoUrl,
      );
      setState(() => _editando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil actualizado correctamente'),
            backgroundColor: Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _seleccionarFecha() async {
    final fechaActual = _fechaNacCtrl.text.isNotEmpty
        ? DateTime.tryParse(_fechaNacCtrl.text)
        : null;
    final picked = await showDatePicker(
      context: context,
      initialDate: fechaActual ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Selecciona tu fecha de nacimiento',
      cancelText: 'Cancelar',
      confirmText: 'Seleccionar',
    );
    if (picked != null) {
      setState(() {
        _fechaNacCtrl.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<bool> _confirmarSalir() async {
    if (!_editando) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Descartar cambios?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text('Si sales ahora, los cambios no guardados se perderán.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir editando'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Descartar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _telefonoCtrl.dispose();
    _fechaNacCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_editando,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final salir = await _confirmarSalir();
        if (salir && mounted) nav.pop();
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
            onPressed: () async {
              final nav = Navigator.of(context);
              final salir = await _confirmarSalir();
              if (salir && mounted) nav.pop();
            },
          ),
          title: Text(
            'Editar Perfil',
            style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: 20),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _editando
                  ? TextButton(
                      onPressed: _guardando ? null : _guardarCambios,
                      child: _guardando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Guardar',
                              style: TextStyle(
                                color: primaryGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                    )
                  : IconButton(
                      onPressed: () => setState(() => _editando = true),
                      icon: Icon(Icons.edit_rounded, color: primaryGreen),
                      tooltip: 'Editar perfil',
                    ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Foto de perfil
              _construirSeccionFoto(),

              const SizedBox(height: 32),

              // Campos
              _construirCampo('Nombre', _nombreCtrl, Icons.person_outline_rounded, TextInputType.name),
              const SizedBox(height: 16),
              _construirCampo('Apellido', _apellidoCtrl, Icons.person_outline_rounded, TextInputType.name),
              const SizedBox(height: 16),
              _construirCampo('Teléfono', _telefonoCtrl, Icons.phone_outlined, TextInputType.phone),
              const SizedBox(height: 16),
              _construirCampoFecha('Fecha de nacimiento', _fechaNacCtrl, Icons.cake_outlined),

              const SizedBox(height: 24),

              // Customer ID (solo lectura)
              if (_customerId.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, color: Colors.grey.shade500, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        'ID Cliente: $_customerId',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Desloguear sesiones
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    final confirmar = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Text('Cerrar todas las sesiones', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        content: const Text('Se cerrará sesión en todos tus dispositivos. Deberás volver a iniciar sesión.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cerrar sesiones', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                    if (confirmar == true) {
                      await _authService.cerrarSesion();
                      if (mounted) {
                        nav.pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const PantallaLogin()),
                          (_) => false,
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('Cerrar sesión en todos los dispositivos'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    side: BorderSide(color: Colors.red.shade200),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirSeccionFoto() {
    return GestureDetector(
      onTap: _editando && !_subiendoFoto ? _seleccionarFoto : null,
      child: Center(
        child: Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFECFDF5),
                border: Border.all(color: _editando ? primaryGreen : Colors.grey.shade200, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                image: _photoUrl.isNotEmpty
                    ? DecorationImage(image: NetworkImage(_photoUrl), fit: BoxFit.cover)
                    : null,
              ),
              child: _photoUrl.isEmpty
                  ? Icon(Icons.person_rounded, size: 56, color: primaryGreen.withValues(alpha: 0.4))
                  : null,
            ),
            if (_subiendoFoto)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withValues(alpha: 0.4)),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                  ),
                ),
              ),
            if (_editando && !_subiendoFoto)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _construirCampo(String label, TextEditingController ctrl, IconData icono, TextInputType tipo) {
    return TextField(
      controller: ctrl,
      keyboardType: tipo,
      readOnly: !_editando,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icono, color: _editando ? primaryGreen : Colors.grey.shade400),
        filled: true,
        fillColor: _editando ? Colors.white : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _editando ? primaryGreen : Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _editando ? primaryGreen.withValues(alpha: 0.5) : Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryGreen, width: 2),
        ),
      ),
    );
  }

  Widget _construirCampoFecha(String label, TextEditingController ctrl, IconData icono) {
    return TextField(
      controller: ctrl,
      readOnly: true,
      onTap: _editando ? _seleccionarFecha : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icono, color: _editando ? primaryGreen : Colors.grey.shade400),
        suffixIcon: _editando
            ? Icon(Icons.calendar_today_rounded, color: primaryGreen, size: 20)
            : null,
        filled: true,
        fillColor: _editando ? Colors.white : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _editando ? primaryGreen : Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _editando ? primaryGreen.withValues(alpha: 0.5) : Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryGreen, width: 2),
        ),
      ),
    );
  }
}
