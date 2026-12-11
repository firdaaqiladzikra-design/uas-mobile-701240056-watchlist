
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/watchlist_provider.dart';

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
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
      ),
      home: const WatchlistHome(),
    );
  }
}

class WatchlistHome extends StatelessWidget {
  const WatchlistHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WATCHLIST',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'Your Personal Movie Collection',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }
}
