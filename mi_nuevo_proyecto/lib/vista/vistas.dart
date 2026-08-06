import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controlador/estado_controller.dart';
import '../controlador/ciudad_controller.dart';
import '../controlador/colonia_controller.dart';
import '../controlador/empresa_controller.dart';

class FormularioEmpresaView extends StatefulWidget {
  const FormularioEmpresaView({super.key});
  @override
  State<FormularioEmpresaView> createState() => _FormularioEmpresaViewState();
}

class _FormularioEmpresaViewState extends State<FormularioEmpresaView> {
  final EstadoController _estadoController = EstadoController();
  final CiudadController _ciudadController = CiudadController();
  final ColoniaController _coloniaController = ColoniaController();
  final EmpresaController _empresaController = EmpresaController();
  
  final _formKey = GlobalKey<FormState>();

  late final Listenable _listenableMerge;

  @override
  void initState() {
    super.initState();
    _listenableMerge = Listenable.merge([
      _estadoController,
      _ciudadController,
      _coloniaController,
      _empresaController,
    ]);
    
    _estadoController.loadEstados();
  }

  @override
  void dispose() {
    _estadoController.dispose();
    _ciudadController.dispose();
    _coloniaController.dispose();
    _empresaController.dispose();
    super.dispose();
  }

  void _onEstadoChanged(String? nuevoEstado) {
    _estadoController.onEstadoChanged(nuevoEstado);
    _ciudadController.clear();
    _coloniaController.clear();
    if (nuevoEstado != null) {
      _ciudadController.loadCiudades(nuevoEstado);
    }
  }

  void _onCiudadChanged(String? nuevaCiudad) {
    _ciudadController.onCiudadChanged(nuevaCiudad);
    _coloniaController.clear();
    if (nuevaCiudad != null && _estadoController.selectedEstado != null) {
      _coloniaController.loadColonias(_estadoController.selectedEstado!, nuevaCiudad);
    }
  }

  void _onColoniaChanged(String? nuevaColonia) {
    _coloniaController.onColoniaChanged(nuevaColonia);
  }

  void _guardarEmpresa() async {
    // 1. Ejecutar validaciones locales del formulario
    if (!_formKey.currentState!.validate()) {
      return; // Si no pasa las validaciones, detenemos el proceso
    }

    // 2. Guardar en la base de datos
    final success = await _empresaController.guardarEmpresa(
      idEstado: _estadoController.selectedEstado,
      idCiudad: _ciudadController.selectedCiudad,
      idColonia: _coloniaController.selectedColonia,
    );
    if (success) {
      _estadoController.clear();
      _ciudadController.clear();
      _coloniaController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nueva Empresa')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListenableBuilder(
          listenable: _listenableMerge,
          builder: (BuildContext context, Widget? child) {
            
            // Determinar qué mensaje mostrar (priorizando errores o el de empresa)
            String mensaje = '';
            if (_empresaController.errorMessage.isNotEmpty) {
              mensaje = _empresaController.errorMessage;
            } else if (_coloniaController.errorMessage.isNotEmpty) {
              mensaje = _coloniaController.errorMessage;
            } else if (_ciudadController.errorMessage.isNotEmpty) {
              mensaje = _ciudadController.errorMessage;
            } else if (_estadoController.errorMessage.isNotEmpty) {
              mensaje = _estadoController.errorMessage;
            }

            return Form(
              key: _formKey,
              child: ListView(
                children: [
                  if (mensaje.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        mensaje,
                        style: TextStyle(
                            color: mensaje.contains('exitosamente') ? Colors.green : Colors.red, 
                            fontWeight: FontWeight.bold
                        ),
                      ),
                    ),

                  TextFormField(
                    controller: _empresaController.nombreController,
                    decoration: InputDecoration(labelText: 'Nombre de la Empresa'),
                    validator: (value) => (value == null || value.isEmpty) ? 'Requerido' : null,
                  ),
                  SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: 'Estado'),
                    initialValue: _estadoController.selectedEstado,
                    items: _estadoController.estados.map((estado) {
                      return DropdownMenuItem<String>(
                        value: estado.id,
                        child: Text(estado.descripcion),
                      );
                    }).toList(),
                    onChanged: _onEstadoChanged,
                    validator: (value) => value == null ? 'Selecciona un Estado' : null,
                  ),
                  SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: 'Ciudad'),
                    initialValue: _ciudadController.selectedCiudad,
                    items: _ciudadController.ciudades.isEmpty 
                        ? null 
                        : _ciudadController.ciudades.map((ciudad) {
                            return DropdownMenuItem<String>(
                              value: ciudad.id,
                              child: Text(ciudad.descripcion),
                            );
                          }).toList(),
                    onChanged: _onCiudadChanged,
                    validator: (value) => value == null ? 'Selecciona una Ciudad' : null,
                  ),
                  SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: 'Colonia'),
                    initialValue: _coloniaController.selectedColonia,
                    items: _coloniaController.colonias.isEmpty 
                        ? null 
                        : _coloniaController.colonias.map((colonia) {
                            return DropdownMenuItem<String>(
                              value: colonia.id,
                              child: Text(colonia.descripcion),
                            );
                          }).toList(),
                    onChanged: _onColoniaChanged,
                    validator: (value) => value == null ? 'Selecciona una Colonia' : null,
                  ),
                  SizedBox(height: 10),

                  TextFormField(
                    controller: _empresaController.calleController,
                    decoration: InputDecoration(labelText: 'Calle'),
                    validator: (value) => (value == null || value.isEmpty) ? 'Requerido' : null,
                  ),
                  SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _empresaController.numeroExteriorController,
                          decoration: InputDecoration(labelText: 'No. Exterior'),
                          validator: (value) => (value == null || value.isEmpty) ? 'Requerido' : null,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _empresaController.numeroInteriorController,
                          decoration: InputDecoration(labelText: 'No. Interior (Opcional)'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),

                  TextFormField(
                    controller: _empresaController.codigoPostalController,
                    decoration: InputDecoration(labelText: 'Código Postal'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Requerido';
                      if (value.length != 5) return 'Debe tener exactamente 5 dígitos';
                      return null;
                    },
                  ),
                  SizedBox(height: 10),

                  TextFormField(
                    controller: _empresaController.telefonoController,
                    decoration: InputDecoration(labelText: 'Teléfono'),
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Requerido';
                      if (value.length != 10) return 'Debe tener exactamente 10 dígitos';
                      return null;
                    },
                  ),
                  SizedBox(height: 10),

                  TextFormField(
                    controller: _empresaController.contactoController,
                    decoration: InputDecoration(labelText: 'Nombre del Contacto'),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]')),
                    ],
                    validator: (value) => (value == null || value.isEmpty) ? 'Requerido' : null,
                  ),
                  SizedBox(height: 10),

                  TextFormField(
                    controller: _empresaController.telefonoContactoController,
                    decoration: InputDecoration(labelText: 'Teléfono del Contacto'),
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Requerido';
                      if (value.length != 10) return 'Debe tener exactamente 10 dígitos';
                      return null;
                    },
                  ),
                  SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: _guardarEmpresa,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Guardar Empresa', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}