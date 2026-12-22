
import 'package:flutter/material.dart';

import '../models/movie_model.dart';
import '../services/database_helper.dart';

class WatchlistProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Movie> _catalogMovies = [];
  List<Movie> _watchlistMovies = [];

  int? _userId;

  bool _isLoading = false;
  String? _error;

  List<Movie> get catalogMovies => _catalogMovies;
  List<Movie> get watchlistMovies => _watchlistMovies;

  bool get isLoading => _isLoading;
  String? get error => _error;

  int get userId {
    if (_userId == null) {
      throw StateError('User belum login.');
    }
    return _userId!;
  }

  void setUserId(int id) {
    if (_userId != id) {
      _userId = id;
      _watchlistMovies = [];
      notifyListeners();
    }
  }

  Future<void> loadCatalogMovies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _catalogMovies = await _database.getCatalogMovies();
    } catch (e) {
      _error = 'Gagal mengambil katalog: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadWatchlistMovies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _watchlistMovies = await _database.getWatchlistMovies(
        userId: userId,
      );
    } catch (e) {
      _error = 'Gagal mengambil watchlist: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCatalogMovie(Movie movie) async {
    try {
      await _database.insertCatalogMovie(movie);
      await loadCatalogMovies();
    } catch (e) {
      _error = 'Gagal menambahkan rekomendasi: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateCatalogMovie(Movie movie) async {
    try {
      await _database.updateCatalogMovie(movie);

      final index = _catalogMovies.indexWhere(
        (item) => item.id == movie.id,
      );

      if (index != -1) {
        _catalogMovies[index] = movie;
      }

      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Gagal mengubah rekomendasi: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteCatalogMovie(int id) async {
    try {
      await _database.deleteCatalogMovie(id);
      await loadCatalogMovies();
    } catch (e) {
      _error = 'Gagal menghapus rekomendasi: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addWatchlistMovie(Movie movie) async {
    try {
      await _database.insertWatchlistMovie(
        movie,
        userId: userId,
      );
      await loadWatchlistMovies();
    } catch (e) {
      _error = 'Gagal menambahkan ke watchlist: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateWatchlistMovie(Movie movie) async {
    try {
      await _database.updateWatchlistMovie(
        movie,
        userId: userId,
      );
      await loadWatchlistMovies();
    } catch (e) {
      _error = 'Gagal mengubah watchlist: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteWatchlistMovie(int id) async {
    try {
      await _database.deleteWatchlistMovie(
        id,
        userId: userId,
      );
      await loadWatchlistMovies();
    } catch (e) {
      _error = 'Gagal menghapus dari watchlist: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Kompatibilitas kode lama untuk katalog
  List<Movie> get movies => _catalogMovies;

  Future<void> loadMovies() => loadCatalogMovies();

  Future<void> addMovie(Movie movie) => addCatalogMovie(movie);

  Future<void> updateMovie(Movie movie) =>
      updateCatalogMovie(movie);

  Future<void> deleteMovie(int id) => deleteCatalogMovie(id);
}
