
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../providers/watchlist_provider.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() =>
      _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final provider = context.read<WatchlistProvider>();
      await provider.loadCatalogMovies();
      await provider.loadWatchlistMovies();
    });
  }

  Future<void> _addToWatchlist(Movie movie) async {
    final provider = context.read<WatchlistProvider>();

    final alreadyAdded = provider.watchlistMovies.any(
      (item) =>
          item.title.toLowerCase() == movie.title.toLowerCase(),
    );

    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Film ini sudah ada di watchlist kamu.'),
        ),
      );
      return;
    }

    final userMovie = Movie(
      title: movie.title,
      type: movie.type,
      genre: movie.genre,
      year: movie.year,
      rating: 0,
      status: 'Planned',
      note: '',
    );

    await provider.addWatchlistMovie(userMovie);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Film berhasil ditambahkan ke watchlist!'),
      ),
    );
  }

  Future<void> _editWatchlistMovie(Movie movie) async {
    String selectedStatus = movie.status;
    final ratingController = TextEditingController(
      text: movie.rating.toString(),
    );
    final noteController = TextEditingController(text: movie.note);

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit ${movie.title}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Watching Status'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        items: ['Planned', 'Watching', 'Completed']
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedStatus = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                      const Text('Your Rating (0-10)'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: ratingController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          final rating = double.tryParse(value ?? '');

                          if (rating == null ||
                              rating < 0 ||
                              rating > 10) {
                            return 'Rating harus 0 sampai 10';
                          }

                          return null;
                        },
                        decoration: const InputDecoration(
                          hintText: 'Example: 8.5',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text('Personal Note'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Write your thoughts...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && mounted && movie.id != null) {
      final updatedMovie = Movie(
        id: movie.id,
        title: movie.title,
        type: movie.type,
        genre: movie.genre,
        year: movie.year,
        rating: double.parse(ratingController.text),
        status: selectedStatus,
        note: noteController.text.trim(),
      );

      await context
          .read<WatchlistProvider>()
          .updateWatchlistMovie(updatedMovie);
    }

    ratingController.dispose();
    noteController.dispose();
  }

  Future<void> _removeFromWatchlist(Movie movie) async {
    if (movie.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Movie?'),
          content: Text(
            'Remove ${movie.title} from your watchlist?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      await context
          .read<WatchlistProvider>()
          .deleteWatchlistMovie(movie.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();
    final recommendations = provider.catalogMovies;
    final watchlist = provider.watchlistMovies;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'USER DASHBOARD',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.error != null
                ? Center(
                    child: Text('Error: ${provider.error}'),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hello, Movie Lover!',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Discover movies and build your own watchlist.',
                          style: TextStyle(color: Colors.white54),
                        ),
                        const SizedBox(height: 30),

                        const Text(
                          'RECOMMENDED FOR YOU',
                          style: TextStyle(
                            color: Color(0xFFB58AF5),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 15),

                        if (recommendations.isEmpty)
                          const Text(
                            'No recommendations available yet.',
                            style: TextStyle(color: Colors.white54),
                          )
                        else
                          ...recommendations.map((movie) {
                            final added = watchlist.any(
                              (item) =>
                                  item.title.toLowerCase() ==
                                  movie.title.toLowerCase(),
                            );

                            return Card(
                              color: const Color(0xFF201C2B),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.movie_outlined,
                                  color: Color(0xFFB58AF5),
                                  size: 30,
                                ),
                                title: Text(
                                  movie.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${movie.type} • ${movie.genre} • ${movie.year}',
                                ),
                                trailing: IconButton(
                                  tooltip: added
                                      ? 'Already added'
                                      : 'Add to watchlist',
                                  icon: Icon(
                                    added
                                        ? Icons.check_circle
                                        : Icons.add_circle_outline,
                                    color: added
                                        ? Colors.greenAccent
                                        : const Color(0xFFB58AF5),
                                  ),
                                  onPressed: added
                                      ? null
                                      : () => _addToWatchlist(movie),
                                ),
                              ),
                            );
                          }),

                        const SizedBox(height: 30),

                        Text(
                          'MY WATCHLIST (${watchlist.length})',
                          style: const TextStyle(
                            color: Color(0xFF8DABF5),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 15),

                        if (watchlist.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'Your watchlist is still empty.\n'
                                'Add movies from recommendations above.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white54),
                              ),
                            ),
                          )
                        else
                          ...watchlist.map((movie) {
                            return Card(
                              color: const Color(0xFF201C2B),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.bookmark,
                                  color: Color(0xFF8DABF5),
                                ),
                                title: Text(movie.title),
                                subtitle: Text(
                                  '${movie.type} • ${movie.genre} • ${movie.year}\n'
                                  'Status: ${movie.status}\n'
                                  'Rating: ${movie.rating}/10',
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _editWatchlistMovie(movie);
                                    } else if (value == 'remove') {
                                      _removeFromWatchlist(movie);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit Status & Rating'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'remove',
                                      child: Text('Remove from Watchlist'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
      ),
    );
  }
}
