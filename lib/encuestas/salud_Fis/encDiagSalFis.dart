import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EncuestaDiagnosticaSaludFisicaScreen extends StatefulWidget {
  final Function(double) onProgresoChange;

  EncuestaDiagnosticaSaludFisicaScreen({required this.onProgresoChange});

  @override
  _EncuestaDiagnosticaSaludFisicaScreen createState() =>
      _EncuestaDiagnosticaSaludFisicaScreen();
}

class _EncuestaDiagnosticaSaludFisicaScreen
    extends State<EncuestaDiagnosticaSaludFisicaScreen> {
  final Map<String, int> _respuestas = {};
  String idUsuario = '';

  final List<Map<String, dynamic>> _preguntas = [
    {
      "texto": "¿Realizas actividad física al menos 3 veces por semana?",
      "nivel": "Bajo",
    },
    {"texto": "¿Tienes una dieta balanceada?", "nivel": "Bajo"},
    {"texto": "¿Duermes al menos 7 horas cada noche?", "nivel": "Bajo"},
    {"texto": "¿Te realizas chequeos médicos regularmente?", "nivel": "Bajo"},
    {
      "texto": "¿Tienes dolores frecuentes en alguna parte del cuerpo?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te cuesta respirar al hacer esfuerzo físico moderado?",
      "nivel": "Moderado",
    },
    {"texto": "¿Fumas cigarrillos regularmente?", "nivel": "Alto"},
    {
      "texto": "¿Consumes alcohol más de 2 veces por semana?",
      "nivel": "Moderado",
    },
    {"texto": "¿Tomas medicamentos sin receta médica?", "nivel": "Alto"},
    {
      "texto": "¿Has tenido fiebre recurrente sin causa clara?",
      "nivel": "Moderado",
    },
    {"texto": "¿Has perdido o ganado mucho peso sin razón?", "nivel": "Alto"},
    {
      "texto": "¿Has sentido debilidad muscular o fatiga constante?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te han diagnosticado alguna enfermedad crónica?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Tienes antecedentes familiares de enfermedades graves?",
      "nivel": "Moderado",
    },
    {"texto": "¿Consumes comida ultraprocesada diariamente?", "nivel": "Alto"},
    {"texto": "¿Te han hospitalizado en el último año?", "nivel": "Crítico"},
    {
      "texto": "¿Tienes dificultad para conciliar el sueño?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Has tenido lesiones recientes que no han sanado bien?",
      "nivel": "Alto",
    },
    {"texto": "¿Tienes problemas digestivos frecuentes?", "nivel": "Moderado"},
    {
      "texto":
          "¿Te sientes físicamente agotado después de actividades simples?",
      "nivel": "Alto",
    },
    {"texto": "¿Tienes una rutina sedentaria?", "nivel": "Moderado"},
    {"texto": "¿Consumes bebidas azucaradas en exceso?", "nivel": "Moderado"},
    {"texto": "¿Te han detectado hipertensión arterial?", "nivel": "Crítico"},
    {
      "texto": "¿Te han detectado niveles altos de colesterol?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te han diagnosticado diabetes o prediabetes?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Has tenido episodios de pérdida de conciencia?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te han detectado algún tipo de cáncer?", "nivel": "Crítico"},
    {"texto": "¿Tienes alguna discapacidad física?", "nivel": "Moderado"},
    {"texto": "¿Tomas agua suficiente al día (más de 1.5 L)?", "nivel": "Bajo"},
    {"texto": "¿Has notado cambios en tu piel o lunares?", "nivel": "Moderado"},
    {"texto": "¿Sufres caídas o tropiezos con frecuencia?", "nivel": "Alto"},
    {
      "texto": "¿Tienes dolor al caminar o subir escaleras?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Tienes dificultad para mantener el equilibrio?",
      "nivel": "Alto",
    },
  ];

  int _preguntaActual = 0;
  String _nivelSalud = '';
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
      _progreso = prefs.getDouble('progreso_encuesta_fisica') ?? 0.0;
    });
    widget.onProgresoChange(_progreso);
  }

  Future<void> _guardarProgreso(double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('progreso_encuesta_fisica', progreso);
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
      _nivelSalud = _calcularNivelSalud();
      _enviarEvaluacion();
    }
  }

  String _calcularNivelSalud() {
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
          'id_usuario': idUsuario,
          'nivel_violencia': _nivelSalud,
          'tipo_contexto': 'Salud Fisica',
          'recomendaciones': 'Consultar con un profesional de salud.',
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
              Icon(Icons.health_and_safety, size: 60, color: Colors.green),
              SizedBox(height: 10),
              Text("Contexto: Salud Física", style: TextStyle(fontSize: 18)),
              SizedBox(height: 10),
              Text(
                "Nivel de riesgo: $_nivelSalud",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    var pregunta = _preguntas[_preguntaActual];

    return Scaffold(
      appBar: AppBar(title: Text("Encuesta Diagnóstica de Salud Física")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _progreso / 100,
              backgroundColor: Colors.grey[300],
              color: Colors.blue,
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
