import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class CuponGlobal {
  final String id;
  final String titulo;
  final String descripcion;
  final String tipo;
  final double valor;
  final bool activo;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final String imagen;
  final int usoMaximo;

  const CuponGlobal({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.tipo,
    required this.valor,
    required this.activo,
    this.fechaInicio,
    this.fechaFin,
    this.imagen = '',
    this.usoMaximo = 1,
  });

  factory CuponGlobal.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CuponGlobal(
      id: doc.id,
      titulo: (data['titulo'] ?? '').toString(),
      descripcion: (data['descripcion'] ?? '').toString(),
      tipo: (data['tipo'] ?? 'porcentaje').toString(),
      valor: (data['valor'] ?? 0).toDouble(),
      activo: data['activo'] == true,
      fechaInicio: _toDateTime(data['fechaInicio']),
      fechaFin: _toDateTime(data['fechaFin']),
      imagen: (data['imagen'] ?? '').toString(),
      usoMaximo: data['usoMaximo'] as int? ?? 1,
    );
  }

  static DateTime? _toDateTime(dynamic val) {
    if (val is Timestamp) return val.toDate();
    return null;
  }

  double calcularDescuento(double subtotal) {
    switch (tipo) {
      case 'porcentaje':
        return subtotal * (valor / 100);
      case 'monto_fijo':
        return valor > subtotal ? subtotal : valor;
      case 'envio_gratis':
        return 0;
      case 'dos_por_uno':
        return subtotal * 0.5;
      case 'producto_gratis':
        return valor > subtotal ? subtotal : valor;
      case 'regalo':
        return 0;
      default:
        return 0;
    }
  }

  bool get esEnvioGratis => tipo == 'envio_gratis';

  bool get estaVigente {
    if (!activo) return false;
    final ahora = DateTime.now();
    if (fechaInicio != null && ahora.isBefore(fechaInicio!)) return false;
    if (fechaFin != null && ahora.isAfter(fechaFin!)) return false;
    return true;
  }

  String get descuento {
    switch (tipo) {
      case 'porcentaje':
        return '${valor.toStringAsFixed(0)}% dscto';
      case 'monto_fijo':
        return 'S/ ${valor.toStringAsFixed(2)} menos';
      case 'envio_gratis':
        return 'Envío Gratis';
      case 'dos_por_uno':
        return '2x1';
      case 'producto_gratis':
        return 'Prod. Gratis';
      case 'regalo':
        return 'Regalo';
      default:
        return titulo;
    }
  }
}

class CuponCliente {
  final String id;
  final String cuponId;
  String estado;
  DateTime? fechaAsignacion;
  DateTime? fechaUso;

  CuponCliente({
    required this.id,
    required this.cuponId,
    required this.estado,
    this.fechaAsignacion,
    this.fechaUso,
  });

  factory CuponCliente.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CuponCliente(
      id: doc.id,
      cuponId: (data['cuponId'] ?? '').toString(),
      estado: (data['estado'] ?? 'disponible').toString(),
      fechaAsignacion: CuponGlobal._toDateTime(data['fechaAsignacion']),
      fechaUso: CuponGlobal._toDateTime(data['fechaUso']),
    );
  }
}

class CuponService extends ChangeNotifier {
  CuponService._();

  static final CuponService _instancia = CuponService._();
  factory CuponService() => _instancia;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<CuponCliente> _cuponesCliente = [];
  final Map<String, CuponGlobal> _globales = {};
  String? _aplicadoId;
  List<CuponCliente> get disponibles =>
      _cuponesCliente.where((c) => c.estado == 'disponible').toList();

  List<CuponCliente> get usados =>
      _cuponesCliente.where((c) => c.estado == 'usado').toList();

  List<CuponCliente> get expirados =>
      _cuponesCliente.where((c) => c.estado == 'expirado').toList();

  List<CuponCliente> get activados => disponibles;

  List<String> get cuponesGlobalesIds => List.unmodifiable(_globales.keys);

