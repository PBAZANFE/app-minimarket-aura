import 'package:flutter/material.dart';
import 'pantalla_login.dart';

void main() {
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
          seedColor: const Color(0xFF3B5BDB),
          primary: const Color(0xFF3B5BDB),
        ),
        scaffoldBackgroundColor: const Color(0xFFEAEFF8),
        useMaterial3: true,
      ),
      home: const PantallaLogin(),
    );
  }
}
