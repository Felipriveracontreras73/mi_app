import 'dart:async';
import 'package:mysql1/mysql1.dart';
import '../config/database_config.dart';

class DatabaseService {
  static DatabaseService? _instance;
  MySqlConnection? _connection;
  
  DatabaseService._();
  
  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }
  
  Future<MySqlConnection> get connection async {
    if (_connection == null) {
      await connect();
    }
    return _connection!;
  }
  
  Future<void> connect() async {
    try {
      final settings = ConnectionSettings(
        host: DatabaseConfig.host,
        port: DatabaseConfig.port,
        user: DatabaseConfig.username,
        password: DatabaseConfig.password,
        db: DatabaseConfig.database,
      );
      
      _connection = await MySqlConnection.connect(settings);
      print('✅ Conexión a MySQL establecida');
    } catch (e) {
      print('❌ Error al conectar con MySQL: $e');
      rethrow;
    }
  }
  
  Future<void> disconnect() async {
    await _connection?.close();
    _connection = null;
    print('🔌 Conexión a MySQL cerrada');
  }
  
  // Método genérico para ejecutar consultas
  Future<Results> query(String sql, [List<dynamic>? values]) async {
    try {
      final conn = await connection;
      return await conn.query(sql, values);
    } catch (e) {
      print('❌ Error en consulta SQL: $e');
      print('SQL: $sql');
      print('Valores: $values');
      rethrow;
    }
  }
  
  // Método para transacciones
  Future<T> transaction<T>(Future<T> Function(MySqlConnection conn) action) async {
    final conn = await connection;
    await conn.query('START TRANSACTION');
    try {
      final result = await action(conn);
      await conn.query('COMMIT');
      return result;
    } catch (e) {
      await conn.query('ROLLBACK');
      rethrow;
    }
  }
  
  // Verificar conexión
  Future<bool> isConnected() async {
    try {
      final conn = await connection;
      await conn.query('SELECT 1');
      return true;
    } catch (e) {
      return false;
    }
  }
  
  // Métodos específicos para FLORICOOP
  
  // =====================================================
  // GESTIÓN DE USUARIOS
  // =====================================================
  
  Future<Map<String, dynamic>?> authenticateUser(String email, String password) async {
    try {
      final results = await query(
        'SELECT id, nombre, email, rol, socio_id, activo FROM usuarios WHERE email = ? AND activo = TRUE',
        [email]
      );
      
      if (results.isNotEmpty) {
        final row = results.first;
        // En producción, aquí verificarías el hash de la contraseña
        // Por ahora, usamos una validación simple
        if (password == 'floricoop2024') {
          return {
            'id': row['id'],
            'nombre': row['nombre'],
            'email': row['email'],
            'rol': row['rol'],
            'socio_id': row['socio_id'],
            'activo': row['activo'] == 1,
          };
        }
      }
      return null;
    } catch (e) {
      print('Error en autenticación: $e');
      return null;
    }
  }
  
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final results = await query(
        'SELECT u.*, s.nombre as socio_nombre, s.apellido as socio_apellido '
        'FROM usuarios u LEFT JOIN socios s ON u.socio_id = s.id '
        'ORDER BY u.nombre'
      );
      
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener usuarios: $e');
      return [];
    }
  }
  
  // =====================================================
  // GESTIÓN DE COSECHAS
  // =====================================================
  
  Future<List<Map<String, dynamic>>> getHarvests({String? socioId, DateTime? startDate, DateTime? endDate}) async {
    try {
      String sql = '''
        SELECT c.*, s.nombre as socio_nombre, s.apellido as socio_apellido,
               tc.nombre as tipo_cultivo, cat.nombre as categoria
        FROM cosechas c
        JOIN socios s ON c.socio_id = s.id
        JOIN tipos_cultivo tc ON c.tipo_cultivo_id = tc.id
        JOIN categorias_cosecha cat ON c.categoria_id = cat.id
        WHERE 1=1
      ''';
      
      List<dynamic> params = [];
      
      if (socioId != null) {
        sql += ' AND c.socio_id = ?';
        params.add(socioId);
      }
      
      if (startDate != null) {
        sql += ' AND c.fecha_cosecha >= ?';
        params.add(startDate);
      }
      
      if (endDate != null) {
        sql += ' AND c.fecha_cosecha <= ?';
        params.add(endDate);
      }
      
      sql += ' ORDER BY c.fecha_cosecha DESC';
      
      final results = await query(sql, params);
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener cosechas: $e');
      return [];
    }
  }
  
  Future<int> addHarvest(Map<String, dynamic> harvestData) async {
    try {
      final result = await query(
        '''INSERT INTO cosechas (socio_id, tipo_cultivo_id, categoria_id, cantidad, unidad, 
           fecha_cosecha, dia_semana, calidad, observaciones) 
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)''',
        [
          harvestData['socio_id'],
          harvestData['tipo_cultivo_id'],
          harvestData['categoria_id'],
          harvestData['cantidad'],
          harvestData['unidad'] ?? 'kg',
          harvestData['fecha_cosecha'],
          harvestData['dia_semana'],
          harvestData['calidad'] ?? 'buena',
          harvestData['observaciones'],
        ]
      );
      
      // Actualizar inventario usando el procedimiento almacenado
      await query(
        'CALL ActualizarInventarioCosecha(?, ?, ?)',
        [
          harvestData['tipo_cultivo_id'],
          harvestData['cantidad'],
          harvestData['usuario_id'],
        ]
      );
      
      return result.insertId ?? 0;
    } catch (e) {
      print('Error al agregar cosecha: $e');
      rethrow;
    }
  }
  
  // =====================================================
  // GESTIÓN DE VENTAS
  // =====================================================
  
  Future<List<Map<String, dynamic>>> getSales({String? socioId, DateTime? startDate, DateTime? endDate}) async {
    try {
      String sql = '''
        SELECT v.*, c.nombre as cliente_nombre, s.nombre as socio_nombre, 
               s.apellido as socio_apellido, tc.nombre as tipo_cultivo
        FROM ventas v
        JOIN clientes c ON v.cliente_id = c.id
        JOIN socios s ON v.socio_id = s.id
        JOIN tipos_cultivo tc ON v.tipo_cultivo_id = tc.id
        WHERE 1=1
      ''';
      
      List<dynamic> params = [];
      
      if (socioId != null) {
        sql += ' AND v.socio_id = ?';
        params.add(socioId);
      }
      
      if (startDate != null) {
        sql += ' AND DATE(v.fecha_venta) >= ?';
        params.add(startDate);
      }
      
      if (endDate != null) {
        sql += ' AND DATE(v.fecha_venta) <= ?';
        params.add(endDate);
      }
      
      sql += ' ORDER BY v.fecha_venta DESC';
      
      final results = await query(sql, params);
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener ventas: $e');
      return [];
    }
  }
  
  Future<int> addSale(Map<String, dynamic> saleData) async {
    try {
      return await transaction((conn) async {
        // Insertar venta
        final result = await conn.query(
          '''INSERT INTO ventas (cliente_id, socio_id, tipo_cultivo_id, cantidad, 
             precio_unitario, total, comision_socio, observaciones, usuario_id) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)''',
          [
            saleData['cliente_id'],
            saleData['socio_id'],
            saleData['tipo_cultivo_id'],
            saleData['cantidad'],
            saleData['precio_unitario'],
            saleData['total'],
            saleData['comision_socio'],
            saleData['observaciones'],
            saleData['usuario_id'],
          ]
        );
        
        // Actualizar inventario usando el procedimiento almacenado
        await conn.query(
          'CALL ActualizarInventarioVenta(?, ?, ?)',
          [
            saleData['tipo_cultivo_id'],
            saleData['cantidad'],
            saleData['usuario_id'],
          ]
        );
        
        return result.insertId ?? 0;
      });
    } catch (e) {
      print('Error al agregar venta: $e');
      rethrow;
    }
  }
  
  // =====================================================
  // GESTIÓN DE INVENTARIO
  // =====================================================
  
  Future<List<Map<String, dynamic>>> getInventory() async {
    try {
      final results = await query(
        'SELECT * FROM vista_inventario_alertas ORDER BY nombre'
      );
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener inventario: $e');
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getInventoryMovements(int? inventarioId) async {
    try {
      String sql = '''
        SELECT m.*, i.nombre as inventario_nombre, u.nombre as usuario_nombre
        FROM movimientos_inventario m
        JOIN inventario i ON m.inventario_id = i.id
        JOIN usuarios u ON m.usuario_id = u.id
        WHERE 1=1
      ''';
      
      List<dynamic> params = [];
      
      if (inventarioId != null) {
        sql += ' AND m.inventario_id = ?';
        params.add(inventarioId);
      }
      
      sql += ' ORDER BY m.fecha_movimiento DESC';
      
      final results = await query(sql, params);
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener movimientos de inventario: $e');
      return [];
    }
  }
  
  // =====================================================
  // REPORTES
  // =====================================================
  
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final results = await query('''
        SELECT 
          (SELECT COUNT(*) FROM inventario WHERE activo = TRUE) as total_inventario,
          (SELECT COUNT(*) FROM cosechas) as total_cosechas,
          (SELECT COUNT(*) FROM ventas WHERE estado = 'completada') as total_ventas,
          (SELECT COUNT(DISTINCT socio_id) FROM cosechas) as socios_activos,
          (SELECT COALESCE(SUM(total), 0) FROM ventas 
           WHERE estado = 'completada' AND MONTH(fecha_venta) = MONTH(CURDATE()) 
           AND YEAR(fecha_venta) = YEAR(CURDATE())) as ventas_mes
      ''');
      
      return results.first.fields;
    } catch (e) {
      print('Error al obtener estadísticas del dashboard: $e');
      return {};
    }
  }
  
  Future<List<Map<String, dynamic>>> getSalesReport(DateTime startDate, DateTime endDate) async {
    try {
      final results = await query('''
        SELECT 
          DATE(v.fecha_venta) as fecha,
          SUM(v.total) as total_dia,
          COUNT(v.id) as ventas_dia,
          AVG(v.total) as promedio_venta
        FROM ventas v
        WHERE DATE(v.fecha_venta) BETWEEN ? AND ?
        AND v.estado = 'completada'
        GROUP BY DATE(v.fecha_venta)
        ORDER BY fecha DESC
      ''', [startDate, endDate]);
      
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener reporte de ventas: $e');
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getHarvestReport(DateTime startDate, DateTime endDate) async {
    try {
      final results = await query('''
        SELECT 
          s.nombre as socio_nombre,
          s.apellido as socio_apellido,
          tc.nombre as tipo_cultivo,
          cat.nombre as categoria,
          SUM(c.cantidad) as cantidad_total,
          COUNT(c.id) as total_cosechas,
          AVG(c.cantidad) as promedio_cantidad
        FROM cosechas c
        JOIN socios s ON c.socio_id = s.id
        JOIN tipos_cultivo tc ON c.tipo_cultivo_id = tc.id
        JOIN categorias_cosecha cat ON c.categoria_id = cat.id
        WHERE c.fecha_cosecha BETWEEN ? AND ?
        GROUP BY s.id, tc.id, cat.id
        ORDER BY s.nombre, tc.nombre
      ''', [startDate, endDate]);
      
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener reporte de cosechas: $e');
      return [];
    }
  }
  
  // =====================================================
  // UTILIDADES
  // =====================================================
  
  Future<List<Map<String, dynamic>>> getSocios() async {
    try {
      final results = await query(
        'SELECT * FROM socios WHERE activo = TRUE ORDER BY nombre'
      );
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener socios: $e');
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getClientes() async {
    try {
      final results = await query(
        'SELECT * FROM clientes WHERE activo = TRUE ORDER BY nombre'
      );
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener clientes: $e');
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getTiposCultivo() async {
    try {
      final results = await query(
        'SELECT * FROM tipos_cultivo WHERE activo = TRUE ORDER BY nombre'
      );
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener tipos de cultivo: $e');
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getCategoriasCosecha() async {
    try {
      final results = await query(
        'SELECT * FROM categorias_cosecha WHERE activa = TRUE ORDER BY nombre'
      );
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error al obtener categorías de cosecha: $e');
      return [];
    }
  }
}
