import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class PedidoItem {
  final String productoId;
  final String titulo;
  final String imagen;
  final String precio;
  final int cantidad;

  PedidoItem({
    required this.productoId,
    required this.titulo,
    required this.imagen,
    required this.precio,
    required this.cantidad,
  });

  Map<String, dynamic> toFirestore() => {
        'productoId': productoId,
        'titulo': titulo,
        'imagen': imagen,
        'precio': precio,
        'cantidad': cantidad,
      };

  factory PedidoItem.fromFirestore(Map<String, dynamic> data) {
    return PedidoItem(
      productoId: data['productoId'] as String? ?? '',
      titulo: data['titulo'] as String? ?? '',
      imagen: data['imagen'] as String? ?? '',
      precio: data['precio'] as String? ?? '',
      cantidad: (data['cantidad'] as num?)?.toInt() ?? 1,
    );
  }
}

class Pedido {
  final String id;
  final String clienteUid;
  final String estado;
  final String direccion;
  final String referencia;
  final String receptor;
  final String telefono;
  final double subtotal;
  final double descuento;
  final double envio;
  final double total;
  final DateTime fechaPedido;
  final String metodoPago;
  final String? cuponId;
  final double cuponDescuento;
  final List<PedidoItem> items;

  Pedido({
    required this.id,
    required this.clienteUid,
    required this.estado,
    required this.direccion,
    required this.referencia,
    required this.receptor,
    required this.telefono,
    required this.subtotal,
    required this.descuento,
    required this.envio,
    required this.total,
    required this.fechaPedido,
    required this.metodoPago,
    this.cuponId,
    this.cuponDescuento = 0,
    required this.items,
  });

  int get cantidadArticulos {
    int total = 0;
    for (final item in items) {
      total += item.cantidad;
    }
    return total;
  }

  String get descripcion {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first.titulo;
    return '${items.first.titulo} y ${items.length - 1} más';
  }

  factory Pedido.fromFirestore(String docId, Map<String, dynamic> data, List<PedidoItem> items) {
    final ts = data['fechaPedido'] as Timestamp?;
    return Pedido(
      id: docId,
      clienteUid: data['clienteUid'] as String? ?? '',
      estado: data['estado'] as String? ?? 'preparando',
      direccion: data['direccion'] as String? ?? '',
      referencia: data['referencia'] as String? ?? '',
      receptor: data['receptor'] as String? ?? '',
      telefono: data['telefono'] as String? ?? '',
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0,
      descuento: (data['descuento'] as num?)?.toDouble() ?? 0,
      envio: (data['envio'] as num?)?.toDouble() ?? 0,
      total: (data['total'] as num?)?.toDouble() ?? 0,
      fechaPedido: ts?.toDate() ?? DateTime.now(),
      metodoPago: data['metodoPago'] as String? ?? '',
      cuponId: data['cuponId'] as String?,
      cuponDescuento: (data['cuponDescuento'] as num?)?.toDouble() ?? 0,
      items: items,
    );
  }
}

class PedidoService extends ChangeNotifier {
  PedidoService._();
  static final PedidoService _instancia = PedidoService._();
  factory PedidoService() => _instancia;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Pedido> _pedidos = [];
  bool _cargando = true;
  String? _error;
  StreamSubscription? _sub;
  final Map<String, String> _estadosPrevios = {};

  /// Callback que se invoca cuando un pedido es cancelado (desde el panel web).
  /// Recibe el [Pedido] cancelado.
  void Function(Pedido pedido)? onPedidoCancelado;

  List<Pedido> get pedidos => List.unmodifiable(_pedidos);

  List<Pedido> get enCurso =>
      _pedidos.where((p) => p.estado != 'entregado' && p.estado != 'cancelado').toList();

  List<Pedido> get entregados =>
      _pedidos.where((p) => p.estado == 'entregado').toList();

  List<Pedido> get cancelados =>
      _pedidos.where((p) => p.estado == 'cancelado').toList();

  bool get cargando => _cargando;

  String? get error => _error;

