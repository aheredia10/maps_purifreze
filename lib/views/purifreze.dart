import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orden de Instalación',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: OrdenInstalacionPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class OrdenInstalacionPage extends StatefulWidget {
  @override
  _OrdenInstalacionPageState createState() => _OrdenInstalacionPageState();
}

class _OrdenInstalacionPageState extends State<OrdenInstalacionPage> {
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  Uint8List? _signatureImage;

  Future<void> _saveSignature() async {
    if (_signatureController.isNotEmpty) {
      final image = await _signatureController.toPngBytes();
      setState(() {
        _signatureImage = image;
      });
      // Aquí puedes guardarla localmente o subirla al servidor
    }
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orden de Instalación')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "OBSERVACIONES GENERALES DEL SERVICIO",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "● RECIBÍ DE FRANCISCO TORRES ROLDAN LA CANTIDAD DE \$500.00..."
              "\n● MÉRIDA YUCATÁN A 11 DE JULIO DE 2025.",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 32),

            // Firma digital
            Text(
              "Firma del técnico",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Container(
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Signature(
                controller: _signatureController,
                backgroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    _signatureController.clear();
                  },
                  icon: Icon(Icons.clear),
                  label: Text("Limpiar"),
                ),
                SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _saveSignature,
                  icon: Icon(Icons.save),
                  label: Text("Guardar Firma"),
                ),
              ],
            ),
            if (_signatureImage != null) ...[
              SizedBox(height: 24),
              Text("Firma capturada:", style: TextStyle(fontWeight: FontWeight.bold)),
              Image.memory(_signatureImage!, height: 120),
            ],
          ],
        ),
      ),
    );
  }
}