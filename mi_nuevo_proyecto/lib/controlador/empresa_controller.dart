import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../modelo/empresa.dart';
import 'api_config.dart';

class EmpresaController extends ChangeNotifier {
  final nombreController = TextEditingController();
  final calleController = TextEditingController();
  final numeroInteriorController = TextEditingController();
  final numeroExteriorController = TextEditingController();
  final codigoPostalController = TextEditingController();
  final telefonoController = TextEditingController();
  final contactoController = TextEditingController();
  final telefonoContactoController = TextEditingController();

  String errorMessage = '';

  Future<bool> guardarEmpresa({
    required String? idEstado,
    required String? idCiudad,
    required String? idColonia,
  }) async {
    if (idEstado == null || idCiudad == null || idColonia == null) {
      errorMessage = 'Por favor selecciona Estado, Ciudad y Colonia.';
      notifyListeners();
      return false;
    }

    try {
      errorMessage = 'Guardando empresa...';
      notifyListeners();

      final nuevaEmpresa = Empresa(
        idTipoEmpresa: 0,
        nombre: nombreController.text,
        calle: calleController.text,
        numeroInterior: numeroInteriorController.text,
        numeroExterior: numeroExteriorController.text,
        codigoPostal: codigoPostalController.text,
        idEstado: int.tryParse(idEstado) ?? 0,
        idCiudad: int.tryParse(idCiudad) ?? 0,
        idColonia: int.tryParse(idColonia) ?? 0,
        telefono: telefonoController.text,
        contacto: contactoController.text,
        telefonoContacto: telefonoContactoController.text,
      );
      final response = await http.post(
        Uri.parse('$apiUrl/empresas'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(nuevaEmpresa.toJson()),
      );

      if (response.statusCode == 200) {
        errorMessage = '¡Empresa guardada exitosamente!';
        _limpiarCampos();
        notifyListeners();
        return true;
      } else {
        errorMessage = 'Error al guardar: ${response.statusCode}';
        notifyListeners();
        return false;
      }
    } catch (e) {
      errorMessage = 'Error de conexión al guardar: $e';
      notifyListeners();
      return false;
    }
  }

  void _limpiarCampos() {
    nombreController.clear();
    calleController.clear();
    numeroInteriorController.clear();
    numeroExteriorController.clear();
    codigoPostalController.clear();
    telefonoController.clear();
    contactoController.clear();
    telefonoContactoController.clear();
  }

  @override
  void dispose() {
    nombreController.dispose();
    calleController.dispose();
    numeroInteriorController.dispose();
    numeroExteriorController.dispose();
    codigoPostalController.dispose();
    telefonoController.dispose();
    contactoController.dispose();
    telefonoContactoController.dispose();
    super.dispose();
  }
}
