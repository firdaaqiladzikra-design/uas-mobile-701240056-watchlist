
import 'dart:io';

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
  static const Color bgColor = Color(0xFF09090B);
  static const Color cardColor = Color(0xFF181316);
  static const Color redColor = Color(0xFFB3263D);

  final TextEditingController _searchController =
      TextEditingController();

  final GlobalKey _watchlistKey = GlobalKey();

  String _searchQuery = '';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool success = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              success ? const Color(0xFF2E7D32) : redColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _addToWatchlist(Movie movie) async {
    final provider = context.read<WatchlistProvider>();

    final alreadyAdded = provider.watchlistMovies.any(
      (item) =>
          item.title.toLowerCase() == movie.title.toLowerCase(),
    );

    if (alreadyAdded) {
      _showMessage(
        'Film ini sudah ada di watchlist kamu.',
        success: false,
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
      posterPath: movie.posterPath,
    );

    try {
      await provider.addWatchlistMovie(userMovie);
      _showMessage('Film berhasil ditambahkan ke watchlist!');
    } catch (e) {
      _showMessage(
        'Gagal menambahkan film ke watchlist.',
        success: false,
      );
    }
  }

  Future<void> _editWatchlistMovie(Movie movie) async {
    String selectedStatus = movie.status;

    final ratingController = TextEditingController(
      text: movie.rating.toString(),
    );

    final noteController = TextEditingController(text: movie.note);
    final formKey = GlobalKey<FormState>();

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: cardColor,
                title: Text(
                  'Edit ${movie.title}',
                  style: const TextStyle(color: Colors.white),
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Watching Status',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          dropdownColor: cardColor,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration('Status'),
                          items: [
                            'Planned',
                            'Watching',
                            'Completed',
                          ].map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedStatus = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Your Rating (0-10)',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: ratingController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration('Example: 8.5'),
                          validator: (value) {
                            final rating =
                                double.tryParse(value ?? '');

                            if (rating == null ||
                                rating < 0 ||
                                rating > 10) {
                              return 'Rating harus 0 sampai 10';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Personal Note',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: noteController,
                          maxLines: 3,
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _inputDecoration('Write your thoughts...'),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(dialogContext, false),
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
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(dialogContext, true);
                      }
                    },
                    child: const Text('Save Changes'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result != true || !mounted || movie.id == null) return;

      final updatedMovie = Movie(
        id: movie.id,
        title: movie.title,
        type: movie.type,
        genre: movie.genre,
        year: movie.year,
        rating: double.parse(ratingController.text),
        status: selectedStatus,
        note: noteController.text.trim(),
        posterPath: movie.posterPath,
      );

      await context
          .read<WatchlistProvider>()
          .updateWatchlistMovie(updatedMovie);

      _showMessage('Watchlist berhasil diperbarui!');
    } catch (e) {
      _showMessage(
        'Gagal memperbarui watchlist.',
        success: false,
      );
    } finally {
      ratingController.dispose();
      noteController.dispose();
    }
  }

  Future<void> _removeFromWatchlist(Movie movie) async {
    if (movie.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text(
          'Remove Movie?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Remove ${movie.title} from your watchlist?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white60),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: redColor),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context
          .read<WatchlistProvider>()
          .deleteWatchlistMovie(movie.id!);

      _showMessage('Film berhasil dihapus dari watchlist!');
    } catch (e) {
      _showMessage(
        'Gagal menghapus film dari watchlist.',
        success: false,
      );
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      hintText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      hintStyle: const TextStyle(color: Colors.white38),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: redColor),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _featuredBanner(Movie? movie) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8B1E2D),
            Color(0xFF42121E),
            Color(0xFF181316),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 7),
              Text(
                'FEATURED COLLECTION',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            movie?.title ?? 'Discover Your Next Movie',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie == null
                ? 'Explore movies and create your own collection.'
                : '${movie.type} • ${movie.genre} • ${movie.year}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Text(
              'YOUR PERSONAL MOVIE SPACE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      width: 58,
      height: 65,
      decoration: BoxDecoration(
        color: redColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.movie_outlined,
        color: redColor,
        size: 29,
      ),
    );
  }

  Widget _moviePoster(Movie movie) {
    return SizedBox(
      width: 58,
      height: 88,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: movie.posterPath != null &&
                    movie.posterPath!.isNotEmpty
                ? Image.file(
                    File(movie.posterPath!),
                    width: 58,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _posterPlaceholder();
                    },
                  )
                : _posterPlaceholder(),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star,
                color: Colors.amber,
                size: 12,
              ),
              const SizedBox(width: 2),
              Text(
                movie.rating.toString(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recommendationCard(Movie movie, bool added) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _moviePoster(movie),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${movie.type} • ${movie.genre}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${movie.year}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: added ? 'Already added' : 'Add to watchlist',
            onPressed: added ? null : () => _addToWatchlist(movie),
            icon: Icon(
              added ? Icons.check_circle : Icons.add_circle_outline,
              color: added ? Colors.greenAccent : redColor,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  Widget _watchlistCard(Movie movie) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _moviePoster(movie),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${movie.type} • ${movie.genre} • ${movie.year}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    _infoChip(movie.status, Icons.visibility),
                    _infoChip('${movie.rating}/10', Icons.star),
                  ],
                ),
                if (movie.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    movie.note,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: cardColor,
            icon: const Icon(
              Icons.more_vert,
              color: Colors.white70,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                _editWatchlistMovie(movie);
              } else if (value == 'remove') {
                _removeFromWatchlist(movie);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text(
                  'Edit Status & Rating',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              PopupMenuItem(
                value: 'remove',
                child: Text(
                  'Remove from Watchlist',
                  style: TextStyle(color: redColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: redColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: redColor, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  void _goToWatchlist() {
    final targetContext = _watchlistKey.currentContext;

    if (targetContext == null) return;

    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();
    final recommendations = provider.catalogMovies;
    final watchlist = provider.watchlistMovies;

    final filteredRecommendations = recommendations.where((movie) {
      return movie.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          movie.genre
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'WATCHLIST',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'My Watchlist',
            icon: const Icon(Icons.bookmark_border),
            onPressed: _goToWatchlist,
          ),
        ],
      ),
      body: SafeArea(
        child: provider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: redColor),
              )
            : provider.error != null
                ? Center(
                    child: Text(
                      'Error: ${provider.error}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hello, Movie Lover!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Discover movies and build your own watchlist.',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 22),
                        _featuredBanner(
                          recommendations.isEmpty
                              ? null
                              : recommendations.first,
                        ),
                        const SizedBox(height: 27),
                        _sectionTitle(
                          'FIND YOUR NEXT MOVIE',
                          subtitle: 'Search by movie title or genre.',
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          onChanged: (value) {
                            setState(() => _searchQuery = value);
                          },
                          decoration: InputDecoration(
                            hintText: 'Search movies...',
                            hintStyle: const TextStyle(
                              color: Colors.white38,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: redColor,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white54,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: cardColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        _sectionTitle(
                          'RECOMMENDED FOR YOU',
                          subtitle:
                              '${filteredRecommendations.length} movies available',
                        ),
                        const SizedBox(height: 14),
                        if (filteredRecommendations.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(22),
                              child: Text(
                                recommendations.isEmpty
                                    ? 'No recommendations available yet.'
                                    : 'No movies match your search.',
                                style: const TextStyle(
                                  color: Colors.white54,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        else
                          ...filteredRecommendations.map((movie) {
                            final added = watchlist.any(
                              (item) =>
                                  item.title.toLowerCase() ==
                                  movie.title.toLowerCase(),
                            );

                            return _recommendationCard(movie, added);
                          }),
                        const SizedBox(height: 25),
                        Row(
                          key: _watchlistKey,
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            _sectionTitle('MY WATCHLIST'),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: redColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${watchlist.length} FILMS',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (watchlist.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.bookmark_border,
                                  color: Colors.white38,
                                  size: 40,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Your watchlist is still empty.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Add movies from recommendations above.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...watchlist.map(_watchlistCard),
                        const SizedBox(height: 30),
                        const Center(
                          child: Text(
                            'WATCHLIST • MOVIE RECOMMENDATION',
                            style: TextStyle(
                              color: Colors.white24,
                              fontSize: 10,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
      ),
    );
  }
}
