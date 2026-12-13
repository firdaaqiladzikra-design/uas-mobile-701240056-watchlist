
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../providers/watchlist_provider.dart';
import 'add_movie_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _editMovie(
    BuildContext context,
    Movie movie,
  ) async {
    final updatedMovie = await showDialog<Movie>(
      context: context,
      builder: (dialogContext) {
        return EditRecommendationDialog(movie: movie);
      },
    );

    if (updatedMovie != null && context.mounted) {
      await context.read<WatchlistProvider>().updateCatalogMovie(
            updatedMovie,
          );
    }
  }

  Future<void> _deleteMovie(
    BuildContext context,
    Movie movie,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Movie?'),
          content: Text('Delete ${movie.title}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true && movie.id != null && context.mounted) {
      await context.read<WatchlistProvider>().deleteCatalogMovie(
            movie.id!,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();
    final movies = provider.catalogMovies;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ADMIN DASHBOARD',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddMovieScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Recommendation'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome, Admin!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage your movie recommendations.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 25),
              Text(
                'TOTAL MOVIES: ${movies.length}',
                style: const TextStyle(
                  color: Color(0xFFB58AF5),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.error != null
                        ? Center(child: Text('Error: ${provider.error}'))
                        : movies.isEmpty
                            ? const Center(
                                child: Text(
                                  'No recommendations available yet.',
                                ),
                              )
                            : ListView.builder(
                                itemCount: movies.length,
                                itemBuilder: (context, index) {
                                  final movie = movies[index];

                                  return Card(
                                    color: const Color(0xFF201C2B),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: ListTile(
                                      title: Text(movie.title),
                                      subtitle: Text(
                                        '${movie.type} • ${movie.genre} • ${movie.year}',
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              color: Colors.blueAccent,
                                            ),
                                            onPressed: () {
                                              _editMovie(context, movie);
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.redAccent,
                                            ),
                                            onPressed: () {
                                              _deleteMovie(context, movie);
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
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
  late final TextEditingController titleController;
  late final TextEditingController genreController;
  late final TextEditingController yearController;

  final formKey = GlobalKey<FormState>();
  late String selectedType;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.movie.title);
    genreController = TextEditingController(text: widget.movie.genre);
    yearController = TextEditingController(
      text: widget.movie.year.toString(),
    );
    selectedType = widget.movie.type;
  }

  @override
  void dispose() {
    titleController.dispose();
    genreController.dispose();
    yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Recommendation'),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Movie Title',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Type'),
                items: ['Movie', 'Series'].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: genreController,
                decoration: const InputDecoration(labelText: 'Genre'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Genre cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Release Year',
                ),
                validator: (value) {
                  final year = int.tryParse(value ?? '');
                  if (year == null || year < 1888 || year > 2100) {
                    return 'Enter a valid year';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;

            Navigator.pop(
              context,
              Movie(
                id: widget.movie.id,
                title: titleController.text.trim(),
                type: selectedType,
                genre: genreController.text.trim(),
                year: int.parse(yearController.text),
                rating: widget.movie.rating,
                status: widget.movie.status,
                note: widget.movie.note,
              ),
            );
          },
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}
