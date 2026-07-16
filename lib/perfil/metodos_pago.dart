import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../servicios/pago_service.dart';

class PantallaMetodosPago extends StatefulWidget {
  const PantallaMetodosPago({super.key});

  @override
  State<PantallaMetodosPago> createState() => _PantallaMetodosPagoState();
}

class _PantallaMetodosPagoState extends State<PantallaMetodosPago> {
  final PagoService _pagoService = PagoService();
  final Color primaryGreen = const Color(0xFF059669);
  final Color bgColor = const Color(0xFFF9FAFB);
  final Color textColor = const Color(0xFF111827);
  final Color textLightColor = const Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    _pagoService.addListener(_onChanged);
  }

  @override
  void dispose() {
    _pagoService.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _abrirFormulario({Tarjeta? tarjeta}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _FormularioTarjetaSheet(
        tarjeta: tarjeta,
        onGuardar: (ultimosDigitos, vencimiento, tipo, esPred) {
          if (tarjeta != null) {
            _pagoService.actualizar(
              tarjeta.id,
              ultimosDigitos: ultimosDigitos,
              vencimiento: vencimiento,
              tipo: tipo,
              esPredeterminada: esPred,
            );
          } else {
            _pagoService.agregar(Tarjeta(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              ultimosDigitos: ultimosDigitos,
              vencimiento: vencimiento,
              tipo: tipo,
              esPredeterminada: esPred,
            ));
          }
        },
      ),
    );
  }

  void _confirmarEliminar(Tarjeta tarjeta) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.red.shade500, size: 24),
            const SizedBox(width: 12),
            const Text('Eliminar tarjeta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          '¿Eliminar la tarjeta terminada en ${tarjeta.ultimosDigitos}?',
          style: TextStyle(color: Colors.grey.shade700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: Colors.grey.shade600)),
          ),
          TextButton(
            onPressed: () {
              _pagoService.eliminar(tarjeta.id);
              Navigator.pop(ctx);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _establecerPredeterminada(Tarjeta tarjeta) {
    _pagoService.establecerPredeterminada(tarjeta.id);
  }

  @override
  Widget build(BuildContext context) {
    final tarjetas = _pagoService.tarjetas.toList()
      ..sort((a, b) {
        if (a.esPredeterminada) return -1;
        if (b.esPredeterminada) return 1;
        return 0;
      });

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _construirCabecera(),
                Expanded(
                  child: tarjetas.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.credit_card_off_rounded, size: 64, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text('Sin tarjetas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textLightColor)),
                              const SizedBox(height: 8),
                              Text('Agrega tu primera tarjeta', style: TextStyle(fontSize: 14, color: Colors.grey.shade400)),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'TARJETAS GUARDADAS',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade400, letterSpacing: 1.0),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${_pagoService.cantidad} vinculadas',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: primaryGreen),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            for (final tarjeta in tarjetas) ...[
                              _construirTarjetaGuardada(
                                tarjeta: tarjeta,
                                onEdit: () => _abrirFormulario(tarjeta: tarjeta),
                                onDelete: () => _confirmarEliminar(tarjeta),
                                onSetDefault: () => _establecerPredeterminada(tarjeta),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ],
                        ),
                ),
              ],
            ),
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
                      Colors.white,
                      Colors.white.withValues(alpha: 0.9),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _abrirFormulario(),
                    icon: const Icon(Icons.add_card_rounded, size: 22),
                    label: const Text(
                      'Agregar nueva tarjeta',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: textColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: Colors.grey.shade400,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
            ),
          ),
          Text(
            'Mis Tarjetas',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor, letterSpacing: -0.5),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  static const Map<String, String> _urlsTarjetas = {
    'visa': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191883/visa_payment_method_card_icon_142729_vxkdhy.png',
    'mastercard': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191854/mastercard_payment_method_card_icon_142734_bicvxr.png',
    'amex': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191851/1490135020-american-express_82257_natbll.png',
    'discover': 'https://res.cloudinary.com/dt48jxzvc/image/upload/v1784191851/discover_payment_method_icon_142757_hxmadv.png',
  };

  Widget _construirLogoTarjeta(String tipo, {double width = 40, double height = 28}) {
    final url = _urlsTarjetas[tipo];
    if (url == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.credit_card, size: 24, color: Colors.grey.shade500),
      );
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(url, fit: BoxFit.cover),
    );
  }

  Widget _construirTarjetaGuardada({
    required Tarjeta tarjeta,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    required VoidCallback onSetDefault,
  }) {
    final esPred = tarjeta.esPredeterminada;

    return Stack(
      children: [
        GestureDetector(
          onLongPress: esPred ? null : onSetDefault,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: esPred ? primaryGreen : Colors.grey.shade200,
                width: esPred ? 2 : 1,
              ),
              boxShadow: [
                if (esPred)
                  BoxShadow(color: primaryGreen.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))
                else
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _construirLogoTarjeta(tarjeta.tipo, width: 56, height: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '•••• •••• •••• ${tarjeta.ultimosDigitos}',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: onEdit,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: Icon(Icons.edit_rounded, size: 16, color: Colors.grey.shade600),
                                ),
                              ),
                              if (!esPred) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: onDelete,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.red.shade100),
                                    ),
                                    child: Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red.shade400),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Expira ${tarjeta.vencimiento}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textLightColor)),
                      if (!esPred) ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: onSetDefault,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.push_pin_rounded, size: 14, color: primaryGreen.withValues(alpha: 0.6)),
                              const SizedBox(width: 4),
                              Text('Establecer como principal', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: primaryGreen.withValues(alpha: 0.7))),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (esPred)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: const BorderRadius.only(topRight: Radius.circular(22), bottomLeft: Radius.circular(12)),
              ),
              child: const Text('PRINCIPAL', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            ),
          ),
      ],
    );
  }
}

