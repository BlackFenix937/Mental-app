import 'package:flutter/material.dart';
import 'package:mentaliza_tec/funciones/citaScreen.dart';
import 'package:mentaliza_tec/funciones/qrScreen.dart';
import 'package:mentaliza_tec/funciones/calenScreen.dart';
import 'package:mentaliza_tec/funciones/HomeScreen.dart';
import 'package:mentaliza_tec/encuestas/bienestar_Rel/encuesDigPar.dart';
import 'package:mentaliza_tec/encuestas/bienestar_Rel/encuesViolGen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart'; // <-- ¡Importa la pantalla de Emergencia!

class Encuesta1Screen extends StatefulWidget {
  @override
  _Encuesta1ScreenState createState() => _Encuesta1ScreenState();
}

class _Encuesta1ScreenState extends State<Encuesta1Screen> {
  double _progresoViolenciaGenero = 0.0;
  double _progresoDiagnosticaPareja = 0.0;
  bool _encuestaRespondida = false;

  @override
  void initState() {
    super.initState();
    _verificarEstadoEncuesta();
  }

  // Verifica el estado de la encuesta y recupera el progreso guardado
  Future<void> _verificarEstadoEncuesta() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _encuestaRespondida = prefs.getBool('encuesta_respondida') ?? false;
      _progresoViolenciaGenero =
          prefs.getDouble('progreso_violencia_genero') ?? 0.0;
      _progresoDiagnosticaPareja =
          prefs.getDouble('progreso_diagnostica_pareja') ?? 0.0;
    });
  }

  // Actualiza el progreso de la encuesta
  Future<void> _actualizarProgreso(String encuesta, double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (encuesta == 'violencia_genero') {
      await prefs.setDouble('progreso_violencia_genero', progreso);
      setState(() {
        _progresoViolenciaGenero = progreso;
      });
    } else if (encuesta == 'diagnostica_pareja') {
      await prefs.setDouble('progreso_diagnostica_pareja', progreso);
      setState(() {
        _progresoDiagnosticaPareja = progreso;
      });
    }
  }

  // Marca la encuesta como respondida
  // ignore: unused_element
  Future<void> _marcarEncuestaRespondida() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('encuesta_respondida', true);
    setState(() {
      _encuestaRespondida = true;
    });
  }

  // Navegar a la encuesta correspondiente
  void _navegarAEncuesta(String title, BuildContext context) {
    if (_encuestaRespondida) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ya has respondido esta encuesta.")),
      );
    } else {
      if (title == "Encuesta Diagnóstica de Pareja") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EncuestaDiagnosticaParejaScreen(
                  onProgresoChange:
                      (progreso) =>
                          _actualizarProgreso('diagnostica_pareja', progreso),
                ),
          ),
        );
      } else if (title == "Escala de Violencia de Género") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EncuestaViolenciaGeneroScreen(
                  onProgresoChange:
                      (progreso) =>
                          _actualizarProgreso('violencia_genero', progreso),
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
                    "Encuesta Diagnóstica de Pareja",
                    _progresoDiagnosticaPareja,
                    Colors.teal,
                    context,
                  ),
                  _buildSurveyCard(
                    "Escala de Violencia de Género",
                    _progresoViolenciaGenero,
                    Colors.red,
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
              Icon(Icons.favorite, color: Colors.blue, size: 30),
              SizedBox(width: 10),
              Text(
                "Encuestas de Bienestar Relacional",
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
            icon: Icon(Icons.article, size: 40, color: Colors.green),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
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
