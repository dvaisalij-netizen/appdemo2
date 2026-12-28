import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/place.dart';
import 'place_repository.dart';

class AppDatabase implements PlaceRepository {
  AppDatabase({this.factory, this.databasePath});

  static const _databaseName = 'safemate.db';
  static const _databaseVersion = 1;

  final DatabaseFactory? factory;
  final String? databasePath;
  Database? _database;

  Future<Database> _open() async {
    if (_database != null) return _database!;
    final resolvedFactory = factory ?? databaseFactory;
    final path =
        databasePath ??
        p.join(await resolvedFactory.getDatabasesPath(), _databaseName);
    final database = await resolvedFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onCreate: _onCreate,
      ),
    );
    _database = database;
    return database;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE places (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        area TEXT NOT NULL,
        address TEXT NOT NULL,
        category TEXT NOT NULL,
        opening_hours TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        latitude REAL,
        longitude REAL,
        is_saved INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<List<SafePlace>> getAllPlaces() async {
    final db = await _open();
    final rows = await db.query('places', orderBy: 'updated_at DESC');
    return rows.map(SafePlace.fromMap).toList();
  }

  @override
  Future<int> insertPlace(SafePlace place) async {
    final db = await _open();
    return db.insert('places', place.toMap());
  }

  @override
  Future<void> updatePlace(SafePlace place) async {
    final id = place.id;
    if (id == null) return;
    final db = await _open();
    await db.update('places', place.toMap(), where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> deletePlace(int id) async {
    final db = await _open();
    await db.delete('places', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> setSaved(int id, bool isSaved) async {
    final db = await _open();
    await db.update(
      'places',
      {
        'is_saved': isSaved ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> updateNotes(int id, String notes) async {
    final db = await _open();
    await db.update(
      'places',
      {'notes': notes, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<bool> getOnboardingDone() async {
    return (await getSetting('onboarding_done')) == 'true';
  }

  @override
  Future<void> setOnboardingDone(bool done) {
    return setSetting('onboarding_done', done ? 'true' : 'false');
  }

  @override
  Future<String?> getSetting(String key) async {
    final db = await _open();
    final rows = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  @override
  Future<void> setSetting(String key, String value) async {
    final db = await _open();
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
