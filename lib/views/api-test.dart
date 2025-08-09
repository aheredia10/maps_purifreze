import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:purifreze/clases/servicios.dart';
// Donde tengas obtenerServiciosDesdeApi()

class ListaServiciosWidget extends StatefulWidget {
  @override
  _ListaServiciosWidgetState createState() => _ListaServiciosWidgetState();
}

class _ListaServiciosWidgetState extends State<ListaServiciosWidget> {
  late Future<List<Servicio>> _serviciosFuture;

  @override
  void initState() {
    super.initState();
    _serviciosFuture = obtenerServiciosDesdeApi();
  }

  Future<List<Servicio>> obtenerServiciosDesdeApi() async {
    const url =
        'http://192.168.100.12:3000/geo-rutas'; // o tu IP local si usas dispositivo físico

    final respuesta = await http.get(Uri.parse(url));

    if (respuesta.statusCode == 200) {
      final List<dynamic> data = jsonDecode(respuesta.body);
      return data.map((json) => Servicio.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener servicios: ${respuesta.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lista de rutas')),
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

          return ListView.builder(
            itemCount: servicios.length,
            itemBuilder: (context, index) {
              final servicio = servicios[index];
              return ListTile(
                title: Text('Ruta ID: ${servicio.idRutaDetalle}'),
                subtitle: Text('Usuario:, Cliente: '),
                //trailing: Text('Tipo: ${servicio.idTipoServicio}'),
              );
            },
          );
        },
      ),
    );
  }
}
