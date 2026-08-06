import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../modelo/colonia.dart';
import 'api_config.dart';

class ColoniaController extends ChangeNotifier {
  List<Colonia> colonias = [];
  String? selectedColonia;
  String errorMessage = '';

  Future<void> loadColonias(String idEstado, String idCiudad) async {
    try {
      errorMessage = 'Cargando colonias...';
      colonias = [];
      selectedColonia = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$apiUrl/colonias/$idEstado/$idCiudad'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        colonias = data.map((json) => Colonia.fromJson(json)).toList();
        errorMessage = '';
        notifyListeners();
      } else {
        errorMessage = 'Error ${response.statusCode} cargando colonias';
        notifyListeners();
      }
    } catch (e) {
      errorMessage = "Error cargando colonias: $e";
      notifyListeners();
    }
  }

  void onColoniaChanged(String? nuevaColonia) {
    selectedColonia = nuevaColonia;
    notifyListeners();
  }

  void clear() {
    colonias = [];
    selectedColonia = null;
    errorMessage = '';
    notifyListeners();
  }
}
