import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class Direccion {
  String id;
  String titulo;
  String direccion;
  String referencia;
  String receptor;
  String telefonoReceptor;
  String tipo;
  bool predeterminada;
  bool estado;

  Direccion({
    required this.id,
    required this.titulo,
    required this.direccion,
    this.referencia = '',
    required this.receptor,
    required this.telefonoReceptor,
    this.tipo = 'casa',
    this.predeterminada = false,
    this.estado = true,
  });

  factory Direccion.desdeMap(String id, Map<String, dynamic> data) {
    return Direccion(
      id: id,
      titulo: data['titulo'] as String? ?? '',
      direccion: data['direccion'] as String? ?? '',
      referencia: data['referencia'] as String? ?? '',
      receptor: data['receptor'] as String? ?? '',
      telefonoReceptor: data['telefonoReceptor'] as String? ?? '',
      tipo: data['tipo'] as String? ?? 'casa',
      predeterminada: data['predeterminada'] as bool? ?? false,
      estado: data['estado'] as bool? ?? true,
    );
  }

  Map<String, dynamic> aMap() {
    return {
      'titulo': titulo,
      'direccion': direccion,
      'referencia': referencia,
      'receptor': receptor,
      'telefonoReceptor': telefonoReceptor,
      'tipo': tipo,
      'predeterminada': predeterminada,
      'estado': estado,
    };
  }
}

class DireccionService extends ChangeNotifier {
  DireccionService._();

  static final DireccionService _instancia = DireccionService._();
  factory DireccionService() => _instancia;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<Direccion> _direcciones = [];
  List<Direccion> get direcciones => List.unmodifiable(_direcciones);

  Direccion? get predeterminada {
    try {
      return _direcciones.firstWhere((d) => d.predeterminada);
    } catch (_) {
      return _direcciones.isNotEmpty ? _direcciones.first : null;
    }
  }

  CollectionReference<Map<String, dynamic>>? get _coleccion {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore
        .collection('usuarios-clientes')
        .doc(uid)
        .collection('direcciones');
  }

  Future<void> cargarDirecciones() async {
    final col = _coleccion;
    if (col == null) return;

    final snap = await col.orderBy('predeterminada', descending: true).get();
    _direcciones.clear();
    for (final doc in snap.docs) {
      _direcciones.add(Direccion.desdeMap(doc.id, doc.data()));
    }
    notifyListeners();
  }

  Future<void> agregar(Direccion direccion) async {
    final col = _coleccion;
    if (col == null) return;

    if (direccion.predeterminada) {
      await _quitarTodasPredeterminadas(col);
    }

    final data = direccion.aMap()
      ..['fechaRegistro'] = FieldValue.serverTimestamp()
      ..['fechaActualizacion'] = FieldValue.serverTimestamp();

    final ref = await col.add(data);
    direccion.id = ref.id;
    _direcciones.add(direccion);
    notifyListeners();
  }

  Future<void> actualizar(
    String id, {
    String? titulo,
    String? direccion,
    String? referencia,
    String? receptor,
    String? telefonoReceptor,
    String? tipo,
    bool? predeterminada,
  }) async {
    final col = _coleccion;
    if (col == null) return;

    final index = _direcciones.indexWhere((d) => d.id == id);
    if (index == -1) return;

    final dir = _direcciones[index];
    final updates = <String, dynamic>{};

    if (titulo != null) {
      dir.titulo = titulo;
      updates['titulo'] = titulo;
    }
    if (direccion != null) {
      dir.direccion = direccion;
      updates['direccion'] = direccion;
    }
    if (referencia != null) {
      dir.referencia = referencia;
      updates['referencia'] = referencia;
    }
    if (receptor != null) {
      dir.receptor = receptor;
      updates['receptor'] = receptor;
    }
    if (telefonoReceptor != null) {
      dir.telefonoReceptor = telefonoReceptor;
      updates['telefonoReceptor'] = telefonoReceptor;
    }
    if (tipo != null) {
      dir.tipo = tipo;
      updates['tipo'] = tipo;
    }

    if (predeterminada == true) {
      await _quitarTodasPredeterminadas(col);
      dir.predeterminada = true;
      updates['predeterminada'] = true;
      for (final d in _direcciones) {
        if (d.id != id) d.predeterminada = false;
      }
    }

    updates['fechaActualizacion'] = FieldValue.serverTimestamp();
    await col.doc(id).update(updates);
    notifyListeners();
  }

  Future<void> eliminar(String id) async {
    final col = _coleccion;
    if (col == null) return;

    await col.doc(id).delete();
    _direcciones.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  Future<void> establecerPredeterminada(String id) async {
    final col = _coleccion;
    if (col == null) return;

    await _quitarTodasPredeterminadas(col);
    await col.doc(id).update({
      'predeterminada': true,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    });

    for (final d in _direcciones) {
      d.predeterminada = (d.id == id);
    }
    notifyListeners();
  }

  Future<void> _quitarTodasPredeterminadas(
      CollectionReference<Map<String, dynamic>> col) async {
    final snap = await col.where('predeterminada', isEqualTo: true).get();
    for (final doc in snap.docs) {
      await doc.reference.update({'predeterminada': false});
    }
  }
}
