import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EncuestaViolenciaGeneroScreen extends StatefulWidget {
  final Function(double) onProgresoChange;

  EncuestaViolenciaGeneroScreen({required this.onProgresoChange});

  @override
  _EncuestaViolenciaGeneroScreenState createState() =>
      _EncuestaViolenciaGeneroScreenState();
}

class _EncuestaViolenciaGeneroScreenState
    extends State<EncuestaViolenciaGeneroScreen> {
  final Map<String, int> _respuestas = {};
  String idUsuario = ''; // ID dinámico que se obtendrá de SharedPreferences
  double _porcentaje = 0.0;

  final List<Map<String, dynamic>> _preguntas = [
    {
      "texto": "¿Tu pareja te ha amenazado con hacerte daño?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te ha controlado tu forma de vestir?", "nivel": "Moderado"},
    {"texto": "¿Te ha agredido físicamente alguna vez?", "nivel": "Crítico"},
    {"texto": "¿Te ha humillado en público?", "nivel": "Moderado"},
    {
      "texto": "¿Te ha obligado a tener relaciones sexuales?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te revisa las redes sociales o el teléfono?",
      "nivel": "Moderado",
    },
    {"texto": "¿Te ha chantajeado emocionalmente?", "nivel": "Alto"},
    {
      "texto": "¿Te ha impedido salir con tus amigos o familia?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te ha dicho que eres incapaz de hacer las cosas sin él/ella?",
      "nivel": "Moderado",
    },
    {"texto": "¿Te ha amenazado con quitarte a tus hijos?", "nivel": "Crítico"},
    {"texto": "¿Te ha golpeado alguna vez?", "nivel": "Alto"},
    {
      "texto":
          "¿Tu pareja te obliga a tomar decisiones en contra de tu voluntad?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Tu pareja intenta aislarte de tus familiares y amigos?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Tu pareja te dice que sin él/ella no vales nada?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te ha echado de la casa o intentado hacerlo?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te ha amenazado con quitarte la custodia de tus hijos?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te critica constantemente por tu apariencia?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te ha obligado a mentir o esconder tus acciones?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te ha impedido tomar decisiones importantes para tu vida?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te ha presionado para que dejes tu trabajo o estudios?",
      "nivel": "Moderado",
    },
    {
      "texto": "¿Te ha golpeado alguna vez en la cabeza o en el rostro?",
      "nivel": "Crítico",
    },
    {"texto": "¿Ha destruido tus pertenencias personales?", "nivel": "Alto"},
    {
      "texto":
          "¿Te controla el dinero o te hace sentir dependiente económicamente?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Te ha llamado por nombres o palabras humillantes en frente de otras personas?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te ha amenazado con hacerte daño si lo dejas?",
      "nivel": "Crítico",
    },
    {
      "texto":
          "¿Te ha insultado constantemente o te ha ridiculizado frente a otros?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te ha impedido que busques ayuda o consejo de otros?",
      "nivel": "Alto",
    },
    {
      "texto": "¿Te hace sentir que no tienes control sobre tu vida?",
      "nivel": "Crítico",
    },
    {
      "texto":
          "¿Te ha amenazado con tomar represalias contra tu familia o amigos?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Ha mostrado celos excesivos o control sobre tu vida personal?",
      "nivel": "Moderado",
    },
    {
      "texto":
          "¿Te ha causado lesiones físicas o emocionales por sus acciones?",
      "nivel": "Crítico",
    },
    {
      "texto": "¿Te ha echado de tu propia casa en situaciones de conflicto?",
      "nivel": "Crítico",
    },
    {"texto": "¿Te grita, insulta o humilla constantemente?", "nivel": "Alto"},
  ];

  int _preguntaActual = 0;
  String _nivelViolencia = '';
  String _frecuencia = 'Nunca';

  @override
  void initState() {
    super.initState();
    _obtenerIdUsuario();
    _cargarProgreso(); // Cargar progreso al iniciar
  }

  // Función para obtener el id del usuario desde SharedPreferences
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
      _porcentaje = prefs.getDouble('progreso_encuesta') ?? 0.0;
    });
    widget.onProgresoChange(
      _porcentaje,
    ); // Llamamos al callback para actualizar el progreso en la pantalla principal
  }

  // Guardar el progreso de la encuesta
  Future<void> _guardarProgreso(double progreso) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(
      'progreso_encuesta',
      progreso,
    ); // Guardamos el progreso
    widget.onProgresoChange(
      progreso,
    ); // Actualizamos el progreso en el callback
  }

  void _guardarRespuesta(int valor) {
    final nivel = _preguntas[_preguntaActual]["nivel"];
    _respuestas[nivel] = (_respuestas[nivel] ?? 0) + valor;

    setState(() {
      _preguntaActual++;
      _porcentaje =
          (_preguntaActual / _preguntas.length) *
          100; // Actualizamos el progreso
    });

    _guardarProgreso(_porcentaje); // Guardamos el progreso actualizado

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
    if (idUsuario.isEmpty) {
      print('ID de usuario no disponible');
      return; // Si no se ha obtenido el idUsuario, no enviamos la evaluación.
    }

    final url = Uri.parse(
      'http://10.18.204.149/api/cone/guardar_evaluacion.php',
    );

    try {
      final response = await http.post(
        url,
        body: {
          'id_usuario': idUsuario, // Usamos el ID obtenido dinámicamente
          'tipo_contexto':
              'Violencia de Género', // Agregamos el tipo de contexto "Violencia de Género"
          'nivel_violencia': _nivelViolencia,
          'recomendaciones': 'Buscar ayuda profesional y redes de apoyo.',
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
              Text(
                "Contexto: Violencia de Genero",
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
      appBar: AppBar(title: Text("Encuesta Violencia de Género")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _porcentaje / 100,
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