  Future<List<String>> obtenerTodosIdsGlobales() async {
    final snap = await _firestore.collection('cupones-globales').get();
    for (final doc in snap.docs) {
      if (!_globales.containsKey(doc.id)) {
        _globales[doc.id] = CuponGlobal.fromFirestore(doc);
      }
    }
    return snap.docs.map((d) => d.id).toList();
  }

  CuponGlobal? getGlobal(String cuponId) => _globales[cuponId];

  CuponGlobal? get aplicado {
    if (_aplicadoId == null) return null;
    return _globales[_aplicadoId];
  }

  bool get tieneDescuentoAplicado => _aplicadoId != null;

  CuponGlobal? obtenerPorCodigo(String query) {
    final q = query.trim().toUpperCase();
    if (_globales.containsKey(q)) return _globales[q];
    // Also search by titulo
    for (final g in _globales.values) {
      if (g.titulo.toUpperCase().contains(q)) return g;
    }
    return null;
  }

  CuponGlobal? buscarEntreDisponibles(String query) {
    final q = query.trim().toUpperCase();
    for (final cc in disponibles) {
      final g = _globales[cc.cuponId];
      if (g != null && (g.id.toUpperCase() == q || g.titulo.toUpperCase().contains(q))) {
        return g;
      }
    }
    return null;
  }

  Future<void> cargarCupones() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _cuponesCliente.clear();

    final usuarioSnap = await _firestore
        .collection('usuarios-clientes')
        .doc(uid)
        .collection('cupones')
        .get();

    for (final doc in usuarioSnap.docs) {
      final cc = CuponCliente.fromFirestore(doc);
      _cuponesCliente.add(cc);

      if (!_globales.containsKey(cc.cuponId)) {
        final globalDoc = await _firestore
            .collection('cupones-globales')
            .doc(cc.cuponId)
            .get();
        if (globalDoc.exists) {
          _globales[cc.cuponId] = CuponGlobal.fromFirestore(globalDoc);
        }
      }
    }

    notifyListeners();
  }

  void aplicarCupon(String cuponId) {
    if (_aplicadoId == cuponId) {
      _aplicadoId = null;
    } else {
      _aplicadoId = cuponId;
    }
    notifyListeners();
  }

  void aplicarDescuento(String cuponId) {
    aplicarCupon(cuponId);
  }

  void desaplicarCupon() {
    _aplicadoId = null;
    notifyListeners();
  }

  void desactivarTodos() {
    _aplicadoId = null;
    notifyListeners();
  }

  Future<void> marcarComoUsado(String cuponId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final idx = _cuponesCliente.indexWhere((c) => c.cuponId == cuponId);
    if (idx == -1) return;

    final cc = _cuponesCliente[idx];
    await _firestore
        .collection('usuarios-clientes')
        .doc(uid)
        .collection('cupones')
        .doc(cc.id)
        .update({
      'estado': 'usado',
      'fechaUso': FieldValue.serverTimestamp(),
    });

    cc.estado = 'usado';
    cc.fechaUso = DateTime.now();
    _aplicadoId = null;
    notifyListeners();
  }

  Future<CuponCliente?> asignarCuponACliente(String cuponId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final yaTiene = _cuponesCliente.any(
        (c) => c.cuponId == cuponId && c.estado == 'disponible');
    if (yaTiene) return null;

    if (!_globales.containsKey(cuponId)) {
      final globalDoc = await _firestore
          .collection('cupones-globales')
          .doc(cuponId)
          .get();
      if (!globalDoc.exists) return null;
      _globales[cuponId] = CuponGlobal.fromFirestore(globalDoc);
    }

    final ref = await _firestore
        .collection('usuarios-clientes')
        .doc(uid)
        .collection('cupones')
        .add({
      'cuponId': cuponId,
      'estado': 'disponible',
      'fechaAsignacion': FieldValue.serverTimestamp(),
      'fechaUso': null,
    });

    final cc = CuponCliente(
      id: ref.id,
      cuponId: cuponId,
      estado: 'disponible',
      fechaAsignacion: DateTime.now(),
    );
    _cuponesCliente.add(cc);
    notifyListeners();
    return cc;
  }
}