class _FormularioTarjetaSheet extends StatefulWidget {
  final Tarjeta? tarjeta;
  final void Function(String ultimosDigitos, String vencimiento, String tipo, bool esPredeterminada) onGuardar;

  const _FormularioTarjetaSheet({this.tarjeta, required this.onGuardar});

  @override
  State<_FormularioTarjetaSheet> createState() => _FormularioTarjetaSheetState();
}

class _FormularioTarjetaSheetState extends State<_FormularioTarjetaSheet> {
  final Color primaryGreen = const Color(0xFF059669);
  final Color textColor = const Color(0xFF111827);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late bool _esPredeterminada;
  late TextEditingController _numeroController;
  late TextEditingController _vencimientoController;
  late TextEditingController _nombreController;
  bool _cvvVisible = false;
  String _tipoTarjetaDetectada = 'desconocido';

  bool get _esEdicion => widget.tarjeta != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tarjeta;
    _esPredeterminada = t?.esPredeterminada ?? false;
    _numeroController = TextEditingController(text: t != null ? '•••• •••• •••• ${t.ultimosDigitos}' : '');
    _vencimientoController = TextEditingController(text: t?.vencimiento ?? '');
    _nombreController = TextEditingController();
    if (t != null) {
      _tipoTarjetaDetectada = t.tipo;
    }
    _numeroController.addListener(_onNumeroChanged);
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _vencimientoController.dispose();
    _nombreController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final vencimiento = _vencimientoController.text.trim();
    if (vencimiento.isEmpty) return;

    final t = widget.tarjeta;
    final ultimosDigitos = t?.ultimosDigitos ?? _generarUltimosDigitos();
    final tipo = t?.tipo ?? _tipoTarjetaDetectada;

    widget.onGuardar(ultimosDigitos, vencimiento, tipo, _esPredeterminada);
    Navigator.pop(context);
  }

  String _generarUltimosDigitos() {
    final r = DateTime.now().millisecondsSinceEpoch % 10000;
    return r.toString().padLeft(4, '0');
  }

  void _onNumeroChanged() {
    final tipo = _detectarTipo(_numeroController.text);
    if (tipo != _tipoTarjetaDetectada) {
      setState(() => _tipoTarjetaDetectada = tipo);
    }
  }

  String _detectarTipo(String numero) {
    final limpio = numero.replaceAll(RegExp(r'\s+'), '');
    if (limpio.isEmpty) return 'desconocido';
    final first = limpio[0];
    switch (first) {
      case '4': return 'visa';
      case '5': return 'mastercard';
      case '6': return 'discover';
      case '3': return 'amex';
      default: return 'desconocido';
    }
  }

  Widget _construirLogoTarjeta(String tipo, {double width = 40, double height = 28}) {
    final url = _PantallaMetodosPagoState._urlsTarjetas[tipo];
    if (url == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.credit_card, size: 24, color: Colors.grey.shade500),
      );
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(url, fit: BoxFit.cover),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 16),
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _esEdicion ? 'Editar Tarjeta' : 'Agregar Tarjeta',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    Material(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD1FAE5)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lock_rounded, color: primaryGreen, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Tus datos están protegidos y encriptados de forma segura.',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primaryGreen),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (!_esEdicion) ...[
                        _construirLabel('Número de Tarjeta'),
                        TextFormField(
                          controller: _numeroController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
                          validator: (v) => (v == null || v.trim().length < 4) ? 'Número inválido' : null,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'monospace', letterSpacing: 2.0),
                          decoration: _inputDecoration(hint: '0000 0000 0000 0000', prefixWidget: Padding(padding: const EdgeInsets.only(left: 12), child: _construirLogoTarjeta(_tipoTarjetaDetectada))),
                        ),
                        const SizedBox(height: 20),
                        _construirLabel('Nombre en la tarjeta'),
                        TextFormField(
                          controller: _nombreController,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          decoration: _inputDecoration(hint: 'Ej. CARLOS MENDOZA', icono: Icons.person_outline_rounded),
                        ),
                        const SizedBox(height: 20),
                      ],

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _construirLabel('Vencimiento'),
                                TextFormField(
                                  controller: _vencimientoController,
                                  keyboardType: TextInputType.datetime,
                                  textAlign: TextAlign.center,
                                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'monospace'),
                                  decoration: _inputDecoration(hint: 'MM/AA'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _construirLabel('CVV'),
                                TextFormField(
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  obscureText: !_cvvVisible,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'monospace', letterSpacing: 4.0),
                                  decoration: InputDecoration(
                                    hintText: '123',
                                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14, letterSpacing: 0, fontFamily: 'Inter'),
                                    suffixIcon: IconButton(
                                      icon: Icon(_cvvVisible ? Icons.visibility : Icons.info_outline_rounded, size: 18, color: Colors.grey.shade400),
                                      onPressed: () => setState(() => _cvvVisible = !_cvvVisible),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryGreen, width: 2)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _esPredeterminada,
                              activeColor: primaryGreen,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                              onChanged: (val) => setState(() => _esPredeterminada = val!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text('Establecer como tarjeta principal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                        ],
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _guardar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shadowColor: primaryGreen.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            _esEdicion ? 'Actualizar tarjeta' : 'Guardar tarjeta',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, IconData? icono, Widget? prefixWidget}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14, letterSpacing: 0, fontFamily: 'Inter'),
      prefixIcon: prefixWidget ?? (icono != null ? Icon(icono, size: 20, color: Colors.grey.shade400) : null),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryGreen, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 1)),
    );
  }

  Widget _construirLabel(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(texto, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
    );
  }
}
