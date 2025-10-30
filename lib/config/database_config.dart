class DatabaseConfig {
  // Configuración de conexión a MySQL
  static const String host = 'localhost';
  static const int port = 3306;
  static const String database = 'floricoop_db';
  static const String username = 'floricoop_user';
  static const String password = 'floricoop2024';
  
  // Configuración de conexión para diferentes entornos
  static const Map<String, Map<String, dynamic>> environments = {
    'development': {
      'host': 'localhost',
      'port': 3306,
      'database': 'floricoop_db',
      'username': 'floricoop_user',
      'password': 'floricoop2024',
    },
    'production': {
      'host': 'your-production-host.com',
      'port': 3306,
      'database': 'floricoop_prod',
      'username': 'floricoop_prod_user',
      'password': 'your-secure-password',
    },
  };
  
  // Obtener configuración según el entorno
  static Map<String, dynamic> getConfig([String environment = 'development']) {
    return environments[environment] ?? environments['development']!;
  }
  
  // String de conexión
  static String get connectionString => 
      'mysql://$username:$password@$host:$port/$database';
  
  // Configuración de pool de conexiones
  static const int maxConnections = 10;
  static const int minConnections = 2;
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration idleTimeout = Duration(minutes: 5);
  
  // Configuración de reintentos
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Configuración de logging
  static const bool enableQueryLogging = true;
  static const bool enableConnectionLogging = true;
}
