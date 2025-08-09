import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:purifreze/clases/servicios.dart';
import 'package:workmanager/workmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServiciosPage extends StatefulWidget {
  const ServiciosPage({Key? key}) : super(key: key);

  @override
  _ServiciosPageState createState() => _ServiciosPageState();
}

class _ServiciosPageState extends State<ServiciosPage> {
  late Future<List<Servicio>> _serviciosFuture;
  Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  int? servicioActivoIndex;

  @override
  void initState() {
    super.initState();
    _serviciosFuture = obtenerServiciosDesdeApi();
  }

  Future<List<Servicio>> obtenerServiciosDesdeApi() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? idRuta = prefs.getInt('idRuta');

    final url =
        'https://5bb875d161ac.ngrok-free.app/geo-rutas-detalle/resumen-servicios/$idRuta'; // o tu IP local si usas dispositivo físico

    final response = await http.get(
      Uri.parse(url),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Servicio.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener servicios: ${response.statusCode}');
    }
  }

  Future<void> solicitarPermisos() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        throw Exception("Permisos denegados permanentemente");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<Servicio>>(
        future: _serviciosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay servicios disponibles'));
          }

          final servicios = snapshot.data!;

          return listView(servicios);
        },
      ),
    );
  }

  Widget listView(List<Servicio> servicios) {
    return ListView.builder(
      itemCount: servicios.length,
      itemBuilder: (context, index) {
        final servicio = servicios[index];
        final bool esActivo = index == servicioActivoIndex;

        return AnimatedOpacity(
          duration: Duration(milliseconds: 300),
          opacity: servicioActivoIndex == null || esActivo ? 1.0 : 0.4,
          child: Dismissible(
            key: Key(UniqueKey().toString()),
            direction: DismissDirection.endToStart,
            onDismissed: (direction) {
              // Acción al eliminar
            },
            background: Container(
              padding: const EdgeInsets.only(right: 20),
              color: Colors.redAccent,
              alignment: Alignment.centerRight,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: Card(
              shape: RoundedRectangleBorder(
                side: esActivo
                    ? BorderSide(color: Colors.blue, width: 2)
                    : BorderSide.none,
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: esActivo ? 10 : 4,
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              color: esActivo ? Color(0xFFE1F5FE) : Color(0xFFF6FDF7),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(
                            icon: Icons.store,
                            text: 'Cliente: ${servicio.cliente}',
                          ),
                          SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.access_time,
                            text: 'Horario: ${servicio.fechaHora}',
                          ),
                          SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.person,
                            text: 'Operador: ${servicio.servicio}',
                          ),
                          /* SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.bug_report,
                            text: 'Servicio: Fumigación',
                          ),
                          SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.emoji_transportation_sharp,
                            text: 'Unidad: ${servicio.unidad}',
                          ),
                          SizedBox(height: 8),
                          _InfoRow(
                            icon: Icons.directions_walk,
                            text: 'KM Inicial: ${servicio.kmInicial}',
                          ),*/
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        await solicitarPermisos();
                        /*final SharedPreferences prefs = await _prefs;
                        prefs.setInt('idRuta', servicio.idRutaDetalle);*/
                        // Guardar índice activo
                        setState(() {
                          servicioActivoIndex = index;
                        });

                        // Registra la tarea periódica
                        await Workmanager().registerPeriodicTask(
                          "enviar_ubicacion_task",
                          "enviarUbicacion",
                          frequency: Duration(minutes: 15),
                          existingWorkPolicy: ExistingWorkPolicy.replace,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Rastreo activado en segundo plano'),
                          ),
                        );
                      },
                      child: const Text('Iniciar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Color.fromARGB(255, 16, 168, 195)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}
