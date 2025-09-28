import 'package:flutter/material.dart';
import 'HomeScreen.dart';
import 'calenScreen.dart';
import 'citaScreen.dart';
import 'qrScreen.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';

class DetalleCitaScreen extends StatelessWidget {
  final String observaciones;
  final String fecha;
  final String estadoEmocional;
  final String recomendaciones;

  DetalleCitaScreen({
    this.observaciones = '',
    this.fecha = '',
    this.estadoEmocional = '',
    this.recomendaciones = '',
    required String title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        title: const Text(
          'Detalles de la Cita',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: const SizedBox(), // Para mantener simetría
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 30),
            color: Colors.white,
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCard(
            title: 'Consejo',
            content:
                observaciones.isNotEmpty
                    ? observaciones
                    : 'No se proporcionó consejo.',
            icon: Icons.chat_bubble_outline,
            color: Colors.lightBlue.shade50,
          ),
          _buildCard(
            title: 'Fecha de la cita',
            content: fecha.isNotEmpty ? fecha : 'Sin fecha',
            icon: Icons.calendar_today,
            color: Colors.amber.shade100,
          ),
          _buildCard(
            title: 'Estado emocional',
            content:
                estadoEmocional.isNotEmpty
                    ? estadoEmocional
                    : 'No especificado',
            icon: Icons.mood,
            color: Colors.purple.shade100,
          ),
          _buildCard(
            title: 'Recomendaciones',
            content:
                recomendaciones.isNotEmpty
                    ? recomendaciones
                    : 'No hay recomendaciones disponibles.',
            icon: Icons.tips_and_updates_outlined,
            color: Colors.green.shade100,
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              label: const Text(
                'Volver',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(0, -1),
            ),
          ],
        ),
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
            _navIcon(Icons.qr_code, 'QR', Colors.orange.shade700, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => EscaneoQRScreen()),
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

  Widget _buildCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: Colors.black54),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(icon: Icon(icon, size: 28, color: color), onPressed: onTap),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
