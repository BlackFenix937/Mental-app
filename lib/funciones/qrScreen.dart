import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Asegúrate de importar tus pantallas aquí
import 'package:mentaliza_tec/funciones/calenScreen.dart';
import 'package:mentaliza_tec/funciones/citaScreen.dart';
import 'package:mentaliza_tec/funciones/HomeScreen.dart';
import 'package:mentaliza_tec/funciones/statCita.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';

class EscaneoQRScreen extends StatefulWidget {
  @override
  _EscaneoQRScreenState createState() => _EscaneoQRScreenState();
}

class _EscaneoQRScreenState extends State<EscaneoQRScreen> {
  final TextEditingController _conductorController = TextEditingController();
  final TextEditingController _fechaController = TextEditingController();
  final TextEditingController _placasController = TextEditingController();

  Future<void> enviarReporte() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? usuarioId = prefs.getString('user_id');

    if (usuarioId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: No se encontró usuario.")));
      return;
    }

    final url = Uri.parse(
      'http://10.18.204.149/api/cone/reporte_conductor.php',
    );
    final response = await http.post(
      url,
      body: {
        'descripcion': _conductorController.text,
        'fecha': _fechaController.text,
        'placa': _placasController.text,
        'usuario_id': usuarioId,
      },
    );

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _limpiarCampos();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Reporte enviado exitosamente')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'Error al enviar reporte'),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar la respuesta: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error al enviar reporte, estado: ${response.statusCode}',
          ),
        ),
      );
    }
  }

  void _limpiarCampos() {
    _conductorController.clear();
    _fechaController.clear();
    _placasController.clear();
  }

  Future<void> _seleccionarFecha() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _fechaController.text = pickedDate.toLocal().toString().split(' ')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            children: [
              Container(
                width: 200,
                height: 200,
                color: Colors.grey[300],
                margin: EdgeInsets.only(bottom: 20),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRoundedButton("Escanear Qr", Colors.red),
                  _buildRoundedButton("Subir QR", Colors.amber),
                ],
              ),
              SizedBox(height: 10),
              _buildRoundedButton("Exportar datos del conductor", Colors.green),
              SizedBox(height: 20),
              _buildInputField(
                Icons.person,
                "¿Qué hizo el conductor?",
                _conductorController,
              ),
              _buildDateField(),
              _buildInputField(
                Icons.car_rental,
                "Placas del vehículo",
                _placasController,
              ),
              SizedBox(height: 10),
              _buildButton("Enviar Mensaje de emergencia", Colors.red, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EmergencyScreen()),
                );
              }),
              _buildButton(
                "Elaborar reporte al conductor",
                Colors.blue,
                enviarReporte,
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _navIcon(
                      Icons.calendar_today,
                      'Calendario',
                      Colors.blue,
                      () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CalendarioScreen(),
                          ),
                        );
                      },
                    ),
                    _navIcon(Icons.article, 'Encuestas', Colors.green, () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                      );
                    }),
                    _navIcon(Icons.psychology, 'Citas', Colors.purple, () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => CitasScreen()),
                      );
                    }),
                    _navIcon(
                      Icons.local_hospital,
                      'Detalle Cita',
                      Colors.teal,
                      () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetalleCitaScreen(title: ''),
                          ),
                        );
                      },
                    ),
                    _navIcon(
                      Icons.warning_amber_rounded,
                      'Emergencia',
                      Colors.red,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EmergencyScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navIcon(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 35, color: color),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRoundedButton(String text, Color color) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: StadiumBorder(),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: Text(text, style: TextStyle(color: Colors.white)),
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: _seleccionarFecha,
      child: AbsorbPointer(
        child: TextField(
          controller: _fechaController,
          decoration: InputDecoration(
            hintText: 'Fecha y hora del suceso',
            prefixIcon: Icon(Icons.calendar_today),
            filled: true,
            fillColor: Colors.grey[300],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    IconData icon,
    String hint,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.grey[300],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String text, Color color, Function onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        onPressed: () => onPressed(),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          child: Text(text, style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
