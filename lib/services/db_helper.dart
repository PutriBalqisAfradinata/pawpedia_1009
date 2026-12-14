import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/breed.dart';
import '../models/favorite_breed.dart';

class DatabaseHelper {
  DatabaseHelper();

  static final DatabaseHelper instance = DatabaseHelper();

  static const String databaseName = 'pawpedia_1009.db';
  static const int databaseVersion = 2;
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
            user_id TEXT NOT NULL DEFAULT '',
            id TEXT NOT NULL,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            image_url TEXT,
            group_id TEXT,
            group_name TEXT,
            hypoallergenic INTEGER NOT NULL DEFAULT 0,
            note TEXT NOT NULL DEFAULT '',
            saved_at TEXT NOT NULL,
            raw_json TEXT NOT NULL,
            PRIMARY KEY (user_id, id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Migrasi skema v1 -> v2 agar tiap akun Firebase memiliki favorit terpisah.
          await db.execute('''
            CREATE TABLE ${tableFavorites}_v2 (
              user_id TEXT NOT NULL DEFAULT '',
              id TEXT NOT NULL,
              name TEXT NOT NULL,
              description TEXT NOT NULL,
              image_url TEXT,
              group_id TEXT,
              group_name TEXT,
              hypoallergenic INTEGER NOT NULL DEFAULT 0,
              note TEXT NOT NULL DEFAULT '',
              saved_at TEXT NOT NULL,
              raw_json TEXT NOT NULL,
              PRIMARY KEY (user_id, id)
            )
          ''');
          await db.execute('''
            INSERT INTO ${tableFavorites}_v2 (
              user_id, id, name, description, image_url, group_id,
              group_name, hypoallergenic, note, saved_at, raw_json
            )
            SELECT '', id, name, description, image_url, group_id,
              group_name, hypoallergenic, note, saved_at, raw_json
            FROM $tableFavorites
          ''');
          await db.execute('DROP TABLE $tableFavorites');
          await db.execute(
            'ALTER TABLE ${tableFavorites}_v2 RENAME TO $tableFavorites',
          );
        }
      },
    );
  }

  Future<List<FavoriteBreed>> getAllFavorites({String userId = ''}) async {
    final db = await database;
    final rows = await db.query(
      tableFavorites,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'saved_at DESC',
    );
    return rows.map(FavoriteBreed.fromMap).toList();
  }

  Future<void> insertFavorite(
    Breed breed, {
    String userId = '',
    String note = '',
    DateTime? savedAt,
  }) async {
    final db = await database;
    final entry = FavoriteBreed(
      breed: breed,
      note: note,
      savedAt: savedAt ?? DateTime.now(),
    );
    final row = entry.toMap()..['user_id'] = userId;
    await db.insert(
      tableFavorites,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateFavoriteNote(
    String breedId,
    String note, {
    String userId = '',
  }) async {
    final db = await database;
    await db.update(
      tableFavorites,
      {'note': note},
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, breedId],
    );
  }

  Future<void> deleteFavorite(String breedId, {String userId = ''}) async {
    final db = await database;
    await db.delete(
      tableFavorites,
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, breedId],
    );
  }
}
