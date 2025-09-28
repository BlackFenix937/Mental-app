import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EncuestaViolenciaFisicaScreen extends StatefulWidget {
  final Function(double) onProgresoChange;

  EncuestaViolenciaFisicaScreen({required this.onProgresoChange});

  @override
  _EncuestaViolenciaFisicaScreenState createState() =>
      _EncuestaViolenciaFisicaScreenState();
}

class _EncuestaViolenciaFisicaScreenState
    extends State<EncuestaViolenciaFisicaScreen> {
  final Map<String, int> _respuestas = {};
  String idUsuario = '';

  final List<Map<String, dynamic>> _preguntas = [
    {"texto": "¿Te ha empujado durante una discusión?", "nivel": "Bajo"},
    {"texto": "¿Te ha agarrado del brazo con fuerza?", "nivel": "Bajo"},
    {"texto": "¿Te ha jalado el cabello alguna vez?", "nivel": "Moderado"},
    {"texto": "¿Te ha golpeado con la mano abierta?", "nivel": "Moderado"},
    {"texto": "¿Te ha abofeteado?", "nivel": "Moderado"},
    {
      "texto": "¿Te ha lanzado objetos con intención de herirte?",
      "nivel": "Alto",
    },
    {"texto": "¿Te ha empujado contra una pared o mueble?", "nivel": "Alto"},
    {"texto": "¿Te ha pateado en alguna parte del cuerpo?", "nivel": "Alto"},
    {
      "texto": "¿Te ha sujetado del cuello o intentado asfixiarte?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te ha golpeado con puño cerrado?", "nivel": "Crítico"},
    {
      "texto": "¿Te ha causado moretones o heridas visibles?",
      "nivel": "Moderado",
    },
    {"texto": "¿Te ha tirado al suelo intencionalmente?", "nivel": "Alto"},
    {
      "texto": "¿Te ha encerrado en un cuarto para que no escapes?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te ha impedido físicamente salir de un lugar?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Ha usado la fuerza para que hagas algo en contra de tu voluntad?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te ha causado dolor físico con el pretexto de una 'broma'?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Ha destruido tus pertenencias como forma de agresión física indirecta?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Ha usado objetos (cinturón, palos, cables) para golpearte?",
      "nivel": "Crítico",
    },
    {"texto": "¿Ha amenazado con usar armas contra ti?", "nivel": "Crítico"},
    {
      "texto": "¿Te ha hecho daño mientras sostenías a tus hijos?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Has tenido que recibir atención médica por sus agresiones?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Ha intentado hacerte tropezar o caer a propósito?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te ha dañado con sustancias (como agua caliente, químicos)?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te ha sacado de casa a la fuerza?", "nivel": "Alto"},
    {
      "texto": "¿Te ha retenido para que no vayas al médico?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Ha ejercido fuerza física cuando intentas defenderte verbalmente?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Has sentido temor de ser golpeado/a durante una discusión?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te ha mordido intencionalmente durante una pelea?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te ha arrojado agua, comida o líquidos calientes?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te ha empujado por las escaleras o intentado hacerlo?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te ha mantenido inmovilizado físicamente por la fuerza?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Ha usado su cuerpo como barrera para impedirte el paso?",
      "nivel": "Bajo",
    },
    {
      "texto":
          "¿Te ha hecho sentir que tu cuerpo no te pertenece durante una agresión?",
      "nivel": "Crítico",
    },
  ];

  int _preguntaActual = 0;
  String _nivelViolencia = '';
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
      _progreso = prefs.getDouble('progreso_encuesta_violencia_fisica') ?? 0.0;
    });
    widget.onProgresoChange(_progreso);
  }

  Future<void> _guardarProgreso(double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('progreso_encuesta_violencia_fisica', progreso);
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
          'id_usuario': idUsuario,
          'nivel_violencia': _nivelViolencia,
          'tipo_contexto': 'Violencia Fisica',
          'recomendaciones':
              'Buscar ayuda profesional y protección inmediata si es necesario.',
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
                "Contexto: Violencia Fisica",
                style: TextStyle(fontSize: 18),
              ),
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
      appBar: AppBar(title: Text("Encuesta de Violencia Física")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _progreso / 100,
              backgroundColor: Colors.grey[300],
              color: Colors.redAccent,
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
