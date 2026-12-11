
import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../services/database_helper.dart';

class WatchlistProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Movie> _movies = [];
  bool _isLoading = false;
  String? _error;

  List<Movie> get movies => _movies;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMovies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movies = await _database.getMovies();
    } catch (e) {
      _error = 'Gagal mengambil data: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addMovie(Movie movie) async {
    try {
      await _database.insertMovie(movie);
      await loadMovies();
    } catch (e) {
      _error = 'Gagal menambahkan film: $e';
      notifyListeners();
    }
  }

  Future<void> updateMovie(Movie movie) async {
    try {
      await _database.updateMovie(movie);
      await loadMovies();
    } catch (e) {
      _error = 'Gagal mengubah film: $e';
      notifyListeners();
    }
  }

  Future<void> deleteMovie(int id) async {
    try {
      await _database.deleteMovie(id);
      await loadMovies();
    } catch (e) {
      _error = 'Gagal menghapus film: $e';
      notifyListeners();
    }
  }
}
