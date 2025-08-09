import 'package:flutter/material.dart';
import 'package:purifreze/views/api-test.dart';
import 'package:purifreze/views/Lottie_display.dart';
import 'package:purifreze/views/dashboard.dart';
import 'package:purifreze/views/mapa.dart';
import 'package:purifreze/views/orden_servicio.dart';
import 'package:purifreze/views/rutasPage.dart';
import 'package:purifreze/views/serviciosPage.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  bool isCollapsed = true;
  late AnimationController _controller;
  late Animation<double> _animation;

  final double maxWidth = 240;
  final double minWidth = 70;
  late Widget body;
  late String title;
  @override
  void initState() {
    title = "Sistema Purifreze";
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _animation =
        Tween<double>(begin: minWidth, end: maxWidth).animate(_controller);

    body = DashboardPage();
  }

  void toggleSidebar() {
    setState(() {
      isCollapsed = !isCollapsed;
      if (isCollapsed) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget buildSidebar() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Material(
          elevation: 16,
          color: Colors.blue.shade700,
          child: Container(
            width: _animation.value,
            height: double.infinity,
            child: Column(
              children: [
                _buildMenuItem(Icons.build, "Dashboard"),
                // _buildMenuItem(Icons.build, "Servicios"),
                _buildMenuItem(Icons.alt_route, "Rutas"),
                //_buildMenuItem(Icons.location_on, "Geolocalización"),
                Spacer(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    bool showText = _animation.value == maxWidth;
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: showText
          ? Text(
              title,
              style: TextStyle(color: Colors.white),
            )
          : null,
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Seleccionaste "$title"')),
        );
        toggleSidebar(); // Opcional: cerrar al seleccionar
        if (title == "Dashboard") {
          setState(() {
            body = DashboardPage();
            title = "Sistema Purifreze";
          });
        }
        if (title == "Rutas") {
          setState(() {
            body = RutaPage();
            title = "Rutas";
          });
        }

        if (title == "Servicios") {
          setState(() {
            body = ServiciosPage();
          });
        }
        if (title == "Geolocalización") {
          setState(() {
            // body = LottieDisplay();
            body = MapView();
            title = "Geolocalización";
          });
        }
      },
      hoverColor: Colors.blue.shade600,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        title: Text(
          title,
          style: TextStyle(color: Colors.white),
          textAlign: TextAlign.center, // 👈 Cambia aquí el color
        ),
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: toggleSidebar,
        ),
      ),
      body: Stack(
        children: [
          // Contenido principal
          Container(
            color: Color.fromARGB(255, 238, 238, 238),
            child: Center(
              child: body,
            ),
          ),

          // Sidebar overlay (solo visible si no está colapsado)
          if (!isCollapsed)
            Positioned(
              top: 0,
              left: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: toggleSidebar, // Cierra si tocas fuera
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  color: Colors.black54, // Fondo semitransparente
                ),
              ),
            ),

          AnimatedPositioned(
            duration: Duration(milliseconds: 300),
            top: 0,
            bottom: 0,
            left: isCollapsed ? -maxWidth : 0,
            child: buildSidebar(),
          ),
        ],
      ),
    );
  }
}
