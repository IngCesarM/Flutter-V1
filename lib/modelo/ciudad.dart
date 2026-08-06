class Ciudad {
  final String id;
  final String descripcion;

  Ciudad({required this.id, required this.descripcion});

  factory Ciudad.fromJson(Map<String, dynamic> json) {
    return Ciudad(
      id: json['Id_ciudad'].toString(),
      descripcion: json['Descripcion'].toString(),
    );
  }
}
