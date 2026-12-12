
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  final _ratingController = TextEditingController();
  final _noteController = TextEditingController();

  String _type = 'Movie';
  String _status = 'Planned';
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    _ratingController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final movie = Movie(
      title: _titleController.text.trim(),
      type: _type,
      genre: _genreController.text.trim(),
      year: int.parse(_yearController.text),
      rating: double.parse(_ratingController.text),
      status: _status,
      note: _noteController.text.trim(),
    );

    try {
      await context.read<WatchlistProvider>().addMovie(movie);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Film berhasil ditambahkan!')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan film: $e')),
      );

      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFFB58AF5);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add to Watchlist'),
        backgroundColor: const Color(0xFF111018),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NEW COLLECTION',
                style: TextStyle(
                  color: purple,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add a new title.',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),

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
                onChanged: (value) => setState(() => _type = value!),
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

              _label('Your Rating (0-10)'),
              _input(
                controller: _ratingController,
                hint: 'Example: 8.5',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final rating = double.tryParse(value ?? '');
                  if (rating == null || rating < 0 || rating > 10) {
                    return 'Rating harus antara 0 sampai 10';
                  }
                  return null;
                },
              ),

              _label('Status'),
              _dropdown(
                value: _status,
                items: ['Planned', 'Watching', 'Completed'],
                onChanged: (value) => setState(() => _status = value!),
              ),

              _label('Personal Note'),
              _input(
                controller: _noteController,
                hint: 'Write your thoughts about this title...',
                maxLines: 4,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveMovie,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text(
                          'SAVE TO WATCHLIST',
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
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF201C2B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorMaxLines: 2,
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
      dropdownColor: const Color(0xFF201C2B),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF201C2B),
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

