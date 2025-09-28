import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // Importar SharedPreferences

class EncuestaDiagnosticaParejaScreen extends StatefulWidget {
  final Function(double) onProgresoChange;

  // Constructor para pasar la función que actualiza el progreso
  EncuestaDiagnosticaParejaScreen({required this.onProgresoChange});

  @override
  _EncuestaDiagnosticaParejaScreen createState() =>
      _EncuestaDiagnosticaParejaScreen();
}

class _EncuestaDiagnosticaParejaScreen
    extends State<EncuestaDiagnosticaParejaScreen> {
  final Map<String, int> _respuestas = {};
  String idUsuario = ''; // Variable para almacenar el ID del usuario dinámico

  final List<Map<String, dynamic>> _preguntas = [
    {"texto": "¿Te ignora o te deja de hablar como castigo?", "nivel": "Bajo"},
    {"texto": "¿Te cela sin razón?", "nivel": "Bajo"},
    {
      "texto": "¿Te ridiculiza o se burla de ti frente a otros?",
      "nivel": "Moderado",
    },
    {"texto": "¿Controla tu forma de vestir o actuar?", "nivel": "Moderado"},
    {
      "texto": "¿Te revisa el celular o tus redes sociales?",
      "nivel": "Moderado",
    },
    {"texto": "¿Te empuja, jala o golpea?", "nivel": "Alto"},
    {"texto": "¿Te obliga a tener relaciones sexuales?", "nivel": "Crítico"},
    {
      "texto": "¿Te ha amenazado de muerte o con hacerte daño?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te ha dicho que sin él/ella no vales nada?",
      "nivel": "Moderado",
    },
    {"texto": "¿Ha destruido objetos importantes para ti?", "nivel": "Alto"},
    {"texto": "¿Te ha encerrado o impedido salir?", "nivel": "Alto"},
    {
      "texto": "¿Te chantajea con hacerte daño si lo/a dejas?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te controla económicamente?", "nivel": "Moderado"},
    {"texto": "¿Te amenaza con quitarte a tus hijos?", "nivel": "Crítico"},
    {"texto": "¿Te impide salir con amigos o familiares?", "nivel": "Alto"},
    {"texto": "¿Te obliga a mentir o a esconder cosas?", "nivel": "Moderado"},
    {"texto": "¿Te hace sentir inferior o que no eres capaz?", "nivel": "Bajo"},
    {"texto": "¿Te ha golpeado alguna vez?", "nivel": "Alto"},
    {
      "texto": "¿Te ha controlado tus decisiones importantes?",
      "nivel": "Moderado",
    },
    {"texto": "¿Te grita o insulta frecuentemente?", "nivel": "Moderado"},
    {
      "texto": "¿Te ha amenazado con hacerle daño a tu familia?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te ha causado daño físico alguna vez?", "nivel": "Alto"},
    {"texto": "¿Te ha intentado hacer daño con un objeto?", "nivel": "Crítico"},
    {"texto": "¿Te hace sentir miedo constantemente?", "nivel": "Crítico"},
  ];

  int _preguntaActual = 0;
  String _nivelViolencia = '';
  String _frecuencia = 'Nunca';
  double _progreso = 0.0; // Variable para el progreso de la encuesta

  @override
  void initState() {
    super.initState();
    _obtenerIdUsuario(); // Llamar a la función para obtener el id del usuario
    _cargarProgreso(); // Cargar el progreso si ya está guardado
  }

  // Obtener el id del usuario desde SharedPreferences
  Future<void> _obtenerIdUsuario() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      idUsuario =
          prefs.getString('user_id') ?? ''; // Recuperar el id del usuario
    });
  }

  // Cargar el progreso guardado
  Future<void> _cargarProgreso() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _progreso = prefs.getDouble('progreso_encuesta') ?? 0.0;
    });
    widget.onProgresoChange(_progreso); // Pasamos el progreso al callback
  }

  // Guardar el progreso de la encuesta
  Future<void> _guardarProgreso(double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('progreso_encuesta', progreso); // Guardar el progreso
    widget.onProgresoChange(progreso); // Pasamos el progreso al callback
  }

  void _guardarRespuesta(int valor) {
    final nivel = _preguntas[_preguntaActual]["nivel"];
    _respuestas[nivel] = (_respuestas[nivel] ?? 0) + valor;

    setState(() {
      _preguntaActual++;
      _progreso = (_preguntaActual / _preguntas.length) * 100;
    });

    _guardarProgreso(_progreso); // Guardar el progreso actualizado

    if (_preguntaActual >= _preguntas.length) {
      _nivelViolencia = _calcularNivelViolencia();
      _enviarEvaluacion();
    }
  }

  String _calcularNivelViolencia() {
    if ((_respuestas["Crítico"] ?? 0) > 4) return "Crítico";
    if ((_respuestas["Alto"] ?? 0) > 4) return "Alto";
    if ((_respuestas["Moderado"] ?? 0) > 4) return "Moderado";
    return "Bajo";
  }

  Future<void> _enviarEvaluacion() async {
    final url = Uri.parse(
      'http://10.18.204.149/api/cone/guardar_evaluacion.php',
    );

    try {
      final response = await http.post(
        url,
        body: {
          'id_usuario': idUsuario, // Usar el ID obtenido dinámicamente
          'nivel_violencia': _nivelViolencia,
          'tipo_contexto':
              'Pareja', // Enviar el tipo_contexto de manera estática
          'recomendaciones': 'Buscar ayuda profesional y redes de apoyo.',
          'respuestas':
              _respuestas.toString(), // Las respuestas se envían como cadena
        },
      );

      print('Respuesta del servidor: ${response.body}');
    } catch (e) {
      print('Error al conectar con el servidor: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_preguntaActual >= _preguntas.length) {
      return Scaffold(
        appBar: AppBar(title: Text("Resultado")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, size: 60, color: Colors.red),
              SizedBox(height: 10),
              Text("Contexto: Pareja", style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              Text(
                "Nivel de violencia: $_nivelViolencia",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    var pregunta = _preguntas[_preguntaActual];

    return Scaffold(
      appBar: AppBar(title: Text("Encuesta Diagnóstica de Pareja")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _progreso / 100,
              backgroundColor: Colors.grey[300],
              color: Colors.deepPurple,
            ),
            SizedBox(height: 20),
            Text(
              "Pregunta ${_preguntaActual + 1} de ${_preguntas.length}",
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            Text(
              pregunta["texto"],
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 40),
            Text(
              "¿Con qué frecuencia ocurre esto?",
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 10),
            DropdownButton<String>(
              value: _frecuencia,
              onChanged: (String? newValue) {
                setState(() {
                  _frecuencia = newValue!;
                });
              },
              items:
                  <String>[
                    'Nunca',
                    'A veces',
                    'Frecuentemente',
                    'Siempre',
                  ].map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                // Calculamos un valor según la frecuencia seleccionada
                int valor =
                    _frecuencia == 'Nunca'
                        ? 0
                        : _frecuencia == 'A veces'
                        ? 1
                        : _frecuencia == 'Frecuentemente'
                        ? 2
                        : 3;
                _guardarRespuesta(valor);
              },
              icon: Icon(Icons.check),
              label: Text("Sí"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
            ElevatedButton.icon(
              onPressed: () {
                // Calculamos un valor según la frecuencia seleccionada
                int valor =
                    _frecuencia == 'Nunca'
                        ? 0
                        : _frecuencia == 'A veces'
                        ? 1
                        : _frecuencia == 'Frecuentemente'
                        ? 2
                        : 3;
                _guardarRespuesta(valor);
              },
              icon: Icon(Icons.close),
              label: Text("No"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
