import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import '../modelo/ciudad.dart';
import 'api_config.dart';

class CiudadController extends ChangeNotifier {
  List<Ciudad> ciudades = [];
  String? selectedCiudad;
  String errorMessage = '';

  Future<void> loadCiudades(String idEstado) async {
    final client = HttpClient();
    try {
      errorMessage = 'Cargando ciudades...';
      ciudades = [];
      selectedCiudad = null;
      notifyListeners();

      final request = await client.getUrl(
        Uri.parse('$apiUrl/ciudades/$idEstado'),
      );
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        final List data = json.decode(body);
        ciudades = data.map((json) => Ciudad.fromJson(json)).toList();
        errorMessage = '';
        notifyListeners();
      } else {
        errorMessage = 'Error ${response.statusCode} cargando ciudades';
        notifyListeners();
      }
    } catch (e) {
      errorMessage = "Error cargando ciudades: $e";
      notifyListeners();
    } finally {
      client.close(force: true);
    }
  }

  void onCiudadChanged(String? nuevaCiudad) {
    selectedCiudad = nuevaCiudad;
    notifyListeners();
  }

  void clear() {
    ciudades = [];
    selectedCiudad = null;
    errorMessage = '';
    notifyListeners();
  }
}
