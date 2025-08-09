import 'package:flutter/material.dart';
import 'package:signature/signature.dart';

void main() => runApp(MaterialApp(home: InstallationOrderPage()));

class InstallationOrderPage extends StatelessWidget {
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Orden de Instalación")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.network(
                  'https://i.imgur.com/MT5Fz0G.png', // Reemplazar con logo de Purifreeze si se desea
                  width: 120,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("ORDEN DE INSTALACION",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text("Datos del contrato",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("No Folio: 226"),
                    Text("Tipo: RENTA"),
                  ],
                )
              ],
            ),
            Divider(),

            // Datos del servicio
            _sectionTitle("Datos del servicio"),
            _infoRow("No Folio:", "980"),
            _infoRow("Status:", "CONFIRMADO"),
            _infoRow("Técnico:", "MANUEL VAZQUEZ RAMIREZ"),
            _infoRow("Fecha Servicio:", "viernes, 11 julio 2025"),
            _infoRow("Hora del servicio:", "09:00 AM"),

            SizedBox(height: 16),

            // Datos del cliente
            _sectionTitle("Datos del cliente"),
            _infoRow("Cliente:", "FRANCISCO TORRES ROLDAN"),
            _infoRow("Dirección:",
                "CALLE RISCO, MANZANA 1 LOTE FRACCIONAMIENTO ALTOZANO TAMANCHE CP.97345"),
            _infoRow("Coordenadas:", "21.12753482277, -89.63486985610008"),

            _sectionTitle("Información del contacto"),
            _infoRow("Correo:", "pacotorres@sinmexmexico.com"),
            _infoRow("Teléfono:", "5526900332"),

            SizedBox(height: 16),

            // Equipos instalados
            _sectionTitle("Equipos instalados"),
            _buildTable(headers: [
              "MODELO",
              "SERIE"
            ], rows: [
              ["OSMOSIS PF 100 GDP -UV TDS", "PF-OIP-100-097"],
              ["TANQUE METALICO 3.2 G - 12 LITROS", "PF-TM-12L-153"],
            ]),

            SizedBox(height: 16),

            _sectionTitle("Insumos del servicio"),
            _buildTable(headers: [
              "Refacción",
              "Cantidad",
              "Total"
            ], rows: [
              ["", "", "\$0.00"]
            ]),

            SizedBox(height: 16),

            // Observaciones
            _sectionTitle("Observaciones antes del servicio"),
            Text("Observaciones generales del servicio",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
                "• RECIBI DE FRANCISCO TORRES ROLDAN LA CANTIDAD DE \$ 500.00 SON: QUINIENTOS PESOS 00/100 POR CONCEPTO DE PRIMERA RENTA DE EQUIPO DE OSMOSIS INVERSA DE CONTRATO No. 226 FIRMADO POR FRANCISCO TORRES ROLDAN Y JULIO SOSA ESCALANTE. DICHA CANTIDAD DE DINERO SERÁ RECIBIDA POR EL TÉCNICO MANUEL VAZQUEZ RAMIREZ."),
            Text("• MERIDA YUCATAN A 11 DE JULIO DE 2025."),

            SizedBox(height: 24),

            // Firma digital
            Text("Firma del técnico",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Container(
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Signature(
                controller: _signatureController,
                backgroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    _signatureController.clear();
                  },
                  child: Text("Limpiar firma"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text(title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              width: 140,
              child:
                  Text(label, style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildTable(
      {required List<String> headers, required List<List<String>> rows}) {
    return Table(
      border: TableBorder.all(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade300),
          children: headers
              .map((h) => Padding(
                    padding: EdgeInsets.all(8),
                    child:
                        Text(h, style: TextStyle(fontWeight: FontWeight.bold)),
                  ))
              .toList(),
        ),
        ...rows.map((row) => TableRow(
              children: row
                  .map((cell) => Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(cell),
                      ))
                  .toList(),
            ))
      ],
    );
  }
}
