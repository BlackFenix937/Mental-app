import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mentaliza_tec/funciones/citaScreen.dart';
import 'package:mentaliza_tec/funciones/statCita.dart';
import 'package:mentaliza_tec/funciones/qrScreen.dart';
import 'package:mentaliza_tec/funciones/calenScreen.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';
import 'package:mentaliza_tec/encuestas/salud_Fis/encDiagSalFis.dart';
import 'package:mentaliza_tec/encuestas/salud_Fis/encViolFisic.dart';

class Encuesta2Screen extends StatefulWidget {
  @override
  _Encuesta2ScreenState createState() => _Encuesta2ScreenState();
}

class _Encuesta2ScreenState extends State<Encuesta2Screen> {
  double _progresoDiagnosticaSalud = 0.0;
  double _progresoViolenciaFisica = 0.0;
  bool _encuestaRespondida = false;

  @override
  void initState() {
    super.initState();
    _verificarEstadoEncuesta();
  }

  Future<void> _verificarEstadoEncuesta() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _encuestaRespondida = prefs.getBool('encuesta2_respondida') ?? false;
      _progresoDiagnosticaSalud =
          prefs.getDouble('progreso_diagnostica_salud') ?? 0.0;
      _progresoViolenciaFisica =
          prefs.getDouble('progreso_violencia_fisica') ?? 0.0;
    });
  }

  Future<void> _actualizarProgreso(String encuesta, double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (encuesta == 'diagnostica_salud') {
      await prefs.setDouble('progreso_diagnostica_salud', progreso);
      setState(() {
        _progresoDiagnosticaSalud = progreso;
      });
    } else if (encuesta == 'violencia_fisica') {
      await prefs.setDouble('progreso_violencia_fisica', progreso);
      setState(() {
        _progresoViolenciaFisica = progreso;
      });
    }
  }

  // ignore: unused_element
  Future<void> _marcarEncuestaRespondida() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('encuesta2_respondida', true);
    setState(() {
      _encuestaRespondida = true;
    });
  }

  void _navegarAEncuesta(String title, BuildContext context) {
    if (_encuestaRespondida) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ya has respondido esta encuesta.")),
      );
    } else {
      if (title == "Encuesta Diagnóstica de Salud Física") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EncuestaDiagnosticaSaludFisicaScreen(
                  onProgresoChange:
                      (progreso) =>
                          _actualizarProgreso('diagnostica_salud', progreso),
                ),
          ),
        );
      } else if (title == "Escala de Violencia Física de Straus") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EncuestaViolenciaFisicaScreen(
                  onProgresoChange:
                      (progreso) =>
                          _actualizarProgreso('violencia_fisica', progreso),
                ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  _buildSurveyCard(
                    "Encuesta Diagnóstica de Salud Física",
                    _progresoDiagnosticaSalud,
                    Colors.blue,
                    context,
                  ),
                  _buildSurveyCard(
                    "Escala de Violencia Física de Straus",
                    _progresoViolenciaFisica,
                    Colors.orange,
                    context,
                  ),
                ],
              ),
            ),
            _buildBottomNavigationBar(context),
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
          Row(
            children: [
              Icon(Icons.health_and_safety, color: Colors.blue, size: 30),
              SizedBox(width: 10),
              Text(
                "Encuestas de Salud Física",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Icon(Icons.account_circle, size: 40, color: Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: "Buscar Encuesta",
          filled: true,
          fillColor: Colors.grey[200],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildSurveyCard(
    String title,
    double progress,
    Color color,
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () {
        _navegarAEncuesta(title, context);
      },
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ClipPath(
          clipper: FolderClipper(),
          child: Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.8),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    backgroundColor: Colors.white,
                    color: Colors.yellow,
                    minHeight: 10,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  "${progress.toStringAsFixed(1)}%",
                  style: TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(Icons.home, size: 40, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CalendarioScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.local_hospital, size: 40, color: Colors.teal),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetalleCitaScreen(title: ''),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.psychology, size: 40, color: Colors.purple),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CitasScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.lightbulb,
              size: 40,
              color: Colors.yellow.shade700,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EscaneoQRScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.warning_amber_rounded,
              size: 35,
              color: Colors.red,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EmergencyScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class FolderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.lineTo(0, size.height - 10);
    path.lineTo(size.width, size.height - 10);
    path.lineTo(size.width, 0);
    path.moveTo(20, 0);
    path.lineTo(size.width - 40, 0);
    path.lineTo(size.width - 20, 10);
    path.lineTo(20, 10);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}
