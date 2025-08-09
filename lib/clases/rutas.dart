class Ruta {
  final int idRuta;
  final String? usuario;
  final String? cliente;
  final String? unidad;

  final DateTime fechaHora;
  final String? kmlInicial;

  Ruta({
    required this.idRuta,
    required this.usuario,
    required this.cliente,
    required this.unidad,
    required this.fechaHora,
    this.kmlInicial,
  });

  factory Ruta.fromJson(Map<String, dynamic> json) {
    return Ruta(
      idRuta: json['idRuta'],
      usuario: json['usuario']?.toString() ?? '',
      cliente: json['nombreComercio']?.toString() ?? '',
      unidad: json['nombreUnidad']?.toString() ?? '',
      fechaHora: DateTime.tryParse(json['fecha_hora'] ?? '') ?? DateTime.now(),
      kmlInicial: json['kmlInicial']?.toString() ?? '',
    );
  }
}
