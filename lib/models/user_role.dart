enum UserRole {
  administrador,
  presidente,
  socio,
}

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? partnerId; // Para socios

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.partnerId,
  });

  bool get isAdministrador => role == UserRole.administrador;
  bool get isPresidente => role == UserRole.presidente;
  bool get isSocio => role == UserRole.socio;

  String get roleDisplayName {
    switch (role) {
      case UserRole.administrador:
        return 'Administrador';
      case UserRole.presidente:
        return 'Presidente';
      case UserRole.socio:
        return 'Socio';
    }
  }
}

// Usuarios de prueba para el prototipo
class MockUsers {
  static final List<User> users = [
    User(
      id: '1',
      name: 'María González',
      email: 'admin@floricoop.com',
      role: UserRole.administrador,
    ),
    User(
      id: '2',
      name: 'Carlos Rodríguez',
      email: 'presidente@floricoop.com',
      role: UserRole.presidente,
    ),
    User(
      id: '3',
      name: 'Ana Martínez',
      email: 'socio1@floricoop.com',
      role: UserRole.socio,
      partnerId: 'SOC001',
    ),
    User(
      id: '4',
      name: 'Luis Pérez',
      email: 'socio2@floricoop.com',
      role: UserRole.socio,
      partnerId: 'SOC002',
    ),
  ];

  static User? authenticate(String email, String password) {
    // Simulación de autenticación
    if (password == 'floricoop2024') {
      return users.firstWhere(
        (user) => user.email == email,
        orElse: () => throw Exception('Usuario no encontrado'),
      );
    }
    return null;
  }
}
