import 'package:flutter/material.dart';
import 'package:purifreze/views/menu.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? idRuta = prefs.getInt('idRuta');
    try {
      // Obtener la ubicación actual
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final data = {
        "idRuta": idRuta,
        "latitud": position.latitude,
        "longitud": position.longitude,
      };

      final url = Uri.parse("http://192.168.100.12:3000/geo-recorrido");
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      // Enviar la ubicación al servidor
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Json que se envia:: $data');
        final responseData = jsonDecode(response.body);
        print('✅ Respuesta del servidor: $responseData');
        return Future.value(true);
      } else {
        print('❌ Error: ${response.statusCode}');
        print('🔍 Cuerpo: ${response.body}');
        return Future.value(false);
      }
    } catch (e) {
      print('🔥 Error en el callbackDispatcher: $e');
      return Future.value(false);
    }
  });
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Workmanager().initialize(callbackDispatcher, isInDebugMode: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        color: Colors.blue.shade600,
        title: 'PuriFreze',
        theme: ThemeData(
          // This is the theme of your application.
          //
          // TRY THIS: Try running your application with "flutter run". You'll see
          // the application has a purple toolbar. Then, without quitting the app,
          // try changing the seedColor in the colorScheme below to Colors.green
          // and then invoke "hot reload" (save your changes or press the "hot
          // reload" button in a Flutter-supported IDE, or press "r" if you used
          // the command line to start the app).
          //
          // Notice that the counter didn't reset back to zero; the application
          // state is not lost during the reload. To reset the state, use hot
          // restart instead.
          //
          // This works for code too, not just values: Most code changes can be
          // tested with just a hot reload.
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: HomePage());
  }
}
