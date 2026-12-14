
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/watchlist_provider.dart';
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
    const backgroundColor = Color(0xFF09090B);
    const surfaceColor = Color(0xFF181316);
    const primaryColor = Color(0xFF8B1E2D);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFB3263D),
      secondary: const Color(0xFF8B1E2D),
      surface: surfaceColor,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WATCHLIST',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: backgroundColor,

        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),

        cardColor: surfaceColor,

        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 15,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFF38252B),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFB3263D),
              width: 1.5,
            ),
          ),
        ),

        snackBarTheme: const SnackBarThemeData(
          backgroundColor: surfaceColor,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: const RoleSelectionScreen(),
    );
  }
}
