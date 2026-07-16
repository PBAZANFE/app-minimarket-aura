import 'package:flutter/foundation.dart';

class FavoritosService extends ChangeNotifier {
  FavoritosService._();
  static final FavoritosService _instancia = FavoritosService._();
  factory FavoritosService() => _instancia;

  final Set<String> _favoritos = {};

  List<String> get favoritos => List.unmodifiable(_favoritos);

  bool isFavorito(String nombre) => _favoritos.contains(nombre);

  void toggle(String nombre) {
    if (_favoritos.contains(nombre)) {
      _favoritos.remove(nombre);
    } else {
      _favoritos.add(nombre);
    }
    notifyListeners();
  }
}
