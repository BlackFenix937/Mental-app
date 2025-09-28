import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; // Para convertir respuestas a JSON

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({super.key});

  @override
  _ContactFormScreenState createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final TextEditingController nombreController1 = TextEditingController();
  final TextEditingController numeroController1 = TextEditingController();

  final TextEditingController nombreController2 = TextEditingController();
  final TextEditingController numeroController2 = TextEditingController();

  final TextEditingController nombreController3 = TextEditingController();
  final TextEditingController numeroController3 = TextEditingController();

  final int idUsuario =
      1; // Este es un valor de ejemplo, deberías pasarlo desde la pantalla anterior.

  // Método para guardar los contactos en la base de datos
  Future<void> _saveContactsToDatabase() async {
    var url = Uri.parse(
      'http://10.18.204.149/api/cone/guardar_contactos.php',
    ); // Cambia a tu URL del servidor

    // Guardar los contactos manualmente
    for (int i = 0; i < 3; i++) {
      String nombre = '';
      String numero = '';

      if (i == 0) {
        nombre = nombreController1.text;
        numero = numeroController1.text;
      } else if (i == 1) {
        nombre = nombreController2.text;
        numero = numeroController2.text;
      } else if (i == 2) {
        nombre = nombreController3.text;
        numero = numeroController3.text;
      }

      var response = await http.post(
        url,
        body: {
          'id_usuario': idUsuario.toString(),
          'telefono': numero,
          'responsable_telefono': nombre,
        },
      );

      var data = json.decode(response.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Contactos guardados exitosamente")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al guardar los contactos")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Agregar Contactos"),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Campos de texto para ingresar los contactos manualmente
            const Text("Agregar contactos manualmente:"),
            const SizedBox(height: 10),
            TextField(
              controller: nombreController1,
              decoration: InputDecoration(
                labelText: "Nombre del Contacto 1",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            TextField(
              controller: numeroController1,
              decoration: InputDecoration(
                labelText: "Número del Contacto 1",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nombreController2,
              decoration: InputDecoration(
                labelText: "Nombre del Contacto 2",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            TextField(
              controller: numeroController2,
              decoration: InputDecoration(
                labelText: "Número del Contacto 2",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nombreController3,
              decoration: InputDecoration(
                labelText: "Nombre del Contacto 3",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            TextField(
              controller: numeroController3,
              decoration: InputDecoration(
                labelText: "Número del Contacto 3",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saveContactsToDatabase,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                child: Text(
                  "Guardar Contactos",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
