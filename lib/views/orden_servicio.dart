import 'package:flutter/material.dart';
import 'package:purifreze/views/purifreze.dart';

class OrdenesDeServiciosPage extends StatelessWidget {
  final List<Map<String, String>> data = [
    {"ID": "PC_OTE_xx", "Nombre": "Angel", "Email": "angel@mail.com"},
    {"ID": "PC_ote_XX", "Nombre": "Ana", "Email": "ana@mail.com"},
    {"ID": "PC_ote_13", "Nombre": "Luis", "Email": "luis@mail.com"},
    {"ID": "PC_ote_XX", "Nombre": "Sofía", "Email": "sofia@mail.com"},
    {"ID": "PC_ote_XX", "Nombre": "Carlos", "Email": "carlos@mail.com"},
  ];

  void _openModal(BuildContext context, Map<String, String> row) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Detalle de la orden"),
        content: Text(
            "ID: ${row['ID']}\nNombre: ${row['Nombre']}\nEmail: ${row['Email']}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Cerrar"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LayoutBuilder(builder: (context, constraints) {
          return Card(
            elevation: 6,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Container(
              width: constraints.maxWidth, // Ocupa todo el ancho disponible
              padding: EdgeInsets.all(8),
              child: DataTable(
                columnSpacing: 12,
                headingRowColor: MaterialStateColor.resolveWith(
                    (states) => Colors.teal.shade100),
                columns: const [
                  DataColumn(label: Text("ID")),
                  DataColumn(label: Text("Nombre")),
                  DataColumn(label: Text("Email")),
                  DataColumn(label: Text("Acción")),
                ],
                rows: data
                    .map(
                      (row) => DataRow(
                        cells: [
                          DataCell(Text(row["ID"]!)),
                          DataCell(
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 100),
                              child: Text(
                                row["Nombre"]!,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataCell(
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 150),
                              child: Text(
                                row["Email"]!,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataCell(
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text("Ver"),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          OrdenInstalacionPage()),
                                );

                                // _openModal(context,
                                // row);
                              },
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        }),
      ),
    );
  }
}
