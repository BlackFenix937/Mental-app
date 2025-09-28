import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerfilScreen extends StatefulWidget {
  @override
  _PerfilScreenState createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores para los campos de texto
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController =
      TextEditingController();

  // Variables para guardar los datos del usuario
  String? nombre;
  String? email;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Cargar los datos del usuario desde SharedPreferences
  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedNombre = prefs.getString('nombre');
    String? storedEmail = prefs.getString('email');

    setState(() {
      nombre = storedNombre;
      email = storedEmail;
      _nombreController.text = nombre ?? '';
      _emailController.text = email ?? '';
    });
  }

  // Guardar los nuevos datos del usuario en SharedPreferences
  Future<void> _saveUserData() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Guardar los nuevos valores
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('nombre', _nombreController.text);
      prefs.setString('email', _emailController.text);

      // Actualizar la variable para mostrar los nuevos datos
      setState(() {
        nombre = _nombreController.text;
        email = _emailController.text;
      });

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Datos actualizados')));
    }
  }

  // Cambiar la contraseña
  Future<void> _changePassword() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_newPasswordController.text == _confirmNewPasswordController.text) {
        // Aquí se debería agregar la lógica para cambiar la contraseña (por ejemplo, hacer una llamada a la API)

        // Para fines de demostración, guardamos la nueva contraseña en SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString(
          'password',
          _newPasswordController.text,
        ); // Aquí debes guardar la nueva contraseña en el backend

        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Contraseña actualizada')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Las contraseñas no coinciden')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editar Perfil'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Campo de nombre
              TextFormField(
                controller: _nombreController,
                decoration: InputDecoration(
                  hintText: 'Nombre',
                  labelText: 'Nombre',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu nombre';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Campo de email
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  hintText: 'Correo electrónico',
                  labelText: 'Correo electrónico',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu correo electrónico';
                  }
                  // Validación de formato de correo
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                    return 'Por favor ingresa un correo válido';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Campo de contraseña actual
              TextFormField(
                controller: _currentPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Contraseña actual',
                  labelText: 'Contraseña actual',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu contraseña actual';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Campo de nueva contraseña
              TextFormField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Nueva contraseña',
                  labelText: 'Nueva contraseña',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa una nueva contraseña';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Campo para confirmar nueva contraseña
              TextFormField(
                controller: _confirmNewPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Confirmar nueva contraseña',
                  labelText: 'Confirmar nueva contraseña',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor confirma tu nueva contraseña';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24),

              // Botón para guardar los cambios
              ElevatedButton(
                onPressed: _saveUserData,
                child: Text('Guardar datos'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white, // Color del texto
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Botón para cambiar la contraseña
              ElevatedButton(
                onPressed: _changePassword,
                child: Text('Cambiar contraseña'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white, // Color del texto
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
