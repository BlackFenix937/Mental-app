import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EncEstEmocScreen extends StatefulWidget {
  final Function(double) onProgresoChange;

  EncEstEmocScreen({required this.onProgresoChange});

  @override
  _EncuestaEstadoEmocionalScreenState createState() =>
      _EncuestaEstadoEmocionalScreenState();
}

class _EncuestaEstadoEmocionalScreenState extends State<EncEstEmocScreen> {
  final Map<String, int> _respuestas = {};
  String idUsuario = '';

  final List<Map<String, dynamic>> _preguntas = [
    {"texto": "¿Te has sentido feliz en los últimos días?", "nivel": "Bajo"},
    {
      "texto": "¿Te sientes motivado/a para hacer tus actividades diarias?",
      "nivel": "Bajo",
    },
    {
      "texto": "¿Te has sentido emocionalmente estable últimamente?",
      "nivel": "Moderado",
    },
    {"texto": "¿Te has sentido abrumado/a o estresado/a?", "nivel": "Moderado"},
    {
      "texto": "¿Sientes que tus emociones son difíciles de manejar?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te sientes tranquilo/a y en paz la mayoría del tiempo?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te has sentido irritable o frustrado/a frecuentemente?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te cuesta disfrutar de actividades que antes te gustaban?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te has sentido desinteresado/a o desconectado/a de los demás?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te has sentido sin esperanza sobre tu futuro?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Has tenido dificultades para controlar tu ansiedad o estrés?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te sientes triste o deprimido/a la mayor parte del tiempo?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te has sentido incapaz de afrontar los desafíos de la vida?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Has tenido pensamientos negativos recurrentes sobre ti mismo/a?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te has sentido solo/a o aislado/a?", "nivel": "Moderado"},
  ];

  int _preguntaActual = 0;
  String _nivelEstadoEmocional = '';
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
      _progreso = prefs.getDouble('progreso_encuesta_estado_emocional') ?? 0.0;
    });
    widget.onProgresoChange(_progreso);
  }

  Future<void> _guardarProgreso(double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('progreso_encuesta_estado_emocional', progreso);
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
      _nivelEstadoEmocional = _calcularNivelEstadoEmocional();
      _enviarEvaluacion();
    }
  }

  String _calcularNivelEstadoEmocional() {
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
          'nivel_estado_emocional': _nivelEstadoEmocional,
          'tipo_contexto': 'Estado Emocional',
          'recomendaciones':
              'Considera practicar técnicas de relajación, hablar con un profesional si es necesario.',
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
                "Contexto: Estado Emocional",
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 10),
              Text(
                "Nivel de estado emocional: $_nivelEstadoEmocional",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    var pregunta = _preguntas[_preguntaActual];

    return Scaffold(
      appBar: AppBar(title: Text("Encuesta de Estado Emocional")),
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
