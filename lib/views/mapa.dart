import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:purifreze/provider/geoRutaServicios.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:purifreze/clases/coordenadasClientes.dart';

void main() => runApp(MapView());

class MapView extends StatefulWidget {
  @override
  _MapViewState createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final Completer<GoogleMapController> _controller = Completer();
  GoogleMapController? mapController;
  final geoRutaDetalleService = GeoRutaDetalleService();
  CameraPosition _initialLocation = CameraPosition(target: LatLng(0.0, 0.0));
  Position? _currentPosition;
  TextEditingController _observacionesController = TextEditingController();
  bool _coordenadasCargadas = false;
  // Para el Dropdown
  //String? _estatusSeleccionado = 'Seleccionar estatus';
  final List<String> _estatus = ['Concluido con éxito', 'No se concluyó'];
  int nuevoValor = 0;
  int? _estatusSeleccionado =
      1; // Valor inicial, puede ser 1 (Concluido con éxito)

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    checkLocationPermission();
    _getCurrentLocation().then((_) {
      cargarCoordenadas(context);
    });
  }

  Future<void> checkLocationPermission() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      print("Permiso de ubicación concedido");
    } else {
      print("Permiso de ubicación DENEGADO");
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = position;
        _initialLocation = CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 14,
        );
      });
    } catch (e) {
      print("Error obteniendo la ubicación: $e");
    }
  }

  Future<List<CoordenadasClientes>> obtenerServiciosDesdeApi() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? idRuta = prefs.getInt('idRuta');
    final url =
        'https://5bb875d161ac.ngrok-free.app/geo-rutas-detalle/Coordenadas/$idRuta';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CoordenadasClientes.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener servicios: ${response.statusCode}');
    }
  }

  void cargarCoordenadas(BuildContext context) async {
    try {
      List<CoordenadasClientes> coordenadas = await obtenerServiciosDesdeApi();
      if (coordenadas.isEmpty) {
        print('No se encontraron coordenadas');
        return;
      }

      void _openModal(int idRutaDetalle, BuildContext context, String cliente,
          String direccion) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              elevation: 0,
              backgroundColor: Colors.white,
              child: Container(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título del modal
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 30),
                        SizedBox(width: 10),
                        Text(
                          'Iniciar Servicio',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // Cliente
                    Text('Cliente: ',
                        style: TextStyle(color: Colors.blue, fontSize: 16)),
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Nombre del cliente",
                        prefixIcon: Icon(Icons.person, color: Colors.blue),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 15),

                    // Dirección
                    Text('Dirección:',
                        style: TextStyle(color: Colors.blue, fontSize: 16)),
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Dirección del cliente",
                        prefixIcon: Icon(Icons.location_on, color: Colors.blue),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 15),

                    Text('Estatus:',
                        style: TextStyle(color: Colors.blue, fontSize: 16)),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 8,
                            spreadRadius: 2,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DropdownButton<int>(
                        value:
                            _estatusSeleccionado, // Valor numérico seleccionado
                        style: TextStyle(color: Colors.blue, fontSize: 16),
                        items: [
                          DropdownMenuItem<int>(
                            value: 1, // Concluido con éxito
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Text('Concluido con éxito'),
                            ),
                          ),
                          DropdownMenuItem<int>(
                            value: 2, // No se concluyó
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Text('No se concluyó'),
                            ),
                          ),
                        ],
                        onChanged: (int? nuevoValor) {
                          setState(() {
                            _estatusSeleccionado =
                                nuevoValor; // Actualizamos el valor
                          });
                          print('Nuevo estatus seleccionado: $nuevoValor');
                        },
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        underline: SizedBox(), // Eliminar línea debajo
                      ),
                    ),
                    SizedBox(height: 16),

                    // Observaciones
                    const Text('Observaciones:',
                        style: TextStyle(color: Colors.blue, fontSize: 16)),
                    TextField(
                      controller: _observacionesController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Ingrese las observaciones',
                        prefixIcon: Icon(Icons.comment, color: Colors.blue),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue),
                        ),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),

                    // Botón "Iniciar Servicio"
                    Center(
                      child: Container(
                        width:
                            204, // Establece el ancho del botón a 204 píxeles
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            // Verificar si el widget está montado antes de realizar la acción
                            if (!mounted) return;

                            // Intentamos actualizar el recurso con ID 1
                            try {
                              final updatedResponse =
                                  await geoRutaDetalleService
                                    ..updateGeoRutaDetalle(
                                        idRutaDetalle,
                                        _observacionesController.text,
                                        _estatusSeleccionado!);
                              print(
                                  'Datos actualizados: $updatedResponse'); // O la propiedad relevante
                            } catch (e) {
                              print('Error: $e');
                            }

                            // Acción para iniciar servicio
                            print('Servicio Iniciado');
                            if (mounted) {
                              Navigator.of(context)
                                  .pop(); // Cerrar el modal solo si el widget está montado
                            } // Cerrar el modal
                          },
                          icon: Icon(Icons.play_arrow, color: Colors.white),
                          label: Text(
                            'Guardar',
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }

      @override
      void dispose() {
        // Limpiar el controlador al cerrar el formulario
        _observacionesController.dispose();
        super.dispose();
      }

      // Agregar marcadores con default marker color purple
      _markers.clear();
      for (var coord in coordenadas) {
        _markers.add(
          Marker(
            markerId: MarkerId('${coord.latitud}_${coord.longitud}'),
            position: LatLng(coord.latitud, coord.longitud),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueViolet),
            infoWindow: InfoWindow(
              title: coord.cliente,
              snippet: coord.direccion,
            ),
            onTap: () => _openModal(
                coord.idRutaDetalle, context, coord.cliente, coord.direccion),
          ),
        );
      }

      setState(() {
        _coordenadasCargadas = true;
      });

      // Luego de cargar coordenadas, obtener la mejor ruta desde la posición actual
      if (_currentPosition != null) {
        await obtenerMejorRuta(coordenadas);
      } else {
        print('Ubicación actual no disponible para calcular ruta');
      }
    } catch (e) {
      print('Error al cargar coordenadas: $e');
    }
  }

  Future<void> obtenerMejorRuta(List<CoordenadasClientes> coordenadas) async {
    final origin =
        '${_currentPosition!.latitude},${_currentPosition!.longitude}';
    final destination =
        '${coordenadas.last.latitud},${coordenadas.last.longitud}';

    List<String> waypoints = coordenadas
        .skip(0)
        .take(coordenadas.length - 1)
        .map((coord) => '${coord.latitud},${coord.longitud}')
        .toList();

    final apiKey =
        'AIzaSyBUDkX3L907helmMoKiKi3odDipeC2exs8'; // Reemplaza por tu clave real
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json?origin=$origin&destination=$destination&waypoints=${waypoints.join('|')}&key=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['routes'].isEmpty) {
        print('No se encontraron rutas');
        return;
      }

      List<LatLng> polylinePoints =
          _decodePolyline(data['routes'][0]['overview_polyline']['points']);
      _addPolyline(polylinePoints);
      _animateCameraToRoute(polylinePoints);
    } else {
      print('Error en la API Directions: ${response.statusCode}');
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polylinePoints = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int shift = 0, result = 0;
      while (true) {
        int b = encoded.codeUnitAt(index) - 63;
        index++;
        result |= (b & 0x1f) << shift;
        shift += 5;
        if (b < 0x20) break;
      }
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      while (true) {
        int b = encoded.codeUnitAt(index) - 63;
        index++;
        result |= (b & 0x1f) << shift;
        shift += 5;
        if (b < 0x20) break;
      }
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      polylinePoints.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return polylinePoints;
  }

  void _addPolyline(List<LatLng> polylinePoints) {
    setState(() {
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: PolylineId('best_route'),
          points: polylinePoints,
          color: Colors.purple,
          width: 6,
        ),
      );
    });
  }

  void _animateCameraToRoute(List<LatLng> polylinePoints) async {
    if (polylinePoints.isEmpty) return;

    double minLat =
        polylinePoints.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    double maxLat =
        polylinePoints.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    double minLng =
        polylinePoints.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    double maxLng =
        polylinePoints.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    final controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  Widget _drawGoogleMap(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: _initialLocation,
      markers: _markers,
      polylines: _polylines,
      mapType: MapType.normal,
      zoomControlsEnabled: true,
      zoomGesturesEnabled: true,
      scrollGesturesEnabled: true,
      rotateGesturesEnabled: true,
      tiltGesturesEnabled: false,
      compassEnabled: true,
      trafficEnabled: true,
      mapToolbarEnabled: true,
      myLocationEnabled: true,
      onMapCreated: (controller) {
        mapController = controller;
        if (!_controller.isCompleted) {
          _controller.complete(controller);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: _coordenadasCargadas
              ? _drawGoogleMap(context)
              : Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
