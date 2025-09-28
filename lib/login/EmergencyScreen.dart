import 'package:flutter/material.dart';
import 'package:mentaliza_tec/funciones/HomeScreen.dart';
import 'package:mentaliza_tec/funciones/calenScreen.dart';
import 'package:mentaliza_tec/funciones/citaScreen.dart';
import 'package:mentaliza_tec/funciones/qrScreen.dart';
import 'package:mentaliza_tec/login/PerfilScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mentaliza_tec/main.dart';
import 'package:mentaliza_tec/funciones/reporSuces.dart'; // Importamos la pantalla de Reportar Suceso

// ... tus imports aquí ...

class EmergencyScreen extends StatefulWidget {
  @override
  _EmergencyScreenState createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  String? email;
  String? nombre;
  DateTime? _pressStartTime;
  // ignore: unused_field
  bool _isButtonPressed = false;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  Future<void> _getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedEmail = prefs.getString('email');
    String? storedNombre = prefs.getString('nombre');

    if (storedEmail != null && storedNombre != null) {
      setState(() {
        email = storedEmail;
        nombre = storedNombre;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    }
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('email');
    await prefs.remove('nombre');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  void _makeEmergencyCall() async {
    final phoneNumber = 'tel://9932523051';
    if (await canLaunch(phoneNumber)) {
      await launch(phoneNumber);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo realizar la llamada de emergencia')),
      );
    }
  }

  void _onButtonPressStart() {
    setState(() {
      _pressStartTime = DateTime.now();
    });
  }

  void _onButtonPressEnd() {
    setState(() {
      _isButtonPressed = false;
    });

    if (_pressStartTime != null) {
      final pressDuration = DateTime.now().difference(_pressStartTime!);
      if (pressDuration.inSeconds >= 10) {
        _makeEmergencyCall();
      }
    }
  }

  void _showUserProfile() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nombre: $nombre',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text('Correo: $email', style: TextStyle(fontSize: 16)),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PerfilScreen()),
                  );
                },
                child: Text('Editar perfil'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                ),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _logout,
                child: Text('Cerrar sesión'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                ),
              ),
            ],
          ),
        );
      },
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
          Icon(icon, size: 32, color: color),
          Text(label, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(
                    Icons.account_circle,
                    size: 40,
                    color: Colors.blue,
                  ),
                  onPressed: _showUserProfile,
                ),
              ),
            ),
            Column(
              children: [
                Text(
                  "¿Estás en peligro?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                GestureDetector(
                  onLongPressStart: (details) => _onButtonPressStart(),
                  onLongPressEnd: (details) => _onButtonPressEnd(),
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "EMERGENCIA",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReporSucesScreen(),
                      ),
                    );
                  },
                  icon: Icon(Icons.report, color: Colors.white),
                  label: Text(
                    'Reportar Suceso',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navIcon(Icons.home, 'Inicio', Colors.blue, () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CalendarioScreen(),
                      ),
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
}
