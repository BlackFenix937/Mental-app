import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mentaliza_tec/funciones/citaScreen.dart';
import 'package:mentaliza_tec/funciones/statCita.dart';
import 'package:mentaliza_tec/funciones/qrScreen.dart';
import 'package:mentaliza_tec/funciones/calenScreen.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';
import 'package:mentaliza_tec/encuestas/salud_Psicol/encBienEmoc.dart';
import 'package:mentaliza_tec/encuestas/salud_Psicol/encEstEmoc.dart';

class Encuesta3Screen extends StatefulWidget {
  @override
  _Encuesta3ScreenState createState() => _Encuesta3ScreenState();
}

class _Encuesta3ScreenState extends State<Encuesta3Screen> {
  double _progresoBienestarEmocional = 0.0;
  double _progresoEstadoEmocional = 0.0;
  bool _encuestaRespondida = false;

  @override
  void initState() {
    super.initState();
    _verificarEstadoEncuesta();
  }

  Future<void> _verificarEstadoEncuesta() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _encuestaRespondida = prefs.getBool('encuesta3_respondida') ?? false;
      _progresoBienestarEmocional =
          prefs.getDouble('progreso_bienestar_emocional') ?? 0.0;
      _progresoEstadoEmocional =
          prefs.getDouble('progreso_estado_emocional') ?? 0.0;
    });
  }

  Future<void> _actualizarProgreso(String encuesta, double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (encuesta == 'bienestar_emocional') {
      await prefs.setDouble('progreso_bienestar_emocional', progreso);
      setState(() {
        _progresoBienestarEmocional = progreso;
      });
    } else if (encuesta == 'estado_emocional') {
      await prefs.setDouble('progreso_estado_emocional', progreso);
      setState(() {
        _progresoEstadoEmocional = progreso;
      });
    }
  }

  // ignore: unused_element
  Future<void> _marcarEncuestaRespondida() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('encuesta3_respondida', true);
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
      if (title == "Encuesta de Bienestar Emocional") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EncuesBieEmocScreen(
                  onProgresoChange:
                      (progreso) =>
                          _actualizarProgreso('bienestar_emocional', progreso),
                ),
          ),
        );
      } else if (title == "Encuesta de Estado Emocional") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EncEstEmocScreen(
                  onProgresoChange:
                      (progreso) =>
                          _actualizarProgreso('estado_emocional', progreso),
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
                    "Encuesta de Bienestar Emocional",
                    _progresoBienestarEmocional,
                    Colors.purple,
                    context,
                  ),
                  _buildSurveyCard(
                    "Encuesta de Estado Emocional",
                    _progresoEstadoEmocional,
                    Colors.pink,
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
              Icon(Icons.psychology, color: Colors.green, size: 30),
              SizedBox(width: 10),
              Text(
                "Encuestas de Salud Psicológica",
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
