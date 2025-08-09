import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GeoRutaDetalleService {
  final String apiUrl = 'https://5bb875d161ac.ngrok-free.app/geo-rutas-detalle';

  // Función para actualizar un recurso
  Future<Map<String, dynamic>> updateGeoRutaDetalle(
      int id, String observaciones, int status) async {
    // Construimos la URL
    final url = Uri.parse('$apiUrl/$id');

    // Enviamos la solicitud PATCH
    try {
      final response = await http.patch(
        url,
        headers: {
          'Content-Type':
              'application/json', // Especificamos que el cuerpo será en formato JSON
        },
        body: json.encode({
          'observaciones': observaciones,
          'status': status,
        }), // Convertimos el mapa a un JSON
      );

      if (response.statusCode == 200) {
        // Si la respuesta es exitosa, retornamos los datos actualizados
        return json.decode(response.body);
      } else {
        // Si no fue exitosa, lanzamos un error
        throw Exception(
            'Error al actualizar el recurso: ${response.statusCode}');
      }
    } catch (error) {
      // Si hay un error en la solicitud
      throw Exception('Error en la solicitud HTTP: $error');
    }
  }

  // Función para eliminar un recurso
  Future<void> deleteGeoRutaDetalle(int id) async {
    // Construimos la URL
    final url = Uri.parse('$apiUrl/$id');

    // Enviamos la solicitud DELETE
    try {
      final response = await http.delete(url);

      if (response.statusCode != 200) {
        // Si no fue exitosa, lanzamos un error
        throw Exception('Error al eliminar el recurso: ${response.statusCode}');
      }
    } catch (error) {
      // Si hay un error en la solicitud
      throw Exception('Error en la solicitud HTTP: $error');
    }
  }
}
