import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:mentaliza_tec/main.dart'; // Asegúrate de importar main.dart

class creaUserScreen extends StatefulWidget {
  const creaUserScreen({super.key});

  @override
  _CreaUserScreenState createState() => _CreaUserScreenState();
}

class _CreaUserScreenState extends State<creaUserScreen> {
  final nombreController = TextEditingController();
  final correoController = TextEditingController();
  final curpController = TextEditingController();
  final passwordController = TextEditingController();
  final numeroController = TextEditingController();

  bool isEstudio = false;
  bool isTrabajo = false;

  String genero = "Prefiero no decirlo";
  String fechaNacimiento = "01/01/1990";
  String ubicacion = "Obteniendo ubicación...";

  String? selectedUniversidad;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => ubicacion = "Servicios de ubicación deshabilitados");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          setState(() => ubicacion = "Permiso de ubicación denegado");
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        ubicacion = "${position.latitude}, ${position.longitude}";
      });
    } catch (e) {
      setState(() => ubicacion = "No se pudo encontrar la localización");
      debugPrint("Error obteniendo ubicación: $e");
    }
  }

  void _guardarUsuario() async {
    var url = Uri.parse('http://10.18.204.149/api/cone/registrar_usuarios.php');

    try {
      var response = await http.post(
        url,
        body: {
          'nombre': nombreController.text,
          'correo': correoController.text,
          'passw': passwordController.text,
          'telefono': numeroController.text,
          'fecha_nacimiento': _formatFechaForDatabase(fechaNacimiento),
          'genero': genero,
          'ubicacion': ubicacion,
          'curp': curpController.text,
          'univ': isEstudio ? selectedUniversidad ?? '' : '',
        },
      );

      debugPrint("Respuesta cruda del servidor: ${response.body}");

      final data = json.decode(response.body);
      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Usuario registrado exitosamente")),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al registrar usuario")),
        );
      }
    } catch (e) {
      debugPrint("Error de red o JSON: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Respuesta del servidor no válida")),
      );
    }
  }

  String _formatFechaForDatabase(String fecha) {
    List<String> partes = fecha.split('/');
    if (partes.length == 3) {
      return "${partes[2]}-${partes[1]}-${partes[0]}";
    }
    return fecha;
  }

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      setState(() {
        fechaNacimiento =
            "${pickedDate.day.toString().padLeft(2, '0')}/"
            "${pickedDate.month.toString().padLeft(2, '0')}/"
            "${pickedDate.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Registro"),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: CircleAvatar(radius: 50, backgroundColor: Colors.grey),
            ),
            const SizedBox(height: 20),
            _buildLabel("Nombre completo"),
            _buildTextField("Nombre", controller: nombreController),
            _buildLabel("Correo electrónico"),
            _buildTextField("Correo", controller: correoController),
            _buildLabel("CURP"),
            _buildTextField("CURP", controller: curpController),
            _buildLabel("Contraseña"),
            _buildTextField(
              "Contraseña",
              controller: passwordController,
              obscureText: true,
            ),
            _buildLabel("Número de teléfono"),
            _buildTextField("Teléfono", controller: numeroController),

            _buildLabel("Fecha de nacimiento"),
            GestureDetector(
              onTap: _selectDate,
              child: AbsorbPointer(
                child: _buildTextField(fechaNacimiento, isEnabled: false),
              ),
            ),
            const SizedBox(height: 10),

            _buildLabel("Ubicación"),
            _buildTextField(ubicacion, isEnabled: false),

            _buildLabel("Género"),
            _buildGeneroDropdown(),

            const SizedBox(height: 15),
            _buildToggleSection("Estudio", Colors.pink, isEstudio, (value) {
              setState(() => isEstudio = value);
            }, isEstudio),
            const SizedBox(height: 10),
            _buildToggleSection("Trabajo", Colors.red, isTrabajo, (value) {
              setState(() => isTrabajo = value);
            }, false),

            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _guardarUsuario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  child: Text("Guardar", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextField(
    String hint, {
    bool obscureText = false,
    bool isEnabled = true,
    TextEditingController? controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        enabled: isEnabled,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isEnabled ? Colors.grey[300] : Colors.grey[200],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildGeneroDropdown() {
    List<String> generos = [
      'Masculino',
      'Femenino',
      'Otro',
      'Prefiero no decirlo',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[300],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
        value: genero,
        items:
            generos.map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            genero = newValue!;
          });
        },
      ),
    );
  }

  Widget _buildToggleSection(
    String label,
    Color color,
    bool value,
    Function(bool) onChanged,
    bool showDropdown,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
        if (showDropdown)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Selecciona tu universidad",
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              value: selectedUniversidad,
              items: const [
                DropdownMenuItem(value: 'UVG', child: Text('UVG')),
                DropdownMenuItem(value: 'UVM', child: Text('UVM')),
                DropdownMenuItem(value: 'UJAT', child: Text('UJAT')),
                DropdownMenuItem(value: 'ITVH', child: Text('ITVH')),
              ],
              onChanged: (value) {
                setState(() => selectedUniversidad = value);
              },
            ),
          ),
      ],
    );
  }
}
