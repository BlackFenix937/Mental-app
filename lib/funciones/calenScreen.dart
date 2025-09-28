import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'qrScreen.dart';
import 'citaScreen.dart';
import 'HomeScreen.dart';
import 'package:mentaliza_tec/login/EmergencyScreen.dart';

class CalendarioScreen extends StatefulWidget {
  @override
  _CalendarioScreenState createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<dynamic>> _events = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _fetchCitas();
  }

  Future<void> _fetchCitas() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');

      if (userId == null) {
        setState(() {
          _error = "No se encontró el ID del usuario.";
          _isLoading = false;
        });
        return;
      }

      final url = Uri.parse(
        'http://10.18.204.149/api/cone/citas.php?id_usuario=$userId',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> citasJson = json.decode(response.body);
        Map<DateTime, List<dynamic>> eventos = {};

        for (var cita in citasJson) {
          DateTime fechaCita = DateTime.parse(cita['fecha_cita']);
          DateTime fechaSoloDia = DateTime(
            fechaCita.year,
            fechaCita.month,
            fechaCita.day,
          );

          eventos[fechaSoloDia] ??= [];
          eventos[fechaSoloDia]!.add(cita);
        }

        setState(() {
          _events = eventos;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "Error al cargar citas: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Error: $e";
        _isLoading = false;
      });
    }
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Calendario de Citas')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text('Calendario de Citas')),
        body: Center(child: Text(_error!)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.settings, color: Colors.green, size: 30),
                  onPressed: () {},
                ),
                Text(
                  'Calendario de Citas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(
                    Icons.account_circle,
                    color: Colors.blue,
                    size: 30,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TableCalendar(
                firstDay: DateTime.utc(2023, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final dateKey = DateTime(day.year, day.month, day.day);
                    final hasEvent = _events.containsKey(dateKey);
                    return Container(
                      margin: const EdgeInsets.all(6.0),
                      decoration: BoxDecoration(
                        color: hasEvent ? Colors.red : Colors.green,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                  todayBuilder: (context, day, focusedDay) {
                    final dateKey = DateTime(day.year, day.month, day.day);
                    final hasEvent = _events.containsKey(dateKey);
                    return Container(
                      margin: const EdgeInsets.all(6.0),
                      decoration: BoxDecoration(
                        color: hasEvent ? Colors.redAccent : Colors.greenAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.blue, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                  selectedBuilder: (context, day, focusedDay) {
                    return Container(
                      margin: const EdgeInsets.all(6.0),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
                calendarStyle: CalendarStyle(
                  defaultTextStyle: TextStyle(color: Colors.white),
                  todayTextStyle: TextStyle(color: Colors.white),
                  selectedTextStyle: TextStyle(color: Colors.white),
                  outsideDaysVisible: false,
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          if (_selectedDay != null)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  children:
                      _getEventsForDay(_selectedDay!).map((cita) {
                        DateTime fechaHora = DateTime.parse(cita['fecha_cita']);
                        String hora =
                            "${fechaHora.hour.toString().padLeft(2, '0')}:${fechaHora.minute.toString().padLeft(2, '0')}";
                        return ListTile(
                          leading: Icon(Icons.event),
                          title: Text("Paciente: ${cita['nombre']}"),
                          subtitle: Text(
                            "Hora: $hora - Modalidad: ${cita['modalidad']}",
                          ),
                        );
                      }).toList(),
                ),
              ),
            ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildColorIndicator(Colors.green, "Fecha Disponible"),
                SizedBox(width: 20),
                _buildColorIndicator(Colors.red, "Fecha con Cita"),
              ],
            ),
          ),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _navIcon(Icons.calendar_today, 'Calendario', Colors.blue, () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => CalendarioScreen()),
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
                    MaterialPageRoute(builder: (context) => EscaneoQRScreen()),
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
    );
  }

  Widget _buildColorIndicator(Color color, String text) {
    return Row(
      children: [
        Container(width: 20, height: 20, color: color),
        SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _navIcon(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Column(
      children: [
        IconButton(icon: Icon(icon, color: color, size: 30), onPressed: onTap),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
