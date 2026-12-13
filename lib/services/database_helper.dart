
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

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await _createTable(db, 'catalog_movies');
    await _createTable(db, 'watchlist_movies');
  }

  Future<void> _createTable(Database db, String table) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        genre TEXT NOT NULL,
        year INTEGER NOT NULL,
        rating REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'Planned',
        note TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  // Memindahkan data lama ke katalog Admin.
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
    }
  }

  // =========================
  // KATALOG REKOMENDASI ADMIN
  // =========================

  Future<int> insertCatalogMovie(Movie movie) async {
    final db = await database;
    return await db.insert(
      'catalog_movies',
      movie.toMap()..remove('id'),
    );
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
    return await db.update(
      'catalog_movies',
      movie.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  Future<int> deleteCatalogMovie(int id) async {
    final db = await database;
    return await db.delete(
      'catalog_movies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // WATCHLIST PRIBADI USER
  // =========================

  Future<int> insertWatchlistMovie(Movie movie) async {
    final db = await database;
    return await db.insert(
      'watchlist_movies',
      movie.toMap()..remove('id'),
    );
  }

  Future<List<Movie>> getWatchlistMovies() async {
    final db = await database;
    final result = await db.query(
      'watchlist_movies',
      orderBy: 'id DESC',
    );

    return result.map((map) => Movie.fromMap(map)).toList();
  }

  Future<int> updateWatchlistMovie(Movie movie) async {
    final db = await database;
    return await db.update(
      'watchlist_movies',
      movie.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  Future<int> deleteWatchlistMovie(int id) async {
    final db = await database;
    return await db.delete(
      'watchlist_movies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Kompatibilitas sementara dengan kode lama.
  Future<int> insertMovie(Movie movie) => insertCatalogMovie(movie);

  Future<List<Movie>> getMovies() => getCatalogMovies();

  Future<int> updateMovie(Movie movie) => updateCatalogMovie(movie);

  Future<int> deleteMovie(int id) => deleteCatalogMovie(id);
}
