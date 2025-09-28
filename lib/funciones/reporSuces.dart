import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Asegúrate de importar o definir estas pantallas
import 'calenScreen.dart';
import 'homescreen.dart';
import 'citascreen.dart';
import 'statcita.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';

class ReporSucesScreen extends StatefulWidget {
  @override
  _ReporSucesScreenState createState() => _ReporSucesScreenState();
}

class _ReporSucesScreenState extends State<ReporSucesScreen> {
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _ubicacionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _obtenerUbicacion();
  }

  Future<void> _obtenerUbicacion() async {
    bool servicioHabilitado;
    LocationPermission permiso;

    servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Por favor, habilita los servicios de ubicación'),
        ),
      );
      return;
    }

    permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Permiso de ubicación denegado')),
        );
        return;
      }
    }

    if (permiso == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Permiso de ubicación permanentemente denegado'),
        ),
      );
      return;
    }

    Position posicion = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _ubicacionController.text =
          'Lat: ${posicion.latitude}, Lon: ${posicion.longitude}';
    });
  }

  Future<void> _enviarReporte() async {
    final prefs = await SharedPreferences.getInstance();
    final usuarioId = prefs.getString('user_id');

    if (usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se encontró el ID del usuario')),
      );
      return;
    }

    final url = Uri.parse(
      'http://10.18.204.149/api/cone/insertar_alerta.php',
    ); // Cambia localhost por tu IP local si es necesario

    try {
      final response = await http.post(
        url,
        body: {
          'ubicacion': _ubicacionController.text,
          'descripcion': _descripcionController.text,
          'usuario_id': usuarioId,
        },
      );

      final data = json.decode(response.body);
      if (data['success']) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Reporte enviado con éxito')));
        _descripcionController.clear();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${data['message']}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al enviar el reporte')));
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              margin: EdgeInsets.only(bottom: 20),
              child: Center(child: Text("Imagen")),
            ),
            _buildInputField(
              Icons.report_problem,
              "¿Qué está sucediendo?",
              _descripcionController,
            ),
            _buildInputField(
              Icons.location_on,
              "Ubicación",
              _ubicacionController,
              enabled: false,
            ),
            _buildButton("Enviar reporte", Colors.blue, _enviarReporte),
            SizedBox(height: 20),
            _buildButton("Mensaje de emergencia", Colors.red, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EmergencyScreen()),
              );
            }),
            SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navIcon(Icons.calendar_today, 'Calendario', Colors.blue, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => CalendarioScreen()),
              );
            }),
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
            _navIcon(Icons.local_hospital, 'Detalle Cita', Colors.teal, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => DetalleCitaScreen(title: ''),
                ),
              );
            }),
            _navIcon(Icons.warning_amber_rounded, 'Emergencia', Colors.red, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EmergencyScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    IconData icon,
    String hint,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        enabled: enabled,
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
          Icon(icon, color: color),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
