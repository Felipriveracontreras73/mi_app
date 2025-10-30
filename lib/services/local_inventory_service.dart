import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/inventory_item.dart';

class LocalInventoryService {
  static final LocalInventoryService _instance = LocalInventoryService._internal();
  factory LocalInventoryService() => _instance;
  LocalInventoryService._internal();

  static const String _dbName = 'floricoop.db';
  static const int _dbVersion = 1;
  static const String _table = 'inventory_items';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            quantity REAL NOT NULL,
            unit TEXT NOT NULL,
            category TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<InventoryItem>> getAll() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'name');
    return rows.map((m) => InventoryItem.fromMap(m)).toList();
  }

  Future<int> add(InventoryItem item) async {
    final db = await database;
    return await db.insert(_table, {
      'name': item.name,
      'quantity': item.quantity,
      'unit': item.unit,
      'category': item.category,
    });
  }

  Future<int> update(InventoryItem item) async {
    if (item.id == null) return 0;
    final db = await database;
    return await db.update(
      _table,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete(_table);
  }
}


