
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/movie_model.dart';
import 'providers/watchlist_provider.dart';
import 'screens/add_movie_screen.dart';
import 'screens/role_selection_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => WatchlistProvider()..loadMovies(),
      child: const WatchlistApp(),
    ),
  );
}

class WatchlistApp extends StatelessWidget {
  const WatchlistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WATCHLIST',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF111018),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B70E8),
          brightness: Brightness.dark,
        ),
      ),
      home: const RoleSelectionScreen(),
    );
  }
}

class WatchlistHome extends StatefulWidget {
  const WatchlistHome({super.key});

  @override
  State<WatchlistHome> createState() => _WatchlistHomeState();
}

class _WatchlistHomeState extends State<WatchlistHome> {
  String selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();
    final movies = provider.movies;

    final filteredMovies = selectedStatus == 'All'
        ? movies
        : movies
            .where((movie) =>
                movie.status.toLowerCase() ==
                selectedStatus.toLowerCase())
            .toList();

    int countStatus(String status) {
      return movies
          .where((movie) =>
              movie.status.toLowerCase() == status.toLowerCase())
          .length;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111018),
        title: const Text(
          'WATCHLIST',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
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
        backgroundColor: const Color(0xFFB58AF5),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add Movie'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR PERSONAL',
                style: TextStyle(
                  color: Color(0xFFB58AF5),
                  letterSpacing: 3,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Movie Collection.',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Keep track of every story you watch.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'TOTAL',
                      movies.length.toString(),
                      Icons.movie_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'WATCHING',
                      countStatus('Watching').toString(),
                      Icons.play_circle_outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'COMPLETED',
                      countStatus('Completed').toString(),
                      Icons.check_circle_outline,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              const Text(
                'MY COLLECTION',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                children: ['All', 'Planned', 'Watching', 'Completed']
                    .map((status) {
                  return ChoiceChip(
                    label: Text(status),
                    selected: selectedStatus == status,
                    onSelected: (_) {
                      setState(() {
                        selectedStatus = status;
                      });
                    },
                    selectedColor: const Color(0xFF8053C7),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              if (provider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (provider.error != null)
                Center(
                  child: Text(
                    'Gagal memuat koleksi: ${provider.error}',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                )
              else if (filteredMovies.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 45),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.movie_filter_outlined,
                          size: 55,
                          color: Colors.white24,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'No movies yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          selectedStatus == 'All'
                              ? 'Your collection will appear here.'
                              : 'No movies in this category.',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredMovies.map((movie) => _movieCard(movie)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF201C2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFB58AF5), size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 9,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _movieCard(Movie movie) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF201C2B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 75,
            decoration: BoxDecoration(
              color: const Color(0xFF382A4D),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.movie_outlined,
              color: Color(0xFFB58AF5),
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${movie.type} • ${movie.genre} • ${movie.year}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  movie.status,
                  style: const TextStyle(
                    color: Color(0xFFB58AF5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.star, color: Colors.amber, size: 17),
          const SizedBox(width: 4),
          Text(movie.rating.toString()),
        ],
      ),
    );
  }
}
