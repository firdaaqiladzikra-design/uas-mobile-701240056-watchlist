
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/movie_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('watchlist.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await _createTable(db, 'catalog_movies');
    await _createTable(db, 'watchlist_movies');
    await _createUserTable(db);
  }

  Future<void> _createTable(Database db, String table) async {
    final userColumn =
        table == 'watchlist_movies' ? ', user_id INTEGER' : '';

    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        genre TEXT NOT NULL,
        year INTEGER NOT NULL,
        rating REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'Planned',
        note TEXT NOT NULL DEFAULT '',
        posterPath TEXT,
        synopsis TEXT NOT NULL DEFAULT ''
        $userColumn
      )
    ''');
  }

  Future<void> _createUserTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createTable(db, 'catalog_movies');
      await _createTable(db, 'watchlist_movies');

      await db.execute('''
        INSERT INTO catalog_movies
        (id, title, type, genre, year, rating, status, note)
        SELECT id, title, type, genre, year, rating, status, note
        FROM movies
      ''');
    } else {
      if (oldVersion < 3) {
        await db.execute(
          'ALTER TABLE catalog_movies ADD COLUMN posterPath TEXT',
        );
        await db.execute(
          'ALTER TABLE watchlist_movies ADD COLUMN posterPath TEXT',
        );
      }

      if (oldVersion < 4) {
        await db.execute(
          "ALTER TABLE catalog_movies ADD COLUMN synopsis TEXT NOT NULL DEFAULT ''",
        );
        await db.execute(
          "ALTER TABLE watchlist_movies ADD COLUMN synopsis TEXT NOT NULL DEFAULT ''",
        );
      }
    }

    if (oldVersion < 5) {
      await _createUserTable(db);
    }

    if (oldVersion < 6) {
      await db.execute(
        'ALTER TABLE watchlist_movies ADD COLUMN user_id INTEGER',
      );
    }
  }

  // ================= USER ACCOUNT =================

  Future<int> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await database;

    return db.insert(
      'users',
      {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [
        email.trim().toLowerCase(),
        password,
      ],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  Future<Map<String, dynamic>?> getUserByEmail(
    String email,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // ================= CATALOG MOVIES =================

  Future<int> insertCatalogMovie(Movie movie) async {
    final db = await database;
    final data = movie.toMap()..remove('id');
    return db.insert('catalog_movies', data);
  }

  Future<List<Movie>> getCatalogMovies() async {
    final db = await database;
    final result = await db.query(
      'catalog_movies',
      orderBy: 'id DESC',
    );
    return result.map((map) => Movie.fromMap(map)).toList();
  }

  Future<int> updateCatalogMovie(Movie movie) async {
    final db = await database;
    final data = movie.toMap()..remove('id');

    return db.update(
      'catalog_movies',
      data,
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  Future<int> deleteCatalogMovie(int id) async {
    final db = await database;

    return db.delete(
      'catalog_movies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= WATCHLIST MOVIES =================

  Future<int> insertWatchlistMovie(
    Movie movie, {
    required int userId,
  }) async {
    final db = await database;
    final data = movie.toMap()..remove('id');
    data['user_id'] = userId;

    return db.insert('watchlist_movies', data);
  }

  Future<List<Movie>> getWatchlistMovies({
    required int userId,
  }) async {
    final db = await database;

    final result = await db.query(
      'watchlist_movies',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );

    return result.map((map) => Movie.fromMap(map)).toList();
  }

  Future<int> updateWatchlistMovie(
    Movie movie, {
    required int userId,
  }) async {
    final db = await database;
    final data = movie.toMap()..remove('id');
    data.remove('user_id');

    return db.update(
      'watchlist_movies',
      data,
      where: 'id = ? AND user_id = ?',
      whereArgs: [movie.id, userId],
    );
  }

  Future<int> deleteWatchlistMovie(
    int id, {
    required int userId,
  }) async {
    final db = await database;

    return db.delete(
      'watchlist_movies',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // ================= COMPATIBILITY =================

  Future<int> insertMovie(Movie movie) => insertCatalogMovie(movie);
  Future<List<Movie>> getMovies() => getCatalogMovies();
  Future<int> updateMovie(Movie movie) => updateCatalogMovie(movie);
  Future<int> deleteMovie(int id) => deleteCatalogMovie(id);
}
