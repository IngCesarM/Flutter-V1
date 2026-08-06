class Estado {
  final String id;
  final String descripcion;

  Estado({required this.id, required this.descripcion});

  factory Estado.fromJson(Map<String, dynamic> json) {
    return Estado(
      id: json['Id_estado'].toString(),
      descripcion: json['Descripcion'].toString(),
    );
  }
}
