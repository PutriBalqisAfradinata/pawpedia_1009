import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/breed.dart';
import '../models/favorite_breed.dart';

class DatabaseHelper {
  DatabaseHelper();

  static final DatabaseHelper instance = DatabaseHelper();

  static const String databaseName = 'pawpedia_1009.db';
  static const int databaseVersion = 1;
  static const String tableFavorites = 'favorites';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, databaseName);

    return openDatabase(
      fullPath,
      version: databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableFavorites (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            image_url TEXT,
            group_id TEXT,
            group_name TEXT,
            hypoallergenic INTEGER NOT NULL DEFAULT 0,
            note TEXT NOT NULL DEFAULT '',
            saved_at TEXT NOT NULL,
            raw_json TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<FavoriteBreed>> getAllFavorites() async {
    final db = await database;
    final rows = await db.query(
      tableFavorites,
      orderBy: 'saved_at DESC',
    );
    return rows.map(FavoriteBreed.fromMap).toList();
  }

  Future<void> insertFavorite(
    Breed breed, {
    String note = '',
    DateTime? savedAt,
  }) async {
    final db = await database;
    final entry = FavoriteBreed(
      breed: breed,
      note: note,
      savedAt: savedAt ?? DateTime.now(),
    );
    await db.insert(
      tableFavorites,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateFavoriteNote(String breedId, String note) async {
    final db = await database;
    await db.update(
      tableFavorites,
      {'note': note},
      where: 'id = ?',
      whereArgs: [breedId],
    );
  }

  Future<void> deleteFavorite(String breedId) async {
    final db = await database;
    await db.delete(
      tableFavorites,
      where: 'id = ?',
      whereArgs: [breedId],
    );
  }
}
