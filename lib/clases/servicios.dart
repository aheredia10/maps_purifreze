class Servicio {
  final int idRutaDetalle;
  final String? cliente;
  final String? servicio;

  final DateTime fechaHora;

  Servicio({
    required this.idRutaDetalle,
    required this.cliente,
    required this.servicio,
    required this.fechaHora,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) {
    return Servicio(
      idRutaDetalle: json['idRutaDetalle'],
      servicio: json['servicio']?.toString() ?? '',
      cliente: json['cliente']?.toString() ?? '',
      fechaHora: DateTime.tryParse(json['fecha_hora'] ?? '') ?? DateTime.now(),
    );
  }
}
