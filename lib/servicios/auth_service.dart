import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService _instancia = AuthService._();
  factory AuthService() => _instancia;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get usuarioActual => _auth.currentUser;
  bool get estaAutenticado => _auth.currentUser != null;

  Future<String> _generarCustomerId() async {
    final ref = _firestore.collection('contadores').doc('usuarios');

    final customerId = await _firestore.runTransaction<String>((tx) async {
      final snap = await tx.get(ref);
      final ultimoId = snap.exists ? (snap.data()?['ultimoId'] as int? ?? 0) : 0;
      final nuevoId = ultimoId + 1;

      tx.set(ref, {'ultimoId': nuevoId}, SetOptions(merge: true));

      return 'CLI-${nuevoId.toString().padLeft(6, '0')}';
    });

    return customerId;
  }

  Future<UserCredential> registrar({
    required String nombre,
    required String apellido,
    required String correo,
    required String telefono,
    required String password,
    String? fechaNacimiento,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: password,
    );

    final uid = credencial.user!.uid;
    final customerId = await _generarCustomerId();
    final ahora = FieldValue.serverTimestamp();

    await _firestore.collection('usuarios-clientes').doc(uid).set({
      'customerId': customerId,
      'rol': 'cliente',
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'correo': correo.trim(),
      'telefono': telefono.trim(),
      'photoUrl': '',
      'fechaNacimiento': fechaNacimiento ?? '',
      'correoVerificado': false,
      'estado': true,
      'puntosAura': 50,
      'fechaRegistro': ahora,
      'ultimaSesion': ahora,
    });

    notifyListeners();
    return credencial;
  }

  Future<UserCredential> iniciarSesion({
    required String correo,
    required String password,
  }) async {
    final credencial = await _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: password,
    );

    await _firestore.collection('usuarios-clientes').doc(credencial.user!.uid).update({
      'ultimaSesion': FieldValue.serverTimestamp(),
    });

    notifyListeners();
    return credencial;
  }

  Future<Map<String, dynamic>?> obtenerPerfil() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _firestore.collection('usuarios-clientes').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  Future<void> actualizarPuntos(int puntos) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore.collection('usuarios-clientes').doc(uid).update({
      'puntosAura': puntos,
    });
  }

  Future<void> actualizarPerfil({
    required String nombre,
    required String apellido,
    required String telefono,
    required String fechaNacimiento,
    required String photoUrl,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore.collection('usuarios-clientes').doc(uid).update({
      'nombre': nombre,
      'apellido': apellido,
      'telefono': telefono,
      'fechaNacimiento': fechaNacimiento,
      'photoUrl': photoUrl,
    });

    notifyListeners();
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<void> cambiarContrasena(String currentPassword, String newPassword) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return;

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> enviarVerificacionCorreo() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<bool> verificarCorreo() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    final verificado = _auth.currentUser?.emailVerified ?? false;

    if (verificado) {
      await _firestore.collection('usuarios-clientes').doc(user.uid).update({
        'correoVerificado': true,
      });
      notifyListeners();
    }

    return verificado;
  }
}
