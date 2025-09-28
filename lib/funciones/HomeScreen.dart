import 'package:flutter/material.dart';
import 'package:mentaliza_tec/encuestas/encuesta1.dart';
import 'package:mentaliza_tec/encuestas/encuesta2.dart';
import 'package:mentaliza_tec/encuestas/encuesta3.dart';
import 'citaScreen.dart';
import 'statCita.dart';
import 'qrScreen.dart';
import 'calenScreen.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart'; // <-- ¡Importa la pantalla de Emergencia!

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Encabezado
            _buildHeader(),
            SizedBox(height: 20),
            // Botones de acceso a encuestas
            _buildMenuButton(
              context,
              "Bienestar Relacional",
              Icons.favorite,
              Colors.pink,
              Encuesta1Screen(),
            ),
            _buildMenuButton(
              context,
              "Salud Física",
              Icons.health_and_safety,
              Colors.red,
              Encuesta2Screen(),
            ),
            _buildMenuButton(
              context,
              "Salud Psicológica",
              Icons.psychology,
              Colors.green,
              Encuesta3Screen(),
            ),
            Spacer(),
            // Barra inferior de navegación personalizada
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navIcon(Icons.calendar_today, 'Calendario', Colors.blue, () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CalendarioScreen(),
                      ),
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
                  _navIcon(Icons.psychology, 'Citas', Colors.purple, () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => CitasScreen()),
                    );
                  }),
                  _navIcon(Icons.qr_code, 'QR', Colors.orange.shade700, () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EscaneoQRScreen(),
                      ),
                    );
                  }),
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
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Seleccione una Encuesta",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Icon(Icons.account_circle, size: 40, color: Colors.blue),
        ],
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget screen,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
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
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
