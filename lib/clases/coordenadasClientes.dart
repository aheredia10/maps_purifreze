class CoordenadasClientes {
  final double latitud;
  final double longitud;
  final String cliente;
  final String direccion;
  final int idRutaDetalle;

  CoordenadasClientes({
    required this.latitud,
    required this.longitud,
    required this.cliente,
    required this.direccion,
    required this.idRutaDetalle,
  });

  factory CoordenadasClientes.fromJson(Map<String, dynamic> json) {
    return CoordenadasClientes(
      latitud: double.parse(json['latitud'].toString()),
      longitud: double.parse(json['longitud'].toString()),
      cliente: json['nombreComercio'] ?? '',
      direccion: json['direccion'] ?? '',
      idRutaDetalle: json['idRutaDetalle'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'Cliente: $cliente, Dirección: $direccion, Lat: $latitud, Lon: $longitud, ID Ruta Detalle: $idRutaDetalle';
  }
}
