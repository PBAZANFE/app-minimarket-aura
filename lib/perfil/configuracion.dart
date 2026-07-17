import 'package:flutter/material.dart';
import 'editar_perfil.dart';
import 'seguridad.dart';

class PantallaConfiguracion extends StatefulWidget {
  const PantallaConfiguracion({super.key});

  @override
  State<PantallaConfiguracion> createState() => _PantallaConfiguracionState();
}

class _PantallaConfiguracionState extends State<PantallaConfiguracion> {
  // Paleta de colores minimalista
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

  // Estados visuales para los interruptores
  bool _notificacionesActivas = true;
  bool _ofertasActivas = true;
  bool _modoOscuro = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Cabecera Personalizada
            _construirCabecera(),

            // Lista de configuraciones
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // SECCIÓN: CUENTA
                  _construirTituloSeccion('CUENTA'),
                  _construirGrupoOpciones([
                    _construirItemOpcion(
                      icono: Icons.person_outline_rounded,
                      titulo: 'Editar Perfil',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PantallaEditarPerfil()),
                        );
                      },
                    ),
                    _construirDivider(),
                    _construirItemOpcion(
                      icono: Icons.lock_outline_rounded,
                      titulo: 'Seguridad y Contraseña',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PantallaSeguridad()),
                        );
                      },
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // SECCIÓN: PREFERENCIAS
                  _construirTituloSeccion('PREFERENCIAS'),
                  _construirGrupoOpciones([
                    _construirItemOpcion(
                      icono: Icons.notifications_none_rounded,
                      titulo: 'Notificaciones Push',
                      trailing: _construirSwitch(_notificacionesActivas, (val) {
                        setState(() => _notificacionesActivas = val);
                      }),
                      onTap: () {
                        setState(() => _notificacionesActivas = !_notificacionesActivas);
                      },
                    ),
                    _construirDivider(),
                    _construirItemOpcion(
                      icono: Icons.local_offer_outlined,
                      titulo: 'Recibir Ofertas',
                      trailing: _construirSwitch(_ofertasActivas, (val) {
                        setState(() => _ofertasActivas = val);
                      }),
                      onTap: () {
                        setState(() => _ofertasActivas = !_ofertasActivas);
                      },
                    ),
                    _construirDivider(),
                    _construirItemOpcion(
                      icono: Icons.dark_mode_outlined,
                      titulo: 'Modo Oscuro',
                      trailing: _construirSwitch(_modoOscuro, (val) {
                        setState(() => _modoOscuro = val);
                      }),
                      onTap: () {
                        setState(() => _modoOscuro = !_modoOscuro);
                      },
                    ),
                    _construirDivider(),
                    _construirItemOpcion(
                      icono: Icons.language_rounded,
                      titulo: 'Idioma',
                      trailing: Row(
                        children: [
                          Text('Español', style: TextStyle(color: textLightColor, fontWeight: FontWeight.w500)),
                          const SizedBox(width: 8),
                          Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300),
                        ],
                      ),
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // SECCIÓN: SOPORTE
                  _construirTituloSeccion('SOPORTE E INFORMACIÓN'),
                  _construirGrupoOpciones([
                    _construirItemOpcion(
                      icono: Icons.help_outline_rounded,
                      titulo: 'Centro de Ayuda',
                      onTap: () {},
                    ),
                    _construirDivider(),
                    _construirItemOpcion(
                      icono: Icons.description_outlined,
                      titulo: 'Términos y Condiciones',
                      onTap: () {},
                    ),
                    _construirDivider(),
                    _construirItemOpcion(
                      icono: Icons.info_outline_rounded,
                      titulo: 'Acerca de Aura',
                      trailing: Text('v1.0.0', style: TextStyle(color: textLightColor, fontWeight: FontWeight.w500)),
                      onTap: () {},
                    ),
                  ]),
                  
                  const SizedBox(height: 32),

                  // ZONA DE PELIGRO
                  Center(
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red.shade600,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text(
                        'Eliminar mi cuenta',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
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
        color: Colors.white.withValues(alpha: 0.8),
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
          Text(
            'Configuración',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(width: 40), // Espaciador para centrar el título
        ],
      ),
    );
  }

  Widget _construirTituloSeccion(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        titulo,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade400,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _construirGrupoOpciones(List<Widget> hijos) {
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: hijos,
        ),
      ),
    );
  }

  Widget _construirItemOpcion({
    required IconData icono,
    required String titulo,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icono, size: 22, color: Colors.grey.shade600),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              // Si enviamos un trailing (Switch, texto, etc), lo pinta. Si no, pinta la flechita.
              trailing ?? Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 60), // Margen para alinear con el texto, no con el ícono
      child: Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey.shade100,
      ),
    );
  }

  Widget _construirSwitch(bool valor, ValueChanged<bool> onChange) {
    return SizedBox(
      height: 24,
      width: 44,
      child: Transform.scale(
        scale: 0.8, // Escalar el switch para que se vea más delicado
        child: Switch(
          value: valor,
          onChanged: onChange,
          activeThumbColor: Colors.white,
          activeTrackColor: primaryGreen,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.grey.shade300,
          trackOutlineColor: WidgetStateProperty.resolveWith<Color>((states) {
            return Colors.transparent; // Quitar el borde nativo del Switch en M3
          }),
        ),
      ),
    );
  }
}