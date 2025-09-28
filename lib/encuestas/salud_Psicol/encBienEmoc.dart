import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EncuesBieEmocScreen extends StatefulWidget {
  final Function(double) onProgresoChange;

  EncuesBieEmocScreen({required this.onProgresoChange});

  @override
  _EncuestaBienestarEmocionalScreenState createState() =>
      _EncuestaBienestarEmocionalScreenState();
}

class _EncuestaBienestarEmocionalScreenState
    extends State<EncuesBieEmocScreen> {
  final Map<String, int> _respuestas = {};
  String idUsuario = '';

  final List<Map<String, dynamic>> _preguntas = [
    {
      "texto": "¿Te has sentido triste o deprimido en las últimas semanas?",
      "nivel": "Bajo",
    },
    {
      "texto":
          "¿Tienes dificultades para concentrarte en tus actividades diarias?",
      "nivel": "Bajo",
    },
    {"texto": "¿Te sientes agotado/a o sin energía?", "nivel": "Moderado"},
    {
      "texto": "¿Te has sentido ansioso/a o nervioso/a de manera constante?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Te cuesta dormir o te despiertas frecuentemente durante la noche?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te sientes constantemente irritable o frustrado/a?",
      "nivel": "Alto",
    },
    {"texto": "¿Te sientes desesperanzado/a sobre el futuro?", "nivel": "Alto"},
    {
      "texto": "¿Sientes que no tienes control sobre tus emociones?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Has tenido pensamientos suicidas o autolesivos?",
      "nivel": "Crítico",
    },
    {
      "texto":
          "¿Te sientes desconectado/a o distante de las personas cercanas a ti?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Te cuesta encontrar placer en las actividades que antes disfrutabas?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Has perdido el interés en tu bienestar físico o emocional?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te sientes sobrecargado/a por las responsabilidades diarias?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Has tenido dificultades para controlar tus emociones o comportamientos?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Sientes que no puedes manejar el estrés de tu vida diaria?",
      "nivel": "Alto",
    },
  ];

  int _preguntaActual = 0;
  String _nivelBienestar = '';
  String _frecuencia = 'Nunca';
  double _progreso = 0.0;

  @override
  void initState() {
    super.initState();
    _obtenerIdUsuario();
    _cargarProgreso();
  }

  Future<void> _obtenerIdUsuario() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      idUsuario = prefs.getString('user_id') ?? '';
    });
  }

  Future<void> _cargarProgreso() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _progreso =
          prefs.getDouble('progreso_encuesta_bienestar_emocional') ?? 0.0;
    });
    widget.onProgresoChange(_progreso);
  }

  Future<void> _guardarProgreso(double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('progreso_encuesta_bienestar_emocional', progreso);
    widget.onProgresoChange(progreso);
  }

  void _guardarRespuesta(int valor) {
    final nivel = _preguntas[_preguntaActual]["nivel"];
    _respuestas[nivel] = (_respuestas[nivel] ?? 0) + valor;

    setState(() {
      _preguntaActual++;
      _progreso = (_preguntaActual / _preguntas.length) * 100;
    });

    _guardarProgreso(_progreso);

    if (_preguntaActual >= _preguntas.length) {
      _nivelBienestar = _calcularNivelBienestar();
      _enviarEvaluacion();
    }
  }

  String _calcularNivelBienestar() {
    if ((_respuestas["Crítico"] ?? 0) > 2) return "Crítico";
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
          'id_usuario': idUsuario,
          'nivel_bienestar': _nivelBienestar,
          'tipo_contexto': 'Bienestar Emocional',
          'recomendaciones':
              'Buscar ayuda profesional si es necesario. Considera realizar actividades de autocuidado.',
          'respuestas': _respuestas.toString(),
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
              Icon(Icons.report_gmailerrorred, size: 60, color: Colors.red),
              SizedBox(height: 10),
              Text(
                "Contexto: Bienestar Emocional",
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 10),
              Text(
                "Nivel de bienestar: $_nivelBienestar",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    var pregunta = _preguntas[_preguntaActual];

    return Scaffold(
      appBar: AppBar(title: Text("Encuesta de Bienestar Emocional")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _progreso / 100,
              backgroundColor: Colors.grey[300],
              color: Colors.blueAccent,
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
