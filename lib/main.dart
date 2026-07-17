import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'pantalla_login.dart';
import 'servicios/producto_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyAUNEfFcIxgOwuLpiw1HlCPTkMJHkdu_ic',
      authDomain: 'minimarket-aura.firebaseapp.com',
      projectId: 'minimarket-aura',
      storageBucket: 'minimarket-aura.firebasestorage.app',
      messagingSenderId: '30983630162',
      appId: '1:30983630162:web:509c877bef40d7da6a1e8b',
    ),
  );

  await ProductoService().inicializar();

  runApp(const MinimarketApp());
}

class MinimarketApp extends StatelessWidget {
  const MinimarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minimarket App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF059669),
          primary: const Color(0xFF059669),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        useMaterial3: true,
      ),
      home: const PantallaLogin(),
    );
  }
}
