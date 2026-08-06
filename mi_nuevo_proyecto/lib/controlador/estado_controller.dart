import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../modelo/estado.dart';
import 'api_config.dart';

class EstadoController extends ChangeNotifier {
  List<Estado> estados = [];
  String? selectedEstado;
  String errorMessage = '';

  Future<void> loadEstados() async {
    try {
      errorMessage = 'Cargando estados...';
      notifyListeners();

      final response = await http.get(Uri.parse('$apiUrl/estados'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        estados = data.map((json) => Estado.fromJson(json)).toList();
        errorMessage = '';
        notifyListeners();
      } else {
        errorMessage = 'Error ${response.statusCode} cargando estados';
        notifyListeners();
      }
    } catch (e) {
      errorMessage = "Error de conexión: $e";
      notifyListeners();
    }
  }

  void onEstadoChanged(String? nuevoEstado) {
    selectedEstado = nuevoEstado;
    notifyListeners();
  }
  
  void clear() {
    selectedEstado = null;
    notifyListeners();
  }
}
