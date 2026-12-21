
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/movie_model.dart';
import '../providers/watchlist_provider.dart';

class AddMovieScreen extends StatefulWidget {
  const AddMovieScreen({super.key});

  @override
  State<AddMovieScreen> createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _genreController = TextEditingController();
  final _yearController = TextEditingController();
  final _synopsisController = TextEditingController();

  String _type = 'Movie';
  String? _posterPath;
  double _rating = 8.0;
  bool _isSaving = false;

  static const red = Color(0xFFB3263D);
  static const cardColor = Color(0xFF181316);

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    _synopsisController.dispose();
    super.dispose();
  }

  Future<void> _pickPoster() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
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

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final movie = Movie(
      title: _titleController.text.trim(),
      type: _type,
      genre: _genreController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      rating: _rating,
      status: 'Planned',
      note: '',
      posterPath: _posterPath,
      synopsis: _synopsisController.text.trim(),
    );

    try {
      await context.read<WatchlistProvider>().addCatalogMovie(movie);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recommendation added successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add recommendation: $e')),
      );

      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Recommendation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MOVIE COLLECTION',
                style: TextStyle(
                  color: red,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add a new recommendation.',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              _label('Movie Poster'),

              GestureDetector(
                onTap: _pickPoster,
                child: Container(
                  width: double.infinity,
                  height: 220,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF38252B),
                    ),
                  ),
                  child: _posterPath == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 45,
                              color: red,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Choose Poster from Gallery',
                              style: TextStyle(color: Colors.white70),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Tap to select image',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Image.file(
                            File(_posterPath!),
                            width: double.infinity,
                            height: 220,
                            fit: BoxFit.contain,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 8),

              TextButton.icon(
                onPressed: _pickPoster,
                icon: const Icon(Icons.image, color: red),
                label: const Text(
                  'Select Poster',
                  style: TextStyle(color: red),
                ),
              ),

              _label('Title'),
              _input(
                controller: _titleController,
                hint: 'Enter movie or series title',
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Title wajib diisi'
                        : null,
              ),

              _label('Type'),
              _dropdown(
                value: _type,
                items: ['Movie', 'Series'],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _type = value);
                  }
                },
              ),

              _label('Genre'),
              _input(
                controller: _genreController,
                hint: 'Example: Drama, Action, Romance',
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Genre wajib diisi'
                        : null,
              ),

              _label('Release Year'),
              _input(
                controller: _yearController,
                hint: 'Example: 2024',
                keyboardType: TextInputType.number,
                validator: (value) {
                  final year = int.tryParse(value ?? '');

                  if (year == null || year < 1888 || year > 2100) {
                    return 'Masukkan tahun yang valid';
                  }

                  return null;
                },
              ),

              _label('Rating'),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _rating,
                      min: 0,
                      max: 10,
                      divisions: 20,
                      activeColor: red,
                      onChanged: (value) {
                        setState(() => _rating = value);
                      },
                    ),
                  ),
                  Text(
                    _rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                ],
              ),

              _label('Synopsis'),
              TextFormField(
                controller: _synopsisController,
                maxLines: 5,
                minLines: 3,
                decoration: InputDecoration(
                  hintText: 'Write a short description about the movie...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: cardColor,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveMovie,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'SAVE RECOMMENDATION',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: cardColor,
      decoration: InputDecoration(
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
