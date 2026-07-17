import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../modelos/producto.dart';

class _CategoriaDoc {
  final String nombre;
  final String color;
  const _CategoriaDoc({required this.nombre, required this.color});
}

class ProductoService extends ChangeNotifier {
  ProductoService._();
  static final ProductoService _instancia = ProductoService._();
  factory ProductoService() => _instancia;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Producto> _productos = [];
  Map<String, _CategoriaDoc> _categorias = {};
  bool _cargando = true;
  String? _error;
  StreamSubscription? _prodSub;

  List<Producto> get productos => List.unmodifiable(_productos);
  List<Producto> get destacados =>
      _productos.where((p) => p.destacado && p.stock > 0).toList();
  bool get cargando => _cargando;
  String? get error => _error;
  List<String> get nombresCategorias =>
      _categorias.values.map((c) => c.nombre).toList();

  Future<void> inicializar() async {
    try {
      final catSnap = await _firestore.collection('categorias').get();
      _categorias = {
        for (final doc in catSnap.docs)
          doc.id: _CategoriaDoc(
            nombre: doc['nombre'] as String? ?? '',
            color: doc['color'] as String? ?? '#6B7280',
          ),
      };
    } catch (e) {
      _error = 'Error al cargar categorías: $e';
      _cargando = false;
      notifyListeners();
      return;
    }

    _prodSub = _firestore
        .collection('productos')
        .where('activo', isEqualTo: true)
        .snapshots()
        .listen(
          (snap) => _onProductosSnapshot(snap),
          onError: (e) {
            _error = 'Error al cargar productos: $e';
            _cargando = false;
            notifyListeners();
          },
        );
  }

  void _onProductosSnapshot(QuerySnapshot snap) {
    _productos = snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final catId = data['categoriaId'] as String? ?? '';
      final cat = _categorias[catId] ??
          const _CategoriaDoc(nombre: 'Sin categoría', color: '#6B7280');
      return Producto.fromFirestore(doc.id, data, cat.nombre, cat.color);
    }).toList();

    _cargando = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _prodSub?.cancel();
    super.dispose();
  }
}
