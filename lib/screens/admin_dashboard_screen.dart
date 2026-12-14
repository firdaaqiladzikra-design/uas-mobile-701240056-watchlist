
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/movie_model.dart';
import '../providers/watchlist_provider.dart';
import 'add_movie_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const Color bgColor = Color(0xFF09090B);
  static const Color cardColor = Color(0xFF181316);
  static const Color redColor = Color(0xFFB3263D);

  void _showMessage(
    BuildContext context,
    String message, {
    bool success = true,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: success ? const Color(0xFF2E7D32) : redColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _editMovie(BuildContext context, Movie movie) async {
    final updatedMovie = await showDialog<Movie>(
      context: context,
      builder: (_) => EditRecommendationDialog(movie: movie),
    );

    if (updatedMovie == null) return;

    try {
      await context
          .read<WatchlistProvider>()
          .updateCatalogMovie(updatedMovie);

      if (!context.mounted) return;
      _showMessage(context, 'Perubahan rekomendasi berhasil disimpan!');
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(
        context,
        'Gagal menyimpan perubahan rekomendasi: $e',
        success: false,
      );
    }
  }

  Future<void> _deleteMovie(BuildContext context, Movie movie) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text(
          'Hapus Rekomendasi?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Yakin ingin menghapus "${movie.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: redColor),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final movieId = movie.id;
      if (movieId == null) throw Exception('ID film tidak ditemukan');

      await context
          .read<WatchlistProvider>()
          .deleteCatalogMovie(movieId);

      if (!context.mounted) return;
      _showMessage(context, 'Rekomendasi berhasil dihapus!');
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(
        context,
        'Gagal menghapus rekomendasi: $e',
        success: false,
      );
    }
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: redColor.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: redColor, size: 22),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _movieCard(BuildContext context, Movie movie) {
    final hasPoster = movie.posterPath != null &&
        File(movie.posterPath!).existsSync();

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 190,
                child: hasPoster
                    ? Image.file(
                        File(movie.posterPath!),
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: redColor.withValues(alpha: 0.15),
                        child: const Icon(
                          Icons.movie_outlined,
                          size: 55,
                          color: redColor,
                        ),
                      ),
              ),
              Positioned(
                top: 5,
                right: 5,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editMovie(context, movie);
                      } else if (value == 'delete') {
                        _deleteMovie(context, movie);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: redColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 17,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      movie.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${movie.year}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${movie.type} • ${movie.genre}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: redColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Movie'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddMovieScreen(),
            ),
          );
        },
      ),
      body: Consumer<WatchlistProvider>(
        builder: (context, provider, child) {
          final movies = provider.catalogMovies;
          final movieCount = movies.where((m) => m.type == 'Movie').length;
          final seriesCount = movies.where((m) => m.type == 'Series').length;

          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: redColor),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Text(
                provider.error!,
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF7D1529),
                      Color(0xFF241116),
                    ],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, Admin!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Manage your movie recommendations here.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'OVERVIEW',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _statCard('Total Movies', '${movies.length}', Icons.movie),
                  const SizedBox(width: 10),
                  _statCard('Movies', '$movieCount', Icons.local_movies),
                  const SizedBox(width: 10),
                  _statCard('Series', '$seriesCount', Icons.tv),
                ],
              ),
              const SizedBox(height: 25),
              const Text(
                'MOVIE RECOMMENDATIONS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (movies.isEmpty)
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.movie_filter_outlined,
                        color: Colors.white38,
                        size: 45,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Belum ada rekomendasi film.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: movies.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 310,
                  ),
                  itemBuilder: (context, index) {
                    return _movieCard(context, movies[index]);
                  },
                ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}

class EditRecommendationDialog extends StatefulWidget {
  final Movie movie;

  const EditRecommendationDialog({
    super.key,
    required this.movie,
  });

  @override
  State<EditRecommendationDialog> createState() =>
      _EditRecommendationDialogState();
}

class _EditRecommendationDialogState
    extends State<EditRecommendationDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _genreController;
  late final TextEditingController _yearController;

  late String _type;
  late String? _posterPath;
  late double _rating;

  static const redColor = Color(0xFFB3263D);
  static const cardColor = Color(0xFF181316);

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.movie.title);
    _genreController = TextEditingController(text: widget.movie.genre);
    _yearController =
        TextEditingController(text: widget.movie.year.toString());

    _type = widget.movie.type;
    _posterPath = widget.movie.posterPath;
    _rating = widget.movie.rating;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _pickPoster() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (picked == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final extension = path.extension(picked.path);

      final savedPath = path.join(
        directory.path,
        'poster_${DateTime.now().microsecondsSinceEpoch}$extension',
      );

      await File(picked.path).copy(savedPath);

      if (!mounted) return;

      setState(() {
        _posterPath = savedPath;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih poster: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPoster = _posterPath != null &&
        File(_posterPath!).existsSync();

    return AlertDialog(
      backgroundColor: cardColor,
      title: const Text(
        'Edit Recommendation',
        style: TextStyle(color: Colors.white),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: _pickPoster,
                child: Container(
                  width: 130,
                  height: 170,
                  decoration: BoxDecoration(
                    color: redColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: hasPoster
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(_posterPath!),
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: redColor,
                          size: 45,
                        ),
                ),
              ),
              TextButton(
                onPressed: _pickPoster,
                child: const Text(
                  'Change Poster',
                  style: TextStyle(color: redColor),
                ),
              ),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _decoration('Movie Title'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Judul film wajib diisi'
                        : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                dropdownColor: cardColor,
                style: const TextStyle(color: Colors.white),
                decoration: _decoration('Type'),
                items: const [
                  DropdownMenuItem(value: 'Movie', child: Text('Movie')),
                  DropdownMenuItem(value: 'Series', child: Text('Series')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _genreController,
                style: const TextStyle(color: Colors.white),
                decoration: _decoration('Genre'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Genre wajib diisi'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _decoration('Year'),
                validator: (value) {
                  final year = int.tryParse(value ?? '');
                  if (year == null || year < 1888 || year > 2100) {
                    return 'Tahun tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Text(
                    'Rating',
                    style: TextStyle(color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    _rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                ],
              ),
              Slider(
                value: _rating.clamp(0.0, 10.0),
                min: 0,
                max: 10,
                divisions: 20,
                activeColor: redColor,
                onChanged: (value) {
                  setState(() => _rating = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.white60),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: redColor,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            final updatedMovie = Movie(
              id: widget.movie.id,
              title: _titleController.text.trim(),
              type: _type,
              genre: _genreController.text.trim(),
              year: int.parse(_yearController.text.trim()),
              rating: _rating,
              status: widget.movie.status,
              note: widget.movie.note,
              posterPath: _posterPath,
            );

            Navigator.pop(context, updatedMovie);
          },
          child: const Text('Save Changes'),
        ),
      ],
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: redColor),
      ),
    );
  }
}
