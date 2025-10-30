import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'models/user_role.dart';
import 'services/api_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoggingIn = false;
  bool _obscurePassword = true;

  Future<User?> _authenticateUser(String email, String password) async {
    try {
      // Intentar autenticación con API
      final userData = await ApiService.login(email, password);
      
      return User(
        id: userData['user']['id'].toString(),
        name: userData['user']['nombre'],
        email: userData['user']['email'],
        role: UserRole.values.firstWhere(
          (role) => role.toString().split('.').last == userData['user']['rol'],
          orElse: () => UserRole.socio,
        ),
        partnerId: userData['user']['socio_id']?.toString(),
      );
    } catch (e) {
      print('Error en autenticación con API: $e');
      return null;
    }
  }

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showErrorSnackBar("Email y contraseña son obligatorios");
      return;
    }

    setState(() {
      _isLoggingIn = true;
    });

    User? user = await _authenticateUser(email, password);

    setState(() {
      _isLoggingIn = false;
    });

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(currentUser: user)),
      );
    } else {
      _showErrorSnackBar("Usuario o contraseña incorrectos");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E7D32),
              Color(0xFF4CAF50),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo y título
                      Image.asset(
                        'assets/images/floricoop.jpeg',
                        width: 96,
                        height: 96,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "FLORICOOP",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      Text(
                        "Sistema de Gestión Cooperativa",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 32),
                      
                      // Campo de email
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.email),
                          hintText: "usuario@floricoop.com",
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 16),
                      
                      // Campo de contraseña
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: "Contraseña",
                          prefixIcon: Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        obscureText: _obscurePassword,
                      ),
                      SizedBox(height: 24),
                      
                      // Botón de login
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: _isLoggingIn
                            ? Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: _login,
                                child: Text(
                                  "Ingresar",
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                      ),
                      SizedBox(height: 16),
                      
                      // Información de usuarios de prueba
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Usuarios de prueba:",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "• admin@floricoop.com (Administrador)\n• presidente@floricoop.com (Presidente)\n• socio1@floricoop.com (Socio)\n• socio2@floricoop.com (Socio)",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[700],
                              ),
                            ),
                            Text(
                              "Contraseña: floricoop2024",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
