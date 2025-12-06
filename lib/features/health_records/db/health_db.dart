import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/health_record.dart';

class HealthDb {
  static final HealthDb instance = HealthDb._init();
  static Database? _database;
  HealthDb._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('healthmate.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final dbPath = join(documentsDirectory.path, filePath);
    return await openDatabase(dbPath, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE health_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER,
        calories INTEGER,
        water INTEGER
      )
    ''');

    // Insert dummy records for first run
    await db.insert('health_records', {
      'date': DateTime.now().toIso8601String().substring(0, 10),
      'steps': 4500,
      'calories': 230,
      'water': 1200
    });
    await db.insert('health_records', {
      'date': DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10),
      'steps': 7000,
      'calories': 400,
      'water': 1500
    });
  }

  Future<HealthRecord> create(HealthRecord record) async {
    final db = await instance.database;
    final id = await db.insert('health_records', record.toMap());
    record.id = id;
    return record;
  }

  Future<HealthRecord?> readRecord(int id) async {
    final db = await instance.database;
    final maps =
        await db.query('health_records', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return HealthRecord.fromMap(maps.first);
    return null;
  }

  Future<List<HealthRecord>> readAll({String? dateFilter}) async {
    final db = await instance.database;
    List<Map<String, dynamic>> result;
    if (dateFilter != null) {
      result = await db.query('health_records',
          where: 'date = ?', whereArgs: [dateFilter], orderBy: 'date DESC');
    } else {
      result = await db.query('health_records', orderBy: 'date DESC');
    }
    return result.map((m) => HealthRecord.fromMap(m)).toList();
  }

  Future<int> update(HealthRecord record) async {
    final db = await instance.database;
    return await db.update('health_records', record.toMap(),
        where: 'id = ?', whereArgs: [record.id]);
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('health_records', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
