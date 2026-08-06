class Empresa {
  final int? idTipoEmpresa;
  final String nombre;
  final String calle;
  final String numeroInterior;
  final String numeroExterior;
  final String codigoPostal;
  final int idEstado;
  final int idCiudad;
  final int idColonia;
  final String telefono;
  final String contacto;
  final String telefonoContacto;

  Empresa({
    this.idTipoEmpresa,
    required this.nombre,
    required this.calle,
    required this.numeroInterior,
    required this.numeroExterior,
    required this.codigoPostal,
    required this.idEstado,
    required this.idCiudad,
    required this.idColonia,
    required this.telefono,
    required this.contacto,
    required this.telefonoContacto,
  });

  // Convertir a JSON (Para enviar a la API)
  Map<String, dynamic> toJson() {
    return {
      'IdTipoEmpresa': idTipoEmpresa ?? 0,
      'Nombre': nombre,
      'Calle': calle,
      'NumeroInterior': numeroInterior,
      'NumeroExterior': numeroExterior,
      'CodigoPostal': codigoPostal,
      'IdEstado': idEstado,
      'IdCiudad': idCiudad,
      'IdColonia': idColonia,
      'Telefono': telefono,
      'Contacto': contacto,
      'TelefonoContacto': telefonoContacto,
    };
  }

  // Convertir de JSON a Objeto (Para leer desde la API en el futuro)
  factory Empresa.fromJson(Map<String, dynamic> json) {
    return Empresa(
      idTipoEmpresa: json['IdTipoEmpresa'] != null ? int.tryParse(json['IdTipoEmpresa'].toString()) : null,
      nombre: json['Nombre']?.toString() ?? '',
      calle: json['Calle']?.toString() ?? '',
      numeroInterior: json['NumeroInterior']?.toString() ?? '',
      numeroExterior: json['NumeroExterior']?.toString() ?? '',
      codigoPostal: json['CodigoPostal']?.toString() ?? '',
      idEstado: json['IdEstado'] != null ? int.tryParse(json['IdEstado'].toString()) ?? 0 : 0,
      idCiudad: json['IdCiudad'] != null ? int.tryParse(json['IdCiudad'].toString()) ?? 0 : 0,
      idColonia: json['IdColonia'] != null ? int.tryParse(json['IdColonia'].toString()) ?? 0 : 0,
      telefono: json['Telefono']?.toString() ?? '',
      contacto: json['Contacto']?.toString() ?? '',
      telefonoContacto: json['TelefonoContacto']?.toString() ?? '',
    );
  }
}
