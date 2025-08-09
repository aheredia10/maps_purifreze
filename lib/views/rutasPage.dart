import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:purifreze/clases/Rutas.dart';
import 'package:purifreze/views/mapa.dart';
import 'package:purifreze/views/serviciosPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RutaPage extends StatefulWidget {
  @override
  State<RutaPage> createState() => _RutaPageState();
}

class _RutaPageState extends State<RutaPage> {
  late Future<List<Ruta>> _rutasFuture;
  Widget body = Container();

  @override
  void initState() {
    super.initState();
    _rutasFuture = obtenerRutasDesdeApi();
    body = bodyRutas(context);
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

  Future<List<Ruta>> obtenerRutasDesdeApi() async {
    const url = 'https://5bb875d161ac.ngrok-free.app/geo-rutas/resumen';
    final respuesta = await http.get(Uri.parse(url));

    if (respuesta.statusCode == 200) {
      final List<dynamic> data = jsonDecode(respuesta.body);
      return data.map((json) => Ruta.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener rutas: ${respuesta.statusCode}');
    }
  }

  void _showCustomDialog(BuildContext context, int idRuta) {
    showDialog(
      context: context,
      barrierDismissible: false, // No permite cerrar tocando fuera
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15), // Bordes redondeados
          ),
          elevation: 10, // Sombra más grande
          backgroundColor: Colors.white, // Fondo blanco
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Icono de advertencia
                const Icon(
                  Icons.warning_amber_outlined,
                  color: Colors.orange,
                  size: 50,
                ),
                const SizedBox(height: 20),
                // Título del mensaje
                const Text(
                  '¿Estás seguro que deseas iniciar la ruta?',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                // Contenido del mensaje
                const Text(
                  '¿Quieres aceptar esta acción o cancelarla?',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Fila de botones
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    // Botón Cancelar
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.blue.withOpacity(0.2),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(); // Cerrar el diálogo
                      },
                    ),
                    // Botón Aceptar
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.blue,
                      ),
                      child: const Text(
                        'Aceptar',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await solicitarPermisos();
                        final SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        prefs.setInt('idRuta', idRuta);

                        setState(() {
                          body = MapView();
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget bodyRutas(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<Ruta>>(
          future: _rutasFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No hay datos'));
            }

            final rutas = snapshot.data!;
            final screenWidth = MediaQuery.of(context).size.width;
            final isMobile = screenWidth < 600;
            final cardWidth = isMobile ? screenWidth : screenWidth / 2 - 24;

            return ListView.builder(
              itemCount: rutas.length,
              itemBuilder: (context, index) {
                final ruta = rutas[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: SizedBox(
                    width: cardWidth,
                    child: InkWell(
                      onTap: () {
                        _showCustomDialog(context, ruta.idRuta);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          // ignore: prefer_const_literals_to_create_immutables
                          boxShadow: [
                            const BoxShadow(
                                color: Color.fromARGB(66, 239, 237, 237),
                                blurRadius: 4)
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: double.infinity,
                            ),
                            const SizedBox(width: 12),
                            const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: CircleAvatar(
                                backgroundColor:
                                    Color.fromARGB(255, 6, 64, 122),
                                child: Icon(Icons.alt_route,
                                    color: Color.fromARGB(255, 34, 198, 231)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ruta.usuario.toString(),
                                        style: const TextStyle(
                                            color:
                                                Color.fromARGB(255, 23, 23, 23),
                                            //fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    Text(ruta.unidad.toString(),
                                        style: const TextStyle(
                                            color:
                                                Color.fromARGB(255, 23, 23, 23),
                                            //fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    Text(ruta.kmlInicial.toString(),
                                        style: const TextStyle(
                                            color:
                                                Color.fromARGB(255, 23, 23, 23),
                                            // fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    Text(ruta.fechaHora.toString(),
                                        style: const TextStyle(
                                            color:
                                                Color.fromARGB(255, 11, 11, 11),
                                            // fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.yellow.shade700,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Ruta en proceso',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: body);
  }
}
