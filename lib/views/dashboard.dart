import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard Cards',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: DashboardPage(),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final List<DashboardCardData> cards = [
    DashboardCardData(
      title: "Vehículos en Ruta",
      subtitle: "Datos Actualizados",
      value: "2",
      icon: Icons.local_shipping,
      color: Colors.blue,
    ),
    DashboardCardData(
      title: "Distancia Total Hoy",
      subtitle: "Datos Actualizados",
      value: "124 km",
      icon: Icons.alt_route,
      color: Colors.pink,
    ),
    DashboardCardData(
      title: "Alertas Recientes",
      subtitle: "Datos Actualizados",
      value: "3",
      icon: Icons.warning,
      color: Colors.orange,
    ),
    DashboardCardData(
      title: "Próximo Mantenimiento",
      subtitle: "Datos Actualizados",
      value: "En 5 días",
      icon: Icons.build,
      color: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final cardWidth = isMobile ? screenWidth : screenWidth / 2 - 24;

    return Scaffold(
      //backgroundColor: Colors.grey[900],
      backgroundColor: Color.fromARGB(255, 238, 234, 234),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: cards
              .map((card) => SizedBox(
                    width: cardWidth,
                    child: DashboardCard(card),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class DashboardCardData {
  final String title;
  final String subtitle;
  final String value;
  final IconData icon;
  final Color color;

  DashboardCardData({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class DashboardCard extends StatelessWidget {
  final DashboardCardData data;

  DashboardCard(this.data);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Color.fromARGB(66, 239, 237, 237), blurRadius: 4)
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: double.infinity,
            color: data.color,
          ),
          SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: CircleAvatar(
              backgroundColor: Color.fromARGB(255, 6, 64, 122),
              child: Icon(data.icon, color: Colors.white),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.title,
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  Text(data.subtitle,
                      style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  SizedBox(height: 8),
                  Text(
                    data.value,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
