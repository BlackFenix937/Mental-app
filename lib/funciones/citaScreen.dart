import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'qrScreen.dart';
import 'calenScreen.dart';
import 'statCita.dart';
import 'HomeScreen.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';
// ignore: duplicate_import
import 'statCita.dart';

class CitasScreen extends StatefulWidget {
  @override
  _CitasScreenState createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  Future<List<SeguimientoUsuario>>? futureSeguimientos;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndFetch();
  }

  void _loadUserIdAndFetch() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userIdStr = prefs.getString('user_id');

    if (userIdStr != null) {
      int userId = int.parse(userIdStr);
      setState(() {
        futureSeguimientos = fetchSeguimientos(userId);
      });
    } else {
      print('No se encontró user_id en SharedPreferences');
    }
  }

  Future<List<SeguimientoUsuario>> fetchSeguimientos(int userId) async {
    final response = await http.get(
      Uri.parse(
        'http://10.18.204.149/api/cone/seguimientos.php?usuario=$userId',
      ),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => SeguimientoUsuario.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar datos: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade600,
        title: const Text(
          'Citas Asignadas',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body:
          futureSeguimientos == null
              ? Center(child: CircularProgressIndicator())
              : FutureBuilder<List<SeguimientoUsuario>>(
                future: futureSeguimientos,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Text(
                        'No hay observaciones.',
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  } else {
                    final seguimientos = snapshot.data!;
                    return ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: seguimientos.length,
                      itemBuilder: (context, index) {
                        final seguimiento = seguimientos[index];
                        return CitaItem(
                          title: seguimiento.observaciones,
                          fecha: seguimiento.fechaSeguimiento,
                          estadoEmocional: seguimiento.estadoEmocional,
                          recomendaciones: seguimiento.recomendaciones,
                        );
                      },
                    );
                  }
                },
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
            _navIcon(Icons.local_hospital, 'Detalles Cita', Colors.teal, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => DetalleCitaScreen(title: ''),
                ),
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

class CitaItem extends StatelessWidget {
  final String title;
  final String fecha;
  final String estadoEmocional;
  final String recomendaciones;

  CitaItem({
    required this.title,
    required this.fecha,
    required this.estadoEmocional,
    required this.recomendaciones,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      shadowColor: Colors.purple.shade100,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.isNotEmpty ? title : 'Sin observaciones',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.purple.shade800,
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey.shade700,
                ),
                SizedBox(width: 6),
                Text(
                  'Fecha: $fecha',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                ),
              ],
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade600,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => DetalleCitaScreen(
                            observaciones: title,
                            fecha: fecha,
                            estadoEmocional: estadoEmocional,
                            recomendaciones: recomendaciones,
                            title: '',
                          ),
                    ),
                  );
                },
                child: Text(
                  'Ver Detalles',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SeguimientoUsuario {
  final int idSeguimiento;
  final int idUsuario;
  final String fechaSeguimiento;
  final String observaciones;
  final String estadoEmocional;
  final String recomendaciones;
  final int idProfesional;

  SeguimientoUsuario({
    required this.idSeguimiento,
    required this.idUsuario,
    required this.fechaSeguimiento,
    required this.observaciones,
    required this.estadoEmocional,
    required this.recomendaciones,
    required this.idProfesional,
  });

  factory SeguimientoUsuario.fromJson(Map<String, dynamic> json) {
    return SeguimientoUsuario(
      idSeguimiento: int.parse(json['id_seguimiento'].toString()),
      idUsuario: int.parse(json['id_usuario'].toString()),
      fechaSeguimiento: json['fecha_seguimiento'] ?? '',
      observaciones: json['observaciones'] ?? '',
      estadoEmocional: json['estado_emocional'] ?? '',
      recomendaciones: json['recomendaciones'] ?? '',
      idProfesional: int.parse(json['id_profesional'].toString()),
    );
  }
}