  void inicializar() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      _cargando = false;
      _error = 'Usuario no autenticado';
      notifyListeners();
      return;
    }

    _sub = _firestore
        .collection('pedidos')
        .where('clienteUid', isEqualTo: uid)
        .snapshots()
        .listen(
          (snap) => _onPedidosSnapshot(snap),
          onError: (e) {
            _error = 'Error al cargar pedidos: $e';
            _cargando = false;
            notifyListeners();
          },
        );
  }

  Future<void> _onPedidosSnapshot(QuerySnapshot snap) async {
    final pedidos = <Pedido>[];

    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      try {
        final itemsSnap = await _firestore
            .collection('pedidos')
            .doc(doc.id)
            .collection('productos')
            .get();

        final items = itemsSnap.docs.map((itemDoc) {
          return PedidoItem.fromFirestore(itemDoc.data());
        }).toList();

        pedidos.add(Pedido.fromFirestore(doc.id, data, items));
      } catch (_) {
        pedidos.add(Pedido.fromFirestore(doc.id, data, []));
      }
    }

    // Detectar cancelaciones
    for (final pedido in pedidos) {
      final estadoAnterior = _estadosPrevios[pedido.id];
      if (estadoAnterior != null &&
          estadoAnterior != 'cancelado' &&
          pedido.estado == 'cancelado') {
        // El pedido acaba de ser cancelado
        onPedidoCancelado?.call(pedido);
        _estadosPrevios.remove(pedido.id);
      }
      _estadosPrevios[pedido.id] = pedido.estado;
    }

    _pedidos = pedidos..sort((a, b) => b.fechaPedido.compareTo(a.fechaPedido));
    _cargando = false;
    _error = null;
    notifyListeners();
  }

  Future<String> _generarPedidoId() async {
    final counterRef = _firestore.collection('contadores').doc('pedidos');

    final result = await _firestore.runTransaction((tx) async {
      final doc = await tx.get(counterRef);
      int next;
      if (!doc.exists) {
        next = 1;
        tx.set(counterRef, {'ultimo': next});
      } else {
        next = (doc.data()!['ultimo'] as int) + 1;
        tx.update(counterRef, {'ultimo': next});
      }
      return next;
    });

    return 'PED-${result.toString().padLeft(6, '0')}';
  }

  Future<Pedido?> registrarPedido({
    required String direccion,
    required String referencia,
    required String receptor,
    required String telefono,
    required double subtotal,
    required double descuento,
    required double envio,
    required double total,
    required String metodoPago,
    required List<PedidoItem> items,
    String? cuponId,
    double cuponDescuento = 0,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      _error = 'Usuario no autenticado';
      notifyListeners();
      return null;
    }

    try {
      final pedidoId = await _generarPedidoId();

      final pedidoData = {
        'clienteUid': uid,
        'estado': 'preparando',
        'direccion': direccion,
        'referencia': referencia,
        'receptor': receptor,
        'telefono': telefono,
        'subtotal': subtotal,
        'descuento': descuento,
        'envio': envio,
        'total': total,
        'fechaPedido': FieldValue.serverTimestamp(),
        'metodoPago': metodoPago,
        'cuponId': cuponId,
        'cuponDescuento': cuponDescuento,
      };

      await _firestore.collection('pedidos').doc(pedidoId).set(pedidoData);

      final writeBatch = _firestore.batch();
      final productosRef = _firestore
          .collection('pedidos')
          .doc(pedidoId)
          .collection('productos');

      for (final item in items) {
        writeBatch.set(productosRef.doc(), item.toFirestore());
      }

      await writeBatch.commit();

      final pedido = Pedido(
        id: pedidoId,
        clienteUid: uid,
        estado: 'preparando',
        direccion: direccion,
        referencia: referencia,
        receptor: receptor,
        telefono: telefono,
        subtotal: subtotal,
        descuento: descuento,
        envio: envio,
        total: total,
        fechaPedido: DateTime.now(),
        metodoPago: metodoPago,
        cuponId: cuponId,
        cuponDescuento: cuponDescuento,
        items: items,
      );

      return pedido;
    } catch (e) {
      _error = 'Error al registrar pedido: $e';
      notifyListeners();
      return null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
