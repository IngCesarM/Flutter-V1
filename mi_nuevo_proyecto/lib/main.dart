import 'package:flutter/material.dart';
import 'vista/vistas.dart'; // Tu nueva ruta

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Empresa',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const FormularioEmpresaView(), // Aquí llamas a tu vista
    );
  }
}