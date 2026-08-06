class Colonia {
  final String id;
  final String descripcion;

  Colonia({required this.id, required this.descripcion});

  factory Colonia.fromJson(Map<String, dynamic> json) {
    return Colonia(
      id: json['Id_colonia'].toString(),
      descripcion: json['Descripcion'].toString(),
    );
  }
}
